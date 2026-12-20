# Zinwa root modules

**Version 1.1 · Made by abrendan**

Two independent, experimental modules for **Zinwa P26 and Q25** running **LineageOS 24 / Android 17 (API 37)**. Requires Magisk, KernelSU or APatch. No hardware validation of this release yet.

| Installable ZIP | Purpose |
| --- | --- |
| [zinwa_wake_fix.zip](modules/zinwa_wake_fix/README.txt) | Reduce the intermittent return to the lock screen after swiping up for PIN entry. |
| [zinwa_keyboard_wake_fix.zip](modules/zinwa_keyboard_wake_fix/README.txt) | Keep typing keys from lighting the display without changing the power key. |

Links above open the individual guides. Build locally or use the individual ZIP assets when published under Releases. **Do not flash GitHub’s source archive.**

## Installation and removal

1. Install the desired ZIP in the root manager while Android is running, not in recovery. The IDs are unchanged for upgrades from 1.0. The keyboard module needs systemless file mounts. Avoid competing layout modules.
2. Reboot. Test one module at a time. Check regular typing, power-button wake, swipe-up and PIN authentication. Do not send anyone a PIN or full device logs.
3. To undo, finish any active Wake Fix test first, disable or remove the module and reboot.

## Changes in 1.1

- **Wake Fix:** retains ambient suppression, retries transient failures and disables the face-down timeout detector for the boot. AOD and ambient notifications may stop, and placing the phone face down may no longer shorten its screen timeout. No forced wake, synthetic swipe or authentication changes.
- **Wake Fix Action:** now runs an optional 60-second test for false proximity readings. It can increase accidental swipes. [Read the test and cleanup instructions first](modules/zinwa_wake_fix/README.txt). The cause of the remaining failures is not confirmed.
- **Keyboard Wake Fix:** branding and version update only. It uses `keyboard.doNotWakeByDefault` and removes explicit wake flags from a private typing layout when needed. It cannot stop firmware-generated wake events.

## Build and verify

On Linux with Python 3.9+, POSIX `sh` and standard Unix tools:

```sh
python3 test.py
python3 build.py
```

The build writes two reproducible ZIPs and `SHA256SUMS` to `dist/`. Upload those three files as release assets, not source commits. Tests simulate Android services, not a real phone.

## References

- [LineageOS PowerManager shell commands](https://github.com/LineageOS/android_frameworks_base/blob/lineage-24.0/services/core/java/com/android/server/power/PowerManagerShellCommand.java) and [SystemUI proximity classifier](https://github.com/LineageOS/android_frameworks_base/blob/lineage-24.0/packages/SystemUI/src/com/android/systemui/classifier/ProximityClassifier.java)
- [Android keyboard wake policy](https://github.com/LineageOS/android_frameworks_native/blob/lineage-24.0/services/inputflinger/reader/mapper/KeyboardInputMapper.cpp)
- Both packages include the [Magisk installer stub](https://github.com/topjohnwu/Magisk/blob/master/scripts/module_installer.sh) by topjohnwu and contributors, GPL-3.0. See the bundled installer license.
