Zinwa Keyboard Space Fix 1.2 by abrendan | P26/Q25 | LineageOS 24 / Android 17

Use gesture navigation. Install in Magisk, KernelSU or APatch with systemless product mounts, then reboot. No setup or Action tap needed. Do not install the APK separately. Action only checks Android resources.

The code-free product overlay sets input_method_navigation_bar_height to 0dp and config_hideNavBarForKeyboard to true. It does not resize the global navigation bar. Use the Back gesture to dismiss the keyboard and Settings to change input methods. Remove and reboot before switching to button navigation. App-specific padding and custom keyboard buttons may remain. If the overlay is not loaded on your ROM, check Action and report its two values.

Disable or uninstall and reboot to restore stock behavior. Do not stack with AIO or competing navbar mods.
