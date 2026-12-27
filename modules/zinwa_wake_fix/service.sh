#!/system/bin/sh
case "$0" in */*) cd "${0%/*}" || exit 1;; esac
umask 077
# Keep Binder shell-command FDs off files in /data/adb. Only cat opens the log.
start() {
  n=0
  while [ "$(getprop sys.boot_completed)" != 1 ]; do
    [ "$n" -lt 150 ] || { echo 'Boot wait timed out.'; return 1; }
    sleep 2
    n=$((n+1))
  done
  [ ! -f disable ] && [ ! -f remove ] || return 0
  if [ -f space.sh ]; then
    sh space.sh apply || echo 'Keyboard overlay failed. Run Action for current state.'
  fi
  if [ -f keyboard-check.sh ]; then
    sh ./keyboard-check.sh || echo "Physical keyboard check failed."
  fi
  sh proximity.sh restore || echo 'Check outstanding proximity test in README.'
  face=no; ambient=no
  for delay in 0 3 10 20; do
    sleep "$delay"
    [ ! -f disable ] && [ ! -f remove ] || return 0
    if [ "$face" = no ] && cmd power set-face-down-detector false &&
        dumpsys power | grep -q 'mEnabledOverride=false'; then
      face=yes
    fi
    if [ "$ambient" = no ] && sh wake.sh; then ambient=yes; fi
    [ "$face:$ambient" = yes:yes ] && break
  done
  echo "Boot verified: ambient=$ambient face-down=$face"
}
start </dev/null 2>&1 | cat > status.log
