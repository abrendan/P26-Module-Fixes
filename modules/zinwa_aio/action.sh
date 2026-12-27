#!/system/bin/sh
cd "${0%/*}" || exit 1
result=0
cat status.log || result=1
sh keyboard-check.sh || result=1
sh space-check.sh || result=1
exit "$result"
