#!/system/bin/sh
case "$0" in */*) cd "${0%/*}" || exit 1;; esac
[ ! -f space.log ] || { echo 'At boot:'; cat space.log; }
echo 'Now:'
sh space.sh check
