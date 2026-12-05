# Built-in Dynamic Island

Dynamic Island 0.1.17 (MIT, see `LICENSE`) built into SystemUI, with no root module or
hooking framework. The switch and the island settings live in **UN1CA > UI settings**.

## How it works

- `payload/UnicaDynamicIsland.apk` is the companion app. It is installed to
  `/system/app/UnicaDynamicIsland`, signed with the ROM platform key, and holds the island
  UI, its settings screen and `NativeRuntime`.
- `source/weave.py` prepares SystemUI. Each observed SystemUI method is renamed to
  `unica_di_<sha256(signature)>` and replaced by a wrapper that dispatches through
  `io.mesalabs.unica.dynamicisland.Bootstrap`. Observed constructors report the finished
  object through `ConstructorCalls`, which also lists them for the runtime.
  `SystemUIApplicationImpl.onCreate` starts the runtime. Targets are matched by class and
  method name. Members missing from a SystemUI build are reported and only that feature
  is skipped. Running the weave again is a no-op.
- `source/settings.py` adds the switch (`Settings.Global unica_dynamic_island_enabled`)
  and the entry that opens the companion's settings.

## Rebuilding

- Bootstrap smali: `source/build_bootstrap.sh` (Java source in `source/Bootstrap.java`).
- Companion:
  ```bash
  python3 source/rebuild.py --android-jar "$ANDROID_HOME/platforms/android-36/android.jar" \
      --build-tools "$ANDROID_HOME/build-tools/36.0.0" --output /tmp/di --update-payload
  ```
  This rebuilds from `source/java` and `source/upstream`, then refreshes the payload and
  `SHA256SUMS`.

When the runtime logs `No static call-site: <member>` (tag `UnicaDynamicIsland`), add
that member's name to `METHODS` in `source/weave.py`.
