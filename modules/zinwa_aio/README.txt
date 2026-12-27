Zinwa All-in-One P26 Fixes 1.3.2 by abrendan | P26/Q25 | LineageOS 24 / Android 17

Remove standalone versions and reboot before installing. Use gesture navigation. KernelSU-Next uses the included early mount script, not a separate helper. Install this single ZIP and reboot. If safe keyboard detection fails, installation aborts rather than installing a partial bundle.

Action reports all three components without changing settings. The optional proximity trial is not automatic. To run it after reading the Wake guide, use a root shell: sh /data/adb/modules/zinwa_aio/proximity.sh test
For interrupted trial cleanup use the same path with restore. Finish the trial before removal. Disable or remove the AIO and reboot to undo all three fixes.
