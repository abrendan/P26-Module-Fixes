#!/system/bin/sh
user=$(am get-current-user) || exit 1
height=$(cmd overlay lookup --user "$user" android android:dimen/input_method_navigation_bar_height) || exit 1
hidden=$(cmd overlay lookup --user "$user" android android:bool/config_hideNavBarForKeyboard) || exit 1
echo "Keyboard strip: $height; hide navigation inset: $hidden"
if [ "$hidden" = true ] && printf '%s\n' "$height" | grep -Eq '(^| )0(\.0+)?(dip|dp|px)$'; then
  echo 'Keyboard resources active. Confirm visually in a text field.'
else
  echo 'Resources not confirmed. Check systemless product mounts and competing overlays.'
  exit 1
fi
