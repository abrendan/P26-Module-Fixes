#!/system/bin/sh
cd "${0%/*}" || exit 1
echo 'Zinwa Wake Fix 1.1 by abrendan'
[ ! -r status.log ] || cat status.log
exec sh proximity.sh test
