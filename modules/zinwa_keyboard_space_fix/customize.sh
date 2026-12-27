ui_print 'Zinwa Keyboard Space Fix 1.2.1 by abrendan'
[ "$BOOTMODE" = true ] || abort 'Install in a root manager, not recovery.'
[ "$(getprop ro.build.version.sdk)" = 37 ] || abort 'Requires Android 17.'
case "$(getprop ro.product.device)" in P26|Q25|p26|q25) ;; *) abort 'Requires a Zinwa P26 or Q25.';; esac
[ "$(settings --user current get secure navigation_mode)" = 2 ] || abort 'Switch to gesture navigation first. Button navigation is unsupported.'
apk="$MODPATH/system/product/overlay/KeyboardSpace.apk"
[ -s "$apk" ] || abort 'Missing keyboard overlay.'
set_perm_recursive "$MODPATH" 0 0 0755 0644
set_perm "$apk" 0 0 0644 u:object_r:system_file:s0
set_perm "$MODPATH/action.sh" 0 0 0755
set_perm "$MODPATH/service.sh" 0 0 0755
ui_print 'Reboot with module mounts enabled. Use Back gesture to dismiss keyboard.'
