# Zinwa P26 / Q25 root modules

**Version 1.3.1 · abrendan · GNU GPL v3.0**

For LineageOS 24 (Android 17, API 37) on the Zinwa P26 and Q25. Install in Magisk, KernelSU-Next or APatch, **not recovery**.

## Choose one installation method

| ZIP | What it does | Guide |
| --- | --- | --- |
| `abrendan_AIO_P26_fixes.zip` | All three fixes in one install. Action checks status. | [AIO guide](modules/zinwa_aio/README.txt) |
| `abrendan_P26_keyboard_space_fix.zip` | Experimental fix for the strip below the keyboard. Action checks whether Android applied it. | [Keyboard Space guide](modules/zinwa_keyboard_space_fix/README.txt) |
| `abrendan_P26_keyboard_wake_fix.zip` | Prevents ordinary typing keys from requesting screen wake. Does not block firmware-generated wake events. | [Keyboard Wake guide](modules/zinwa_keyboard_wake_fix/README.txt) |
| `abrendan_P26_wake_fix.zip` | Experimental mitigation for PIN entry closing after swipe-up. Suppresses ambient display and face-down timeouts, not authentication. | [Wake Fix guide](modules/zinwa_wake_fix/README.txt) |

Download the ZIP you want from the project's **Releases**. Do not flash GitHub's source-code archive.

1. Choose AIO **or** individual modules. The two existing standalone IDs are unchanged for upgrades. To switch between AIO and standalone, finish any proximity test, remove the old modules and reboot first.
2. For Keyboard Space or AIO, enable gesture navigation and disable competing navigation overlays. Use a full reboot, not hot installation.
3. Install and reboot. No Action tap required. Check typing, Back gesture, PIN entry and power-button wake. The space fix applies across keyboards; use Back to dismiss and Settings to switch keyboards. Keyboard-app padding can remain. Disable and reboot before switching to button navigation.
4. Disable or remove and reboot to revert. Finish any optional proximity trial first. AOD and notification pulses may stop while Wake Fix or AIO is enabled.

**Action differs by module.** Standalone Wake Fix runs the optional 60-second proximity test, which can increase unintended swipes. Other packages report status only. For the optional AIO test see its guide. If keyboard space remains, report the two values printed by Action, not a full system log.

## KernelSU-Next

No Hybrid Mount or other mounting module is required by these packages. The keyboard fixes use an included early boot script on KernelSU-Next. Wake Fix does not mount files. Magisk and APatch use their own mounting support.

- Update an existing AIO directly with the AIO ZIP. Reboot fully. Do not install any standalone ZIP alongside it.
- The script checks the files it mounts. It uses file binds for replacements, then a temporary directory of bind mounts for new files, with OverlayFS as a fallback. The original partitions are not edited. Kernel support, SELinux policy and early boot timing can still prevent mounting.
- Tap **Action** on AIO after boot to check the mount report, keyboard resources and power state. For Keyboard Space, look for `0.0dip` and `true`, then check the actual keyboard. If the report fails, share just the Action output and KernelSU-Next version. No additional helper is needed to run the checks.
- If the device cannot start normally, use your root manager's safe mode to disable modules before rebooting. Keep a working recovery method available before testing boot changes.

## License

This project is licensed under [GNU GPL v3.0](LICENSE).
