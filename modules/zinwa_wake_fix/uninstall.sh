#!/system/bin/sh
if [ "$(getprop sys.boot_completed)" = 1 ]; then
  cmd power suppress-ambient-display zinwa_wake_fix_v1 false
  sh "${0%/*}/proximity.sh" restore
fi
