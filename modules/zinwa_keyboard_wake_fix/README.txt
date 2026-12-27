Zinwa Keyboard Wake Fix 1.2.1 by abrendan | Android 17, LineageOS 24, P26 / Q25

Install from Magisk, KernelSU or APatch's modules screen while booted, then reboot. Requires working systemless file mounts (a compatible mounting metamodule on KernelSU versions that require one). Not for recovery or fastboot. Disable competing keyboard layout modules first. If a separate configuration needs to be kept, do not stack these modules. Reinstall after removing this module and rebooting following a major ROM layout change.

The installer requires a unique internal platform QWERTY event device. It reads the live Event Hub paths, preserves existing IDC settings and sets keyboard.doNotWakeByDefault = 1. Where typing keys have explicit WAKE or WAKE_DROPPED tokens, it selects a private key layout copy without those tokens. POWER and WAKEUP entries are retained. No global Generic.kl edit, interrupt masking, background service, authentication or lock-screen changes. No action needed each boot.

After reboot use Action if available to inspect the active file path. That only checks configuration. Test regular typing with the display on, then lock with power, wait ten seconds, press letters, Shift and Space repeatedly, and verify that the display stays dark. Check power still wakes the normal lock screen. Test again after a longer idle period. If keys still wake the display, note which ones and the Action output. The module cannot prevent kernel IRQs, separate touch-panel wake events, app wake locks or firmware-generated KEY_WAKEUP events. No hardware testing claimed.

Rollback: disable or uninstall the module and reboot. Original partitions remain unchanged.

References:
https://github.com/LineageOS/android_frameworks_native/blob/lineage-24.0/services/inputflinger/reader/mapper/KeyboardInputMapper.cpp
https://github.com/LineageOS/android_device_xelex_Q25/tree/lineage-24.0/configs
Installer stub from https://github.com/topjohnwu/Magisk/blob/master/scripts/module_installer.sh (Magisk GPL-3.0, upstream source https://github.com/topjohnwu/Magisk).
