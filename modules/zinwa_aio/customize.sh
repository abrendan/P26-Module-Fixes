ui_print 'Zinwa All-in-One P26 Fixes 1.2.1 by abrendan'
# Keyboard setup sets recursive permissions; restore script modes afterwards.
. "$MODPATH/space-install.sh"
. "$MODPATH/wake-install.sh"
. "$MODPATH/keyboard-install.sh"
for script in "$MODPATH"/*.sh; do set_perm "$script" 0 0 0755; done
