#!/system/bin/sh
# Mark before writing: DeviceConfig persists if Android kills the shell.
umask 077
key=brightline_falsing_proximity_percent_covered_threshold
marker=/data/adb/zinwa_wake_fix.proximity
read_value() { device_config get systemui "$key"; }
restore() {
  [ -f "$marker" ] || return 0
  current=$(read_value) || return 1
  case "$current" in
    0.5) device_config delete systemui "$key" || return 1
         [ "$(read_value)" = null ] || return 1;;
    null) ;;
    *) echo 'Value changed elsewhere; leaving it untouched.'; return 1;;
  esac
  rm -f "$marker" || return 1
  echo 'Default proximity threshold restored.'
}
case "$1" in
  restore) restore; exit $?;;
  test) ;;
  *) exit 2;;
esac
if [ -f "$marker" ]; then restore; exit $?; fi
[ "$(read_value)" = null ] || { echo 'Existing override or unavailable DeviceConfig; skipping test.'; exit 1; }
(set -C; echo pending > "$marker") || exit 1
trap 'restore || { echo "Restore not verified. Run Action again before removing."; exit 1; }' EXIT
trap 'exit 1' INT HUP TERM
if ! device_config put systemui "$key" 0.5 || [ "$(read_value)" != 0.5 ]; then
  echo 'SystemUI proximity setting rejected.'; exit 1
fi
echo '60-second test: lock and wake now, then try the usual swipe.'
sleep 60
