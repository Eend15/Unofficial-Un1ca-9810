#!/usr/bin/env python3
"""Hook capability-gated Dual Aperture control (AUTO / F1.5 / F2.4) into decoded One UI 9 SamsungCamera.apk."""
from pathlib import Path
import re
import shutil
import sys

HERE = Path(__file__).resolve().parent


def hook(text: str, signature: str, call: str, returns: bool = False) -> str:
    pattern = r'(?ms)^\.method ' + re.escape(signature) + r'\n.*?^\.end method'
    matches = list(re.finditer(pattern, text))
    if len(matches) != 1:
        raise ValueError(f'Expected 1 match for {signature}, got {len(matches)}')
    method = matches[0].group()
    if returns and '# UN1CA quick bar saved receiver' in method:
        return text
    if not returns and call in method:
        return text
    if returns:
        reg_m = re.search(r'^    \.(locals|registers) (\d+)\n', method, re.M)
        if not reg_m:
            raise ValueError('Unknown register layout: ' + signature)
        kind, number = reg_m.group(1), int(reg_m.group(2))
        args = signature.split('(', 1)[1].split(')', 1)[0]
        params = 1 + sum(2 if t in ('J', 'D') else 1 for t in re.findall(r'\[*L[^;]+;|\[*[ZBCSIFJD]', args))
        local = number if kind == 'locals' else number - params
        saved = f'v{local}'
        # Also save p1 if call references {p0, p1}
        if '{p0, p1}' in call:
            saved_p1 = f'v{local + 1}'
            repl = (
                f'    .{kind} {number + 2}\n\n'
                f'    # UN1CA quick bar saved receiver\n'
                f'    move-object/from16 {saved}, p0\n'
                f'    move-object/from16 {saved_p1}, p1\n'
            )
            call_patched = call.replace('{p0, p1}', f'{{{saved}, {saved_p1}}}')
        else:
            repl = (
                f'    .{kind} {number + 1}\n\n'
                f'    # UN1CA quick bar saved receiver\n'
                f'    move-object/from16 {saved}, p0\n'
            )
            call_patched = call.replace('{p0}', f'{{{saved}}}')
        method = method[:reg_m.start()] + repl + method[reg_m.end():]
        assert '    return-void\n' in method, f'Missing return-void in {signature}'
        new = method.replace('    return-void\n', call_patched + '    return-void\n')
    else:
        new, count = re.subn(
            r'(^    \.(?:locals|registers) \d+\n)',
            lambda m: m.group() + '\n' + call,
            method,
            count=1,
            flags=re.M,
        )
        assert count == 1
    return text[:matches[0].start()] + new + text[matches[0].end():]


def adapter_bind(text: str, signature: str) -> str:
    pattern = r'(?ms)^\.method ' + re.escape(signature) + r'\n.*?^\.end method'
    matches = list(re.finditer(pattern, text))
    assert len(matches) == 1, f'Missing adapter binder: {signature}'
    method = matches[0].group()
    marker = '# UN1CA native aperture adapter binder'
    if marker in method:
        return text
    reg_m = re.search(r'^    \.(locals|registers) (\d+)\n', method, re.M)
    assert reg_m
    insertion = (
        f'\n    {marker}\n'
        '    invoke-static/range {p0 .. p2}, Lio/mesalabs/unica/camera/ApertureAdapterItems;->bind(Ljava/lang/Object;Ljava/lang/Object;I)Z\n'
        '    move-result v0\n'
        '    if-eqz v0, :unica_aperture_regular_item\n'
        '    return-void\n'
        '    :unica_aperture_regular_item\n'
    )
    method = method[:reg_m.end()] + insertion + method[reg_m.end():]
    return text[:matches[0].start()] + method + text[matches[0].end():]


