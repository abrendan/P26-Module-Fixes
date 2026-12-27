ui_print "Zinwa Keyboard Wake Fix 1.2.1 by abrendan"
[ "$BOOTMODE" = true ] || abort 'Install from your root manager while Android is running.'
[ "$(getprop ro.build.version.sdk)" = 37 ] || abort 'Android 17 only.'
case "$(getprop ro.product.device)" in P26|Q25|p26|q25) ;; *) abort 'Only Zinwa P26/Q25 supported.';; esac
export LC_ALL=C
# Match internal hardware by physical path and Linux KEY_Q/W/E/A/S/D/Z/X/C/SPACE bits.
# Only the low 64 bits are needed on these arm64 kernels.
count=0
for node in /sys/class/input/event*; do
  phys=$(readlink -f "$node/device") || continue
  case "$phys" in */virtual/*|*/usb*|*/bluetooth*|*/uhid/*) continue;; /sys/devices/platform/*|/sys/devices/soc/*) ;; *) continue;; esac
  case "$(cat "$node/device/id/bustype" 2>/dev/null)" in 0003|0005|0006) continue;; esac
  awk 'function bit(n,  v){v=index("0123456789abcdef",substr(h,length(h)-int(n/4),1))-1;return v>=0 && int(v/(2^(n%4)))%2}
  {h="0000000000000000" tolower($NF);if(bit(16)&&bit(17)&&bit(18)&&bit(30)&&bit(31)&&bit(32)&&bit(44)&&bit(45)&&bit(46)&&bit(57)) ok=1} END{exit !ok}' "$node/device/capabilities/key" 2>/dev/null || continue
  count=$((count+1))
  ev=${node##*/}
  name=$(cat "$node/device/name") || abort 'Cannot read keyboard name.'
done
[ "$count" = 1 ] || abort "Found $count internal QWERTY candidates. Stopping rather than editing a shared input device."
canon=$(printf '%s' "$name" | sed 's/[^a-zA-Z0-9_-]/_/g')
case "$canon" in ''|Generic|Virtual|Vendor_*|*[!a-zA-Z0-9_-]*) abort 'Not a unique keyboard name.';; esac
ui_print "- Internal keyboard: $canon ($ev)"
# Keep only file names, not the complete input dump.
dumpsys input | awk -v path="/dev/input/$ev" '
  /Event Hub State:/{hub=1}
  hub && $1=="Path:"{hit=($2==path)}
  hit && $1=="KeyLayoutFile:"{kl=$2}
  hit && $1=="ConfigurationFile:"{print kl; print $2; exit}' > "$MODPATH/paths.tmp"
kl=$(sed -n '1p' "$MODPATH/paths.tmp")
idc=$(sed -n '2p' "$MODPATH/paths.tmp")
rm -f "$MODPATH/paths.tmp"
case "$kl" in *..*|*[!a-zA-Z0-9_./-]*) abort 'Unsupported key layout path.';; /*/usr/keylayout/*.kl) ;; *) abort 'Could not identify active layout.';; esac
[ -r "$kl" ] || abort 'Layout is unreadable.'
case "$idc" in
  '<none>') idc="/system/usr/idc/$canon.idc"; [ ! -e "$idc" ] || abort 'Unresolved IDC conflict.'; src=/dev/null;;
  *..*|*[!a-zA-Z0-9_./-]*|*/Generic.idc|*/Virtual.idc) abort 'Unsafe or shared IDC file.';;
  /vendor/usr/idc/*.idc|/system/usr/idc/*.idc|/product/usr/idc/*.idc|/system_ext/usr/idc/*.idc)
    [ -r "$idc" ] || abort 'Cannot read active IDC.'; src=$idc;;
  *) abort 'Unsupported configuration location.';;
esac
case "$idc" in /system/*) dest="$MODPATH$idc";; *) dest="$MODPATH/system$idc";; esac
mkdir -p "${dest%/*}" || abort 'Cannot stage IDC.'
# Clone only when necessary. Never replace Generic.kl or edit reserved power keys.
private=ZinwaInternalNoWake
scratch="$MODPATH/layout.tmp"
awk '/^[ \t]*key[ \t]/ {
 k=($2=="usage"?4:3); code=$k
 if(code ~ /^([A-Z]|[0-9]|F[0-9]+|NUMPAD_.*|DPAD_.*|SPACE|ENTER|TAB|ESCAPE|DEL|FORWARD_DEL|SHIFT_LEFT|SHIFT_RIGHT|ALT_LEFT|ALT_RIGHT|CTRL_LEFT|CTRL_RIGHT|META_LEFT|META_RIGHT|CAPS_LOCK|SYM|FUNCTION|COMMA|PERIOD|SLASH|BACKSLASH|APOSTROPHE|GRAVE|SEMICOLON|MINUS|EQUALS|LEFT_BRACKET|RIGHT_BRACKET|AT|PLUS|POUND|STAR|SWITCH_CHARSET|LANGUAGE_SWITCH)$/){
 out=""; changed=0; comment=0
 for(i=1;i<=NF;i++){if($i~/^#/) comment=1; if(!comment && i>k && ($i=="WAKE" || $i=="WAKE_DROPPED")){changed=1;continue};out=out (out==""?"":" ") $i}
 if(changed){print out;next}
 }} {print}' "$kl" > "$scratch" || abort 'Cannot process key layout.'
layout=''
if [ "${kl##*/}" = "$private.kl" ] || ! cmp -s "$kl" "$scratch"; then
  mkdir -p "$MODPATH/system/usr/keylayout" || abort 'Cannot stage layout.'
  mv "$scratch" "$MODPATH/system/usr/keylayout/$private.kl" || abort 'Layout staging failed.'
  layout=$private
  ui_print '- Private layout copy prepared; shared files unchanged.'
else rm -f "$scratch"; fi
awk -v layout="$layout" '
 /^[ \t]*keyboard\.doNotWakeByDefault[ \t]*=/{next}
 /^[ \t]*keyboard\.layout[ \t]*=/{if(layout!="")next}
 {print}
 END{print "keyboard.doNotWakeByDefault = 1"; if(layout!="")print "keyboard.layout = " layout}' "$src" > "$dest" || abort 'Cannot stage keyboard configuration.'
printf '%s\n' "$idc" > "$MODPATH/target.txt"
set_perm_recursive "$MODPATH" 0 0 0755 0644
set_perm_recursive "$MODPATH/system" 0 0 0755 0644 u:object_r:system_file:s0
case "$idc" in /vendor/*) set_perm "$dest" 0 0 0644 u:object_r:vendor_file:s0;; esac
set_perm "$MODPATH/action.sh" 0 0 0755
ui_print "- Target: $idc"
ui_print '- Reboot with module mounts enabled. Action checks configuration.'
