#!/system/bin/sh
MODDIR=${0%/*}
umask 077
exec > "$MODDIR/status.log" 2>&1
n=0
while [ "$(getprop sys.boot_completed)" != 1 ]; do
  [ "$n" -lt 150 ] || { echo 'Boot wait timed out; no change.'; exit 1; }
  sleep 2
  n=$((n+1))
done
[ ! -f "$MODDIR/disable" ] && [ ! -f "$MODDIR/remove" ] || exit 0
cd "$MODDIR" || exit 1
sh proximity.sh restore || echo 'Check outstanding proximity test in README.'
if cmd power set-face-down-detector false &&
    dumpsys power | grep -q 'mEnabledOverride=false'; then
  echo 'Face-down timeout override confirmed.'
else
  echo 'Face-down override unavailable or unconfirmed.'
fi
for delay in 0 3 10; do
  sleep "$delay"
  [ ! -f disable ] && [ ! -f remove ] || exit 0
  sh wake.sh && exit 0
done
echo 'Ambient suppression failed after three attempts.'
exit 1
