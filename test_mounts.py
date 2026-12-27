"""Linux-only mount regression test. Requires unprivileged user namespaces."""
from pathlib import Path
from subprocess import run
from tempfile import TemporaryDirectory

import build


def check_mounts():
    # Only use synthetic targets in a fresh private mount namespace. Android
    # properties and SELinux labeling are not available in this environment.
    script = build.files(build.AIO)['post-fs-data.sh'].decode()
    assert script.count('target=$1;') == 1
    script = script.replace('target=$1;', 'target="$PWD/stock$1";')
    prelude = '''
getprop(){ case "$1" in *sdk) echo 37;; *) echo P26;; esac; }
chcon(){ :; }
mount(){
  # Model a mount frontend silently dropping the recursive flag.
  if [ "$2" = rbind ]; then command mount -o bind "$3" "$4"; return; fi
  if [ "$2" = overlay ]; then echo 'OverlayFS unavailable'; return 1; fi
  command mount "$@"
}
'''
    with TemporaryDirectory() as folder:
        root = Path(folder)
        for marker in ['skip_mount', 'space.sh']:
            (root / marker).touch()
        (root / 'target.txt').write_text('/system/usr/idc/keyboard.idc')
        (root / 'run.sh').write_text(prelude + script)
        checks = ['sh run.sh || { cat mount.log; exit 1; }']
        for source, target, name in [('usr/idc', 'system/usr/idc', 'keyboard.idc'),
                                     ('product/overlay', 'product/overlay', 'KeyboardSpace.apk')]:
            payload = root / 'payload' / source
            stock = root / 'stock' / target
            payload.mkdir(parents=True)
            (stock / 'config').mkdir(parents=True)
            (payload / name).write_bytes(build.files(build.AIO)['system/product/overlay/KeyboardSpace.apk']
                                         if name.endswith('.apk') else b'keyboard.doNotWakeByDefault = 1\n')
            (stock / 'original').write_text('stock')
            (stock / 'config/stock.xml').write_text('xml')
            checks.extend([
                f'grep -F "Verified mirror: {name}" mount.log',
                f'cmp payload/{source}/{name} stock/{target}/{name}',
                f'test "$(cat stock/{target}/original)" = stock',
                f'test "$(cat stock/{target}/config/stock.xml)" = xml',
            ])
        run(['unshare', '-Urnm', '--propagation', 'private', 'sh', '-ec', '\n'.join(checks)],
            cwd=root, check=True, timeout=15)
        assert not (root / 'stock/product/overlay/KeyboardSpace.apk').exists()
        assert not (root / 'stock/system/usr/idc/keyboard.idc').exists()


if __name__ == '__main__':
    check_mounts()
