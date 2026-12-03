# One UI reads the carrier CSC from /optics (customer.xml, cscfeature.xml per sales code) and the
# OMC from /prism (sales_code_list.dat, OMC init props, IMS SIP and HW resource databases). Samsung
# ships both as partitions; the S9, S9+ and Note9 have neither, and the upstream build only takes
# system/vendor/product/odm from the donor, so One UI 9 booted with empty /optics and /prism:
# ro.csc.sales_code unset and no carrier mobile data/IMS configuration. Put the S926B OXM
# multi-CSC into the /optics and /prism folders of the system-as-root image.
BLOBS="$SRC_DIR/platform/exynos9810/blobs"

[ -f "$BLOBS/prism/etc/sales_code_list.dat" ] || { LOGE "CSC blobs missing: platform/exynos9810/blobs/prism"; exit 1; }
[ -d "$BLOBS/optics/configs/carriers/single/EUX/conf" ] || { LOGE "CSC blobs missing: platform/exynos9810/blobs/optics"; exit 1; }

CSC_TMP="$(mktemp -d)"
for d in optics prism; do
    LOG_STEP_IN "- Adding /$d ($(cat "$BLOBS/prism/etc/CSCVersion.txt"))"
    mkdir -p "$WORK_DIR/system/$d"
    EVAL "cp -a \"$BLOBS/$d/.\" \"$WORK_DIR/system/$d/\"" || exit 1

    # Entries for the folder itself already come from the donor metadata.
    while IFS= read -r p; do
        ENTRY="$d/${p#"$BLOBS/$d/"}"
        if [ -d "$p" ]; then MODE=755; else MODE=644; fi
        echo "$ENTRY 0 0 $MODE capabilities=0x0"
    done < <(find "$BLOBS/$d" -mindepth 1 | LC_ALL=C sort) > "$CSC_TMP/csc_fs_config"
    sed "s|^\([^ ]*\) .*|/\1|" "$CSC_TMP/csc_fs_config" | while IFS= read -r ENTRY; do
        echo "$(_HANDLE_SPECIAL_CHARS "$ENTRY") u:object_r:system_file:s0"
    done > "$CSC_TMP/csc_file_context"

    grep -v -E "^$d/" "$WORK_DIR/configs/fs_config-system" > "$CSC_TMP/fs_config-system"
    cat "$CSC_TMP/csc_fs_config" >> "$CSC_TMP/fs_config-system"
    mv -f "$CSC_TMP/fs_config-system" "$WORK_DIR/configs/fs_config-system"
    grep -v -E "^/$d/" "$WORK_DIR/configs/file_context-system" > "$CSC_TMP/file_context-system"
    cat "$CSC_TMP/csc_file_context" >> "$CSC_TMP/file_context-system"
    mv -f "$CSC_TMP/file_context-system" "$WORK_DIR/configs/file_context-system"
    rm -f "$CSC_TMP/csc_fs_config" "$CSC_TMP/csc_file_context"
    LOG_STEP_OUT
done
rm -rf "$CSC_TMP"
unset BLOBS CSC_TMP ENTRY MODE d p
