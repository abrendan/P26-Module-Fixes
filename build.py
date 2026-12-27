"""Assemble four reproducible Magisk-compatible archives from shared sources."""
from hashlib import sha256
from pathlib import Path
from subprocess import run
from zipfile import ZipFile, ZipInfo

ROOT = Path(__file__).resolve().parent
OUT = ROOT / 'dist'
WAKE = 'zinwa_wake_fix'
KEYS = 'zinwa_keyboard_wake_fix'
SPACE = 'zinwa_keyboard_space_fix'
AIO = 'zinwa_aio'
NAMES = {m: 'abrendan_P26_' + m.removeprefix('zinwa_') for m in (WAKE, KEYS, SPACE)}
NAMES[AIO] = 'abrendan_AIO_P26_fixes'


def files(name):
    def module(key):
        return ROOT / 'modules' / key

    src = module(name)
    parts = {item: (src / item).read_bytes() for item in ('module.prop', 'README.txt', 'action.sh', 'customize.sh')}
    parts['LICENSE'] = (ROOT / 'LICENSE').read_bytes()
    for filename in ('update-binary', 'updater-script'):
        path = 'META-INF/com/google/android/' + filename
        parts[path] = (module(WAKE) / path).read_bytes()
    if name in (WAKE, AIO):
        for item in ('service.sh', 'wake.sh', 'proximity.sh', 'uninstall.sh'):
            parts[item] = (module(WAKE) / item).read_bytes()
    if name in (SPACE, AIO):
        parts['space.sh'] = (module(SPACE) / 'space.sh').read_bytes()
        if name == SPACE:
            parts['service.sh'] = (module(SPACE) / 'service.sh').read_bytes()
        apk = (ROOT / 'overlay/KeyboardSpace.apk').read_bytes()
        if sha256(apk).hexdigest() != (ROOT / 'overlay/SHA256SUMS').read_text().split()[0]:
            raise ValueError('Overlay digest mismatch')
        parts['system/product/overlay/KeyboardSpace.apk'] = apk
    if name == AIO:
        for key, prefix in [(WAKE, 'wake'), (KEYS, 'keyboard'), (SPACE, 'space')]:
            parts[prefix + '-install.sh'] = (module(key) / 'customize.sh').read_bytes()
            parts[prefix + '-guide.txt'] = (module(key) / 'README.txt').read_bytes().replace(b'/modules/zinwa_wake_fix/', b'/modules/zinwa_aio/')
            if key == KEYS:
                parts[prefix + '-check.sh'] = (module(key) / 'action.sh').read_bytes()
    conflicts = ' '.join(k for k in NAMES if k != name) if name == AIO else AIO
    guard = f'''for other in {conflicts}; do
  for base in /data/adb/modules /data/adb/modules_update; do
    [ ! -d "$base/$other" ] || abort "Remove $other and reboot before switching packages."
  done
done
'''
    parts['customize.sh'] = guard.encode() + parts['customize.sh']
    if name != WAKE:
        shared = module('shared')
        parts['post-fs-data.sh'] = (shared / 'post-fs-data.sh').read_bytes()
        parts['customize.sh'] += b'\n' + (shared / 'install-mounts.sh').read_bytes()
        parts['action.sh'] = parts['action.sh'].replace(b'esac\n', b'esac\nif [ -f skip_mount ]; then cat mount.log || echo "Early mount log missing; reboot fully."; fi\n', 1)
        if name == KEYS:
            parts['service.sh'] = (src / 'service.sh').read_bytes()
            parts['customize.sh'] += b'set_perm "$MODPATH/service.sh" 0 0 0755\n'
    return parts


def build(name):
    parts = files(name)
    meta = dict(line.split('=', 1) for line in parts['module.prop'].decode().splitlines())
    version, code = ('1.3', '130') if name == WAKE else ('1.3.2', '132')
    if (meta['id'], meta['version'], meta['versionCode'], meta['author']) != (name, version, code, 'abrendan'):
        raise ValueError(f'Check metadata: {name}')
    path = OUT / (NAMES[name] + '.zip')
    with ZipFile(path, 'w') as archive:
        for item, data in sorted(parts.items()):
            executable = item.endswith(('.sh', 'update-binary'))
            if executable:
                run(['sh', '-n'], input=data, check=True)
            info = ZipInfo(item)
            info.create_system = 3
            info.external_attr = (0o100755 if executable else 0o100644) << 16
            archive.writestr(info, data)
    with ZipFile(path) as archive:
        if archive.testzip() is not None:
            raise ValueError('Corrupt archive')
    return f'{sha256(path.read_bytes()).hexdigest()}  {path.name}\n'


if __name__ == '__main__':
    OUT.mkdir(exist_ok=True)
    sums = ''.join(build(name) for name in NAMES)
    (OUT / 'SHA256SUMS').write_text(sums)
    print(sums, end='')
