Zinwa Keyboard Space Fix 1.3.1 by abrendan | P26/Q25 | LineageOS 24 / Android 17

Use gesture navigation. Install in Magisk, KernelSU-Next or APatch, then reboot. KernelSU-Next uses the included mount script. No setup or Action tap needed. Do not install the APK separately. At boot the module attempts to enable its own overlay if disabled and checks the effective resources. Action reports status only.

The code-free product overlay sets input_method_navigation_bar_height to 0dp and config_hideNavBarForKeyboard to true. It does not resize the global navigation bar. Use the Back gesture to dismiss the keyboard and Settings to change input methods. Remove and reboot before switching to button navigation. App-specific padding and custom keyboard buttons may remain. If the overlay is not loaded on your ROM, check Action and report its two values.

Disable or uninstall and reboot to restore stock behavior. Do not stack with AIO or competing navbar mods.
