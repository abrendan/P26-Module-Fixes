#!/system/bin/sh
# KernelSU-Next runs this before Android scans overlays and input devices.
# Never wait for Android services in this blocking stage.
case "$0" in */*) cd "${0%/*}" || exit 1;; esac
[ -d payload ] && [ -f skip_mount ] || exit 0
[ ! -e disable ] && [ ! -e remove ] || exit 0
umask 077
exec >mount.log 2>&1
base=$(pwd -P) || exit 1
[ "$(getprop ro.build.version.sdk)" = 37 ] || { echo 'Unsupported Android version'; exit 1; }
case "$(getprop ro.product.device)" in P26|Q25|p26|q25) ;; *) exit 1;; esac

# Bind mounts must expose the same original files and directories, not empty
# placeholders. Batch stat calls to keep the blocking boot stage short.
originals() (
  set --
  for e in "$dir"/* "$dir"/.[!.]* "$dir"/..?*; do
    [ -e "$e" ] || continue
    [ -L "$e" ] && continue
    [ "$e" = "$target" ] && continue
    set -- "$@" "$e"
  done
  [ "$#" = 0 ] || stat -c '%d:%i %n' "$@"
)

# Avoid depending on OverlayFS. Build a complete mirror off to the
# side before publishing it; never cover a live directory with an empty one.
mirror() (
  fail_step() { echo "Mirror failed ($file): $1"; exit 1; }
  # MS_MOVE requires a non-shared parent. Isolate only our scratch mount,
  # never change propagation on /data or on a system directory.
  work="$base/.mirror"
  stage="$work/tree"
  mkdir -p "$work" || fail_step staging
  mount -t tmpfs -o mode=0700,nosuid,nodev,noexec,size=64k tmpfs "$work" || fail_step scratch
  trap 'umount -l "$work"' EXIT
  mount --make-private "$work" || fail_step private
  mkdir "$stage" || fail_step tree
  mount -t tmpfs -o mode=0755,nosuid,nodev,noexec,size=2m tmpfs "$stage" || fail_step tmpfs
  chcon "$context" "$stage" || fail_step labeling
  for entry in "$dir"/* "$dir"/.[!.]* "$dir"/..?*; do
    [ -e "$entry" ] || [ -L "$entry" ] || continue
    out="$stage/${entry##*/}"
    if [ -L "$entry" ]; then
      ln -s "$(readlink "$entry")" "$out" || fail_step "preserving ${entry##*/}"
      continue
    elif [ -d "$entry" ]; then
      mkdir "$out" || fail_step "preserving ${entry##*/}"
    elif [ -f "$entry" ]; then
      touch "$out" || fail_step "preserving ${entry##*/}"
    else
      fail_step "unsupported ${entry##*/}"
    fi
    mount -o bind "$entry" "$out" || fail_step "preserving ${entry##*/}"
  done
  # Keep the new file's bytes in the tree, not behind an empty bind target.
  cp "$src" "$stage/$file" || fail_step payload
  chmod 0644 "$stage/$file" || fail_step permissions
  chcon "$context" "$stage/$file" || fail_step file-label
  cmp "$src" "$stage/$file" || fail_step staged-content
  # A one-argument remount relies on mount-table discovery, which can fail
  # during early boot. Supply both source and filesystem type explicitly.
  mount -t tmpfs -o remount,ro,nosuid,nodev,noexec tmpfs "$stage" || fail_step read-only
  # Move the tree with all original child mounts intact. Cleanup detaches
  # only the now empty scratch parent.
  mount --move "$stage" "$dir" || fail_step move
)

# Use a file bind for replacements, and merge just one leaf directory for
# additions. No writes to the original partitions, no persistent mount rules.
attach() (
  target=$1; src=$2; dir=${target%/*}; file=${target##*/}
  [ -s "$src" ] && [ -d "$dir" ] && [ ! -L "$target" ] || exit 1
  context=u:object_r:system_file:s0
  case "$dir" in /vendor/*) context=u:object_r:vendor_file:s0;; esac
  if [ -f "$target" ]; then
    if cmp -s "$src" "$target"; then echo "Already active: $file"; exit 0; fi
    case "$file" in *.idc) ;; *) echo "Name conflict: $file"; exit 1;; esac
    mount -o bind "$src" "$target" || exit 1
    point=$target; kind=bind
  else
    [ ! -e "$target" ] || exit 1
    point=$dir
    before=$(originals) || { echo "Cannot inventory $dir"; exit 1; }
    if mirror; then
      kind=mirror
    else
      echo "Trying OverlayFS: $file"
      mount -t overlay -o "ro,nosuid,nodev,noexec,lowerdir=${src%/*}:$dir" overlay "$dir" || exit 1
      kind=overlay
    fi
  fi
  if ! cmp "$src" "$target"; then
    echo "Content verification failed: $file ($kind)"
    ls -ln "$src" "$target"
    umount -l "$point"
    exit 1
  fi
  if [ "$kind" = mirror ]; then
    if ! after=$(originals) || [ "$before" != "$after" ]; then
      echo "Original file verification failed: $dir; reverting"
      umount -l "$point"
      exit 1
    fi
  fi
  echo "Verified $kind: $file"
)
keyboard() {
  path=$(cat target.txt) || return 1
  case "$path" in *..*|*[!a-zA-Z0-9_./-]*) return 1;; esac
  case "$path" in
    /system/usr/idc/*.idc) cfg="$base/payload${path#/system}";;
    /vendor/usr/idc/*.idc|/system_ext/usr/idc/*.idc|/product/usr/idc/*.idc) cfg="$base/payload$path";;
    *) return 1;;
  esac
  [ "${path%/*}" = "/$(echo "$path" | cut -d/ -f2)/usr/idc" ] || return 1
  kl=usr/keylayout/ZinwaInternalNoWake.kl
  if [ -f "$base/payload/$kl" ]; then
    attach "/system/$kl" "$base/payload/$kl" || return 1
  fi
  attach "$path" "$cfg"
}
echo 'KernelSU standalone mounts 1.3.2'
failed=0
if [ -f target.txt ]; then keyboard || { echo 'Keyboard mount failed'; failed=1; }; fi
if [ -f space.sh ]; then
  attach /product/overlay/KeyboardSpace.apk "$base/payload/product/overlay/KeyboardSpace.apk" || {
    echo 'Product overlay mount failed'; failed=1;
  }
fi
exit "$failed"
