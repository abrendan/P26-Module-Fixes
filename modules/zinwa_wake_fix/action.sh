#!/system/bin/sh
case "$0" in */*) cd "${0%/*}" || exit 1;; esac
echo 'Zinwa Wake Fix 1.2.1 by abrendan'
[ ! -r status.log ] || cat status.log
exec sh proximity.sh test
