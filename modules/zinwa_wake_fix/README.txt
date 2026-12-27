Zinwa Wake Fix 1.2.1 by abrendan | P26/Q25 | LineageOS 24, Android 17

Install or update from Magisk, KernelSU or APatch, then reboot. Not for recovery.
This is an experimental workaround for PIN entry snapping closed. It does not unlock the phone, replace Keyguard or enter any credentials.

After boot: suppresses ambient display (AOD and pulses may stop), verifies registration with retries and requests that Android stop shortening the timeout when the phone is face down. Your ordinary timeout still applies. These boot changes clear when you disable/remove and reboot. See /data/adb/modules/zinwa_wake_fix/status.log for startup results. No persistent background loop.

Standalone Action has changed since 1.0. It now starts an OPTIONAL 60-second test, not an on/off switch. First try the boot changes alone. If swiping still fails, press Action and lock and wake the phone several times within a minute, keeping the manager running. SystemUI's proximity classifier threshold is requested at 50% of swipe time covered instead of 10%. This can allow more accidental gestures, including outside the lock screen. Some builds ignore or reject DeviceConfig changes. A fully covered sensor can still reject swipes.

The test skips pre-existing overrides. Wait for 'Default proximity threshold restored' before removal. If interrupted, reboot with the module enabled so startup retries cleanup. If necessary, from a root shell run:
sh /data/adb/modules/zinwa_wake_fix/proximity.sh restore
If removed prematurely and /data/adb/zinwa_wake_fix.proximity exists, reinstall and reboot. The test will not overwrite a different value set by another tool.

Reference: LineageOS android_frameworks_base, lineage-24.0, PowerManagerShellCommand and SystemUI ProximityClassifier. Installer stub: topjohnwu/Magisk scripts/module_installer.sh (GPL-3.0), https://github.com/topjohnwu/Magisk
