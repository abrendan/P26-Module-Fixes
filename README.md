# Zinwa P26 / Q25 root modules

**Version 1.2 · abrendan · GNU GPL v3.0**

For LineageOS 24 (Android 17, API 37) on the Zinwa P26 and Q25. Install in Magisk, KernelSU or APatch, **not recovery**. These builds have been checked on a host, not on a physical phone.

## Choose one installation method

| ZIP | What it does |
| --- | --- |
| [abrendan_AIO_P26_fixes.zip](modules/zinwa_aio/README.txt) | All three fixes in one install. Action checks status. |
| [abrendan_P26_keyboard_space_fix.zip](modules/zinwa_keyboard_space_fix/README.txt) | Removes the keyboard-only navigation strip, including the arrow and globe. |
| [abrendan_P26_keyboard_wake_fix.zip](modules/zinwa_keyboard_wake_fix/README.txt) | Prevents ordinary typing keys from requesting screen wake. Does not block firmware-generated wake events. |
| [abrendan_P26_wake_fix.zip](modules/zinwa_wake_fix/README.txt) | Experimental mitigation for PIN entry closing after swipe-up. Suppresses ambient display and face-down timeouts, not authentication. |

Links open guides. Download the ZIPs from Releases when published, or build below. Do not flash GitHub's source ZIP.

1. Choose AIO **or** individual modules. The two existing standalone IDs are unchanged for upgrades. To switch between AIO and standalone, finish any proximity test, remove the old modules and reboot first.
2. For Keyboard Space or AIO, enable gesture navigation and disable competing navigation overlays. Both keyboard fixes need systemless mounts (including product for the space fix). On managers where mounting is optional, enable a supported mounting method first.
3. Install and reboot. No Action tap required. Check typing, Back gesture, PIN entry and power-button wake. The space fix applies across keyboards; use Back to dismiss and Settings to switch keyboards. Keyboard-app padding can remain. Disable and reboot before switching to button navigation.
4. Disable or remove and reboot to revert. Finish any optional proximity trial first. AOD and notification pulses may stop while Wake Fix or AIO is enabled.

**Action differs by module.** Standalone Wake Fix runs the optional 60-second proximity test, which can increase unintended swipes. Other packages report status only. For the optional AIO test see its guide. If keyboard space remains, report the two values printed by Action, not a full system log.

## Build

With Python 3.9+, POSIX sh and Unix tools:

```sh
python3 test.py
python3 build.py
(cd dist && sha256sum -c SHA256SUMS)
```

Publish the four ZIPs and `dist/SHA256SUMS`. The builder uses the checksum-pinned, signed, resource-only APK under `overlay/`. To rebuild it with your own signing key, put Android SDK Build Tools on PATH, set `ANDROID_JAR` and `KEYSTORE` to absolute paths and run `sh overlay/build.sh` before packaging. Signing keys are not distributed. Remove an existing overlay and reboot before changing signatures.

## License and references

GPL-3.0-only; see [LICENSE](LICENSE). The packaged installer stub is from [Magisk](https://github.com/topjohnwu/Magisk/blob/master/scripts/module_installer.sh) by topjohnwu and contributors (GPL v3).

LineageOS sources: [IME caption](https://github.com/LineageOS/android_frameworks_base/blob/lineage-24.0/core/java/android/inputmethodservice/NavigationBarController.java), [inset policy](https://github.com/LineageOS/android_frameworks_base/blob/lineage-24.0/services/core/java/com/android/server/wm/InsetsPolicy.java), [keyboard wake policy](https://github.com/LineageOS/android_frameworks_native/blob/lineage-24.0/services/inputflinger/reader/mapper/KeyboardInputMapper.cpp), [power commands](https://github.com/LineageOS/android_frameworks_base/blob/lineage-24.0/services/core/java/com/android/server/power/PowerManagerShellCommand.java).
