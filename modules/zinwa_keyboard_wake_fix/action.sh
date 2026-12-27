#!/system/bin/sh
case "$0" in */*) cd "${0%/*}" || exit 1;; esac
[ -s target.txt ] || { echo "Missing target.txt; reinstall module."; exit 1; }
idc=$(cat target.txt) || exit 1
if ! grep -q '^keyboard.doNotWakeByDefault = 1$' "$idc" 2>/dev/null; then
 echo 'Overlay not visible here. Check mounting support and reboot.'; exit 1
fi
dumpsys input | awk -v idc="$idc" '
 $1=="Path:"{kl=""}
 $1=="KeyLayoutFile:"{kl=$2}
 $1=="ConfigurationFile:" && $2==idc{print "Active IDC: " idc; print "Active layout: " kl; found=1;exit}
 END{if(!found){print "IDC not confirmed by InputReader.";exit 1}}' || exit 1
echo 'Configuration visible. Test typing with the display off and power-button wake.'
