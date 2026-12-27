ui_print "Zinwa Wake Fix 1.2.1 by abrendan"
[ "$BOOTMODE" = true ] || abort 'Install in the root manager app, not recovery.'
[ "$(getprop ro.build.version.sdk)" = 37 ] || abort 'Android 17 (API 37) required.'
case "$(getprop ro.product.device)" in P26|Q25|p26|q25) ;; *) abort 'Requires a Zinwa P26 or Q25.';; esac
ui_print 'Also suppresses face-down screen timeout until reboot.'
ui_print 'AOD and ambient notification pulses may stop. PIN remains required.'
ui_print 'Disable and reboot to restore normal behavior.'
set_perm_recursive "$MODPATH" 0 0 0755 0644
for file in service action wake uninstall proximity; do set_perm "$MODPATH/$file.sh" 0 0 0755; done
