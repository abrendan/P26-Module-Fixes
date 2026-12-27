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

# Fallback for kernels without OverlayFS. Build a complete mirror off to the
# side before publishing it; never cover a live directory with an empty one.
mirror() (
  stage="$base/.mirror"
  mkdir -p "$stage" || exit 1
  mount -t tmpfs -o mode=0755,nosuid,nodev,noexec,size=1m tmpfs "$stage" || exit 1
  trap 'umount -l "$stage"' EXIT
  chcon "$context" "$stage" || exit 1
  for entry in "$dir"/* "$dir"/.[!.]* "$dir"/..?*; do
    [ -e "$entry" ] || [ -L "$entry" ] || continue
    out="$stage/${entry##*/}"
    if [ -L "$entry" ]; then
      ln -s "$(readlink "$entry")" "$out" || exit 1
      continue
    elif [ -d "$entry" ]; then
      mkdir "$out" || exit 1
    elif [ -f "$entry" ]; then
      touch "$out" || exit 1
    else
      exit 1
    fi
    mount -o bind "$entry" "$out" || exit 1
  done
  touch "$stage/$file" && mount -o bind "$src" "$stage/$file" || exit 1
  mount -o remount,ro,nosuid,nodev,noexec "$stage" || exit 1
  mount -o rbind "$stage" "$dir" || exit 1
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
    if mount -t overlay -o "ro,nosuid,nodev,noexec,lowerdir=${src%/*}:$dir" overlay "$dir"; then
      kind=overlay
    else
      mirror || exit 1
      kind=mirror
    fi
  fi
  if ! cmp -s "$src" "$target"; then
    umount -l "$point"
    exit 1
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
echo 'KernelSU standalone mounts'
failed=0
if [ -f target.txt ]; then keyboard || { echo 'Keyboard mount failed'; failed=1; }; fi
if [ -f space.sh ]; then
  attach /product/overlay/KeyboardSpace.apk "$base/payload/product/overlay/KeyboardSpace.apk" || {
    echo 'Product overlay mount failed'; failed=1;
  }
fi
exit "$failed"
