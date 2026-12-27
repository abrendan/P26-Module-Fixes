#!/system/bin/sh
# Only touch our own systemless overlay, never change navigation mode.
pkg=dev.abrendan.p26.keyboardspace
user=$(am get-current-user) || exit 1
case "$user" in ''|*[!0-9]*) echo 'Unknown current user'; exit 1;; esac
overlay() { op=$1; shift; cmd overlay "$op" --user "$user" "$@"; }
check() {
  height=$(overlay lookup android android:dimen/input_method_navigation_bar_height) || return 1
  hidden=$(overlay lookup android android:bool/config_hideNavBarForKeyboard) || return 1
  echo "Keyboard strip: $height; hide navigation inset: $hidden"
  [ "$hidden" = true ] && printf '%s\n' "$height" | grep -Eq '(^| )0(\.0+)?(dip|dp|px)$'
}
mode=$(settings --user "$user" get secure navigation_mode)
row=$(overlay list android | grep -F "$pkg" | head -1)
echo "Navigation mode: $mode; overlay: ${row:-not listed}"
if [ "$1" = apply ] && [ "$mode" = 2 ]; then
  case "$row" in
    '[ ] '"$pkg") overlay enable "$pkg" || echo 'Overlay enable rejected.';;
  esac
  if check; then exit 0; fi
  case "$row" in
    '[x] '"$pkg"|'[ ] '"$pkg") overlay set-priority "$pkg" highest || echo 'Priority unchanged.';;
  esac
  sleep 2
fi
if check; then echo 'Keyboard resources active.'; exit 0; fi
if [ ! -r /product/overlay/KeyboardSpace.apk ] && [ ! -r /system/product/overlay/KeyboardSpace.apk ]; then
  echo 'APK not mounted. Check root manager systemless mounts (product).'
else
  echo 'APK visible. Android package status:'
  pm path "$pkg" || echo 'Package not registered.'
  cmd overlay dump "$pkg" | grep -E 'mState|mIsMutable|mBaseCodePath' | head -6
fi
exit 1
