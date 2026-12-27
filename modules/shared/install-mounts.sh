# Run after all component installers, before KernelSU partitions system/.
set_perm "$MODPATH/post-fs-data.sh" 0 0 0755 || abort 'Cannot prepare boot hook.'
if [ "${KSU:-}" = true ] && [ "${APATCH:-}" != true ]; then
  [ -d "$MODPATH/system" ] || abort 'Missing keyboard payload.'
  mv "$MODPATH/system" "$MODPATH/payload" || abort 'Cannot stage standalone files.'
  touch "$MODPATH/skip_mount" || abort 'Cannot isolate mount handling.'
  ui_print '- KernelSU: using built-in early mounts. No mounting module required.'
else
  ui_print '- Using native manager mounts.'
fi
