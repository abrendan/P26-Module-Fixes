#!/system/bin/sh
# Android power suppression is in memory and scoped by caller UID and label.
label=zinwa_wake_fix_v1
fail() { echo "$1"; exit 1; }
[ "$(getprop ro.build.version.sdk)" = 37 ] || fail 'Requires Android 17.'
case "$(getprop ro.product.device)" in P26|Q25|p26|q25) ;; *) fail 'Unsupported device.';; esac
status() {
  list=$(cmd power list-ambient-display-suppression-tokens) || return 1
  case "$list" in none) active=false;; \[*\])
    case ",$(printf '%s' "$list" | tr -d '[] ')," in
      *,"$label",*) active=true;; *) active=false;;
    esac;;
    *) return 1;;
  esac
}
status || fail 'Power service unavailable or unsupported; no change.'
if [ "$active" != true ]; then
  [ "$1" != status ] || fail "Ambient suppression is not registered."
  cmd power suppress-ambient-display "$label" true || fail 'Power command failed.'
  status && [ "$active" = true ] || fail 'Could not verify ambient suppression.'
fi
echo 'Ambient suppression registered.'
