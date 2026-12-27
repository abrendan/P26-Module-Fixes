#!/system/bin/sh
case "$0" in */*) cd "${0%/*}" || exit 1;; esac
umask 077
n=0
while [ "$(getprop sys.boot_completed)" != 1 ]; do
  [ "$n" -lt 150 ] || exit 1
  sleep 2
  n=$((n+1))
done
[ ! -f disable ] && [ ! -f remove ] || exit 0
sh space.sh apply </dev/null 2>&1 | cat > space.log