def apply(root: Path) -> None:
    # 1. QuickSettingView: showMainList (m3) + hideMainList (P2)
    qsv_p = root / 'smali_classes2/com/sec/android/app/camera/layer/keyscreen/quicksetting/QuickSettingView.smali'
    t = qsv_p.read_text()
    t = hook(t, 'public final m3(Z)V', '    invoke-static {p0}, Lio/mesalabs/unica/camera/QuickApertureControl;->show(Ljava/lang/Object;)V\n', returns=True)
    t = hook(t, 'public final P2(Z)V', '    invoke-static {p0}, Lio/mesalabs/unica/camera/QuickApertureControl;->hide(Ljava/lang/Object;)V\n')
    qsv_p.write_text(t)

    # 2. QuickSettingPresenter (q9/u.smali): start + stop
    qu_p = root / 'smali_classes2/q9/u.smali'
    t = qu_p.read_text()
    t = hook(t, 'public final start()V', '    invoke-static {p0}, Lio/mesalabs/unica/camera/QuickApertureControl;->prepare(Ljava/lang/Object;)V\n', returns=True)
    t = hook(t, 'public final stop()V', '    invoke-static {p0}, Lio/mesalabs/unica/camera/QuickApertureControl;->stop(Ljava/lang/Object;)V\n')
    qu_p.write_text(t)

    # 3. LensInfoCallback (t8/a0.smali): a0(Long, LensInfo, CamDevice)V
    a0_p = root / 'smali_classes2/t8/a0.smali'
    t = a0_p.read_text()
    t = hook(t, 'public final a0(Ljava/lang/Long;Lcom/samsung/android/camera/core2/callback/LensInfoCallback$LensInfo;Lcom/samsung/android/camera/core2/CamDevice;)V',
             '    invoke-static {p2, p3}, Lio/mesalabs/unica/camera/QuickApertureControl;->onLensInfo(Ljava/lang/Object;Ljava/lang/Object;)V\n')
    a0_p.write_text(t)

    # 4. CommonEngine (n8/e0.smali): switchCameraInternal (N0), changeShootingMode (h), changeState (i)
    e0_p = root / 'smali_classes2/n8/e0.smali'
    t = e0_p.read_text()
    t = hook(t, 'public final N0(Lj9/x;)V', '    invoke-static {p0}, Lio/mesalabs/unica/camera/QuickApertureControl;->resetEngine(Ljava/lang/Object;)V\n')
    t = hook(t, 'public final h(IZ)V', '    invoke-static {p0}, Lio/mesalabs/unica/camera/QuickApertureControl;->resetEngine(Ljava/lang/Object;)V\n')
    t = hook(t, 'public final i(Lx8/v0;)V', '    invoke-static {p0, p1}, Lio/mesalabs/unica/camera/QuickApertureControl;->onEngineState(Ljava/lang/Object;Ljava/lang/Object;)V\n', returns=True)
    e0_p.write_text(t)

    # 5. QuickSettingViewAdapter (q9/l1.smali): refresh (b) + onBindViewHolder (2 overloads)
    l1_p = root / 'smali_classes2/q9/l1.smali'
    t = l1_p.read_text()
    instr = '    iput-object p1, p0, Lq9/l1;->f:Ljava/util/List;\n'
    call_r = '    invoke-static {p0}, Lio/mesalabs/unica/camera/ApertureAdapterItems;->refresh(Ljava/lang/Object;)Z\n'
    if call_r not in t:
        assert t.count(instr) == 1
        t = t.replace(instr, instr + '\n' + call_r, 1)
    t = adapter_bind(t, 'public final onBindViewHolder(Landroidx/recyclerview/widget/RecyclerView$ViewHolder;I)V')
    t = adapter_bind(t, 'public final onBindViewHolder(Landroidx/recyclerview/widget/RecyclerView$ViewHolder;ILjava/util/List;)V')
    l1_p.write_text(t)

    # 6. ViewHolder (q9/k1.smali): a(I)V (onOrientationChanged)
    k1_p = root / 'smali_classes2/q9/k1.smali'
    t = k1_p.read_text()
    if '# UN1CA native aperture orientation' not in t:
        pat = r'(?ms)^\.method public final a\(I\)V\n.*?^\.end method'
        m = re.search(pat, t)
        assert m
        method = re.sub(
            r'(^    \.(?:locals|registers) \d+\n)',
            lambda mo: mo.group() + '\n    # UN1CA native aperture orientation\n'
            '    invoke-static {p0, p1}, Lio/mesalabs/unica/camera/ApertureAdapterItems;->rotate(Ljava/lang/Object;I)Z\n'
            '    move-result v0\n    if-eqz v0, :unica_aperture_regular_orientation\n'
            '    return-void\n    :unica_aperture_regular_orientation\n',
            m.group(),
            count=1,
            flags=re.M,
        )
        t = t[:m.start()] + method + t[m.end():]
        k1_p.write_text(t)

    # 7. Copy compiled smali runtime into smali_classes4/io/mesalabs/unica/camera/
    src_smali = HERE / 'smali/io/mesalabs/unica/camera'
    dst_smali = root / 'smali_classes4/io/mesalabs/unica/camera'
    dst_smali.mkdir(parents=True, exist_ok=True)
    for f in sorted(src_smali.glob('*.smali')):
        shutil.copy2(f, dst_smali / f.name)

    print('PASS: Hooked One UI 9 capability-gated Dual Aperture control (AUTO / F1.5 / F2.4)')


if __name__ == '__main__':
    apply(Path(sys.argv[1]))
