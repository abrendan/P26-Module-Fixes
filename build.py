"""Build only the explicitly listed module files, with stable timestamps and modes."""
from hashlib import sha256
from pathlib import Path
from subprocess import run
from zipfile import ZipFile, ZipInfo

ROOT = Path(__file__).resolve().parent
OUT = ROOT / 'dist'
COMMON = ['module.prop', 'README.txt', 'action.sh', 'customize.sh',
          'META-INF/com/google/android/update-binary', 'META-INF/com/google/android/updater-script']
MODULES = {'zinwa_keyboard_wake_fix': [],
           'zinwa_wake_fix': ['proximity.sh', 'wake.sh', 'service.sh', 'uninstall.sh']}


def build(name, extras):
    src = ROOT / 'modules' / name
    meta = dict(line.split('=', 1) for line in (src / 'module.prop').read_text().splitlines())
    if (meta['id'], meta['version'], meta['versionCode'], meta['author']) != (name, '1.1', '110', 'abrendan'):
        raise ValueError(f'Check metadata: {name}')
    path = OUT / (name + '.zip')
    with ZipFile(path, 'w') as archive:
        for item in COMMON + extras + ['Magisk-LICENSE.txt']:
            source = (ROOT if item == 'Magisk-LICENSE.txt' else src) / item
            executable = item.endswith(('.sh', 'update-binary'))
            if executable:
                run(['sh', '-n', source], check=True)
            info = ZipInfo(item)
            info.create_system = 3
            info.external_attr = (0o100755 if executable else 0o100644) << 16
            archive.writestr(info, source.read_bytes())
    with ZipFile(path) as archive:
        if archive.testzip() is not None:
            raise ValueError('Corrupt archive')
    return f'{sha256(path.read_bytes()).hexdigest()}  {path.name}\n'


if __name__ == '__main__':
    OUT.mkdir(exist_ok=True)
    sums = ''.join(build(*entry) for entry in MODULES.items())
    (OUT / 'SHA256SUMS').write_text(sums)
    print(sums, end='')
