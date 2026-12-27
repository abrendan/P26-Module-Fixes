#!/system/bin/sh
case "$0" in */*) cd "${0%/*}" || exit 1;; esac
result=0
echo 'Boot log (last 5 lines):'
tail -5 status.log || result=1
echo 'Keyboard space now:'
sh space.sh check || result=1
echo 'Physical keyboard:'
sh ./keyboard-check.sh || { echo 'Keyboard configuration not confirmed.'; result=1; }
echo 'Ambient suppression now:'
sh wake.sh status || result=1
exit "$result"
