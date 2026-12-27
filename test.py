"""Host-side smoke tests with fake services; never invoke Android settings."""
import os
import shutil
import subprocess
import tempfile
import unittest
from pathlib import Path

ROOT = Path(__file__).resolve().parent / 'modules'


class ModuleTests(unittest.TestCase):
    def setUp(self):
        tmp = tempfile.TemporaryDirectory()
        self.addCleanup(tmp.cleanup)
        self.work = Path(tmp.name)
        shutil.copytree(ROOT / 'zinwa_wake_fix', self.work, dirs_exist_ok=True)
        script = self.work / 'proximity.sh'
        script.write_text(script.read_text().replace('/data/adb/', './'))
        self.env = dict(os.environ, PATH=f'{self.work}:/usr/bin:/bin:' + os.environ['PATH'])
        for cmd, body in {
            'sleep': 'exit 0',
            'getprop': 'case $1 in sys.boot_completed) echo 1;; *sdk) echo 37;; *) echo P26;; esac',
            'dumpsys': 'echo mEnabledOverride=false',
            'device_config': '''echo "$*" >> events
case $1 in
 get) if [ -f value ]; then cat value; else echo null; fi;;
 put) echo "$4" > value;;
 delete) rm -f value;;
esac''',
            'cmd': '''echo "$*" >> events
case $2 in
 list-*) if [ ! -f tried ]; then touch tried; exit 1; fi
 if [ -f active ]; then echo '[other, zinwa_wake_fix_v1]'; else echo '[other]'; fi;;
 suppress-ambient-display) touch active;;
esac''',
        }.items():
            path = self.work / cmd
            path.write_text('#!/bin/sh\n' + body + '\n')
            path.chmod(0o755)

    def execute(self, *args, ok=True):
        result = subprocess.run(['sh', *args], cwd=self.work, env=self.env,
                                capture_output=True, text=True, timeout=5)
        self.assertEqual(result.returncode == 0, ok, result.stdout + result.stderr)

    def test_boot_retry_and_interrupted_trial(self):
        (self.work / 'zinwa_wake_fix.proximity').touch()
        (self.work / 'value').write_text('0.5')
        self.execute('./service.sh')
        self.assertFalse((self.work / 'value').exists())
        self.assertIn('set-face-down-detector false', (self.work / 'events').read_text())
        self.assertIn('registered', (self.work / 'status.log').read_text())

    def test_disabled(self):
        (self.work / 'disable').touch()
        self.execute('./service.sh')
        self.assertFalse((self.work / 'events').exists())

    def test_optional_trial(self):
        self.execute('./action.sh')
        self.assertIn('put systemui', (self.work / 'events').read_text())
        self.assertFalse((self.work / 'value').exists())
        self.assertFalse((self.work / 'zinwa_wake_fix.proximity').exists())

    def test_preserve_explicit_setting(self):
        (self.work / 'value').write_text('0.25')
        self.execute('./action.sh', ok=False)
        self.assertEqual((self.work / 'value').read_text(), '0.25')

    def test_keyboard_layout(self):
        # Exercise the layout transform against a sample, not the host's input hardware.
        script = (ROOT / 'zinwa_keyboard_wake_fix/customize.sh').read_text()
        transform = script[script.index("awk '/^["):script.index('layout=\'\'')]
        (self.work / 'input').write_text('key 30 A WAKE\nkey 31 S WAKE_DROPPED\nkey 116 POWER WAKE\nkey 143 WAKEUP\n')
        self.execute('-c', 'kl=input; scratch=out; ' + transform)
        self.assertEqual((self.work / 'out').read_text(), 'key 30 A\nkey 31 S\nkey 116 POWER WAKE\nkey 143 WAKEUP\n')


    def test_overlay_boot_and_read_only_check(self):
        import build
        for name in [build.AIO, build.SPACE]:
            for path, data in build.files(name).items():
                if path.endswith('.sh') and path != 'proximity.sh':
                    (self.work / path).write_bytes(data)
            for tool, body in [('settings', 'echo 2'), ('am', 'echo 0')]:
                file = self.work / tool
                file.write_text('#!/bin/sh\n' + body + '\n')
                file.chmod(0o755)
            cmd = self.work / 'cmd'
            if name == build.AIO:
                cmd.write_text('''#!/bin/sh
if [ "$1" = overlay ]; then
 case $2 in
 list) echo '[ ] dev.abrendan.p26.keyboardspace';;
 enable) touch requested;;
 set-priority) test -f requested && touch applied;;
 lookup) case $6 in
  *height) if test -f applied; then echo 0.0dip; else echo '@17105531 -> 48.0dip'; fi;;
  *) if test -f applied; then echo true; else echo false; fi;;
 esac;;
 esac
 exit 0
fi
# Reject regular log descriptors just like a restricted Android service.
if [ -f /dev/stdout ] || [ -f /dev/stderr ]; then exit 1; fi
''' + cmd.read_text())
            self.execute('space.sh', 'check', ok=False)
            self.assertFalse((self.work / 'requested').exists())
            self.execute('service.sh')
            self.assertTrue((self.work / 'applied').exists())
            self.execute('space.sh', 'check')
            if name == build.AIO:
                self.assertIn('ambient=yes face-down=yes', (self.work / 'status.log').read_text())
            for flag in ['requested', 'applied']:
                (self.work / flag).unlink()


class StandaloneTests(unittest.TestCase):
    def test_manager_selection(self):
        for manager in ['KSU=true', 'APATCH=true', 'MAGISK_VER_CODE=30000']:
            with self.subTest(manager=manager), tempfile.TemporaryDirectory() as folder:
                root = Path(folder)
                (root / 'system').mkdir()
                script = (ROOT / 'shared/install-mounts.sh').read_text()
                subprocess.run(['sh', '-c', manager + '''; MODPATH=$PWD
set_perm(){ :; }; ui_print(){ :; }; abort(){ exit 1; }
''' + script], check=True, cwd=root)
                self.assertEqual((root / 'payload').is_dir(), manager == 'KSU=true')
                self.assertEqual((root / 'skip_mount').exists(), manager == 'KSU=true')
                self.assertEqual((root / 'system').is_dir(), manager != 'KSU=true')

    def simulate(self, mode):
        # Fake filesystem operations in a private fixture, never issue host mounts.
        tmp = tempfile.TemporaryDirectory()
        self.addCleanup(tmp.cleanup)
        d = Path(tmp.name)
        for directory in ['payload/product/overlay', 'payload/vendor/usr/idc', 'stock/product/overlay', 'stock/vendor/usr/idc']:
            (d / directory).mkdir(parents=True)
        for marker in ['skip_mount', 'space.sh', mode]:
            (d / marker).touch()
        (d / 'target.txt').write_text('/vendor/usr/idc/Q25_keyboard.idc')
        (d / 'stock/vendor/usr/idc/Q25_keyboard.idc').write_text('original')
        (d / 'payload/vendor/usr/idc/Q25_keyboard.idc').write_text('patched')
        (d / 'payload/product/overlay/KeyboardSpace.apk').write_text('overlay')
        (d / 'stock/product/overlay/Other.apk').write_text('unrelated')
        script = (ROOT / 'shared/post-fs-data.sh').read_text().replace('target=$1;', 'target=$PWD/stock$1;')
        mock = '''getprop(){ case $1 in *sdk) echo 37;; *) echo Q25;; esac; }
chcon(){ :; }; umount(){ echo cleanup; }
mount(){
  echo "mount $*"
  [ ! -f deny ] || return 1
  case "$1" in
    --make-private) return 0;;
    --move) cp -r "$2/." "$3/" || return 1
      if [ -f lost-stock ]; then rm "$3/Other.apk"; fi
      if [ -f corrupt ]; then : > "$3/$file"; fi
      return 0;;
  esac
  case "$2" in
    bind) cp "$3" "$4";;
    overlay) [ -f overlay ] && cp "$src" "$target";;
    tmpfs) [ ! -f overlay ] || return 1
      case "$4" in remount,*) [ "$5" = tmpfs ] && [ -n "$6" ] && [ ! -f remount-denied ];; esac;;
    *) return 1;;
  esac
}
'''
        run = subprocess.run(['sh', '-c', mock + script], cwd=d, timeout=5)
        log = (d / 'mount.log').read_text() if (d / 'mount.log').exists() else ''
        if mode != 'lost-stock':
            self.assertEqual((d / 'stock/product/overlay/Other.apk').read_text(), 'unrelated')
        return run.returncode, log

    def test_native_and_mirror_mount_paths(self):
        for kind in ['overlay', 'mirror']:
            code, log = self.simulate(kind)
            self.assertEqual(code, 0, log)
            self.assertIn('Verified bind: Q25_keyboard.idc', log)
            self.assertIn(f'Verified {kind}: KeyboardSpace.apk', log)

    def test_missing_stock_file_is_rejected(self):
        code, log = self.simulate('lost-stock')
        self.assertNotEqual(code, 0)
        self.assertIn('Original file verification failed:', log)
        self.assertNotIn('Verified mirror:', log)

    def test_corrupt_published_file_is_rejected(self):
        code, log = self.simulate('corrupt')
        self.assertNotEqual(code, 0)
        self.assertIn('Content verification failed: KeyboardSpace.apk', log)
        self.assertNotIn('Verified mirror:', log)
        self.assertEqual(log.count('cleanup'), 2)

    def test_mount_denied_or_disabled(self):
        code, log = self.simulate('deny')
        self.assertNotEqual(code, 0)
        self.assertIn('Product overlay mount failed', log)
        self.assertNotIn('Verified', log)
        self.assertEqual(self.simulate('disable'), (0, ''))
        code, log = self.simulate('remount-denied')
        self.assertNotEqual(code, 0)
        self.assertIn('Mirror failed (KeyboardSpace.apk): read-only', log)


class ReleaseTests(unittest.TestCase):
    def test_packages(self):
        import build
        self.assertEqual(len(build.NAMES), 4)
        for name in build.NAMES:
            parts = build.files(name)
            expected = b'1.3\nversionCode=130' if name == build.WAKE else b'1.3.2\nversionCode=132'
            self.assertIn(b'version=' + expected + b'\nauthor=abrendan', parts['module.prop'])
            self.assertIn('LICENSE', parts)
            self.assertIn('service.sh', parts)
            self.assertEqual('post-fs-data.sh' in parts, name != build.WAKE)
            self.assertEqual('system/product/overlay/KeyboardSpace.apk' in parts,
                             name in (build.AIO, build.SPACE))

    def test_space_and_bundle(self):
        import build
        import tempfile
        for module in [build.SPACE, build.AIO]:
            with tempfile.TemporaryDirectory() as folder:
                work = Path(folder)
                for filename, data in build.files(module).items():
                    path = work / filename
                    path.parent.mkdir(parents=True, exist_ok=True)
                    path.write_bytes(data)
                # The real keyboard transform is tested above; simulate discovery here.
                (work / 'keyboard-install.sh').write_text('touch keyboard-staged\n')
                installer = (work / 'customize.sh').read_text().replace('/data/adb/', './')
                setup = '''BOOTMODE=true; MODPATH=$PWD
abort(){ echo "$1"; exit 1; }; ui_print(){ :; }; set_perm(){ :; }; set_perm_recursive(){ :; }
getprop(){ case "$1" in *sdk) echo 37;; *) echo P26;; esac; }
settings(){ cat mode; }
'''
                def install(mode):
                    (work / 'mode').write_text(mode)
                    return subprocess.run(['sh', '-c', setup + installer], cwd=work,
                                          capture_output=True, text=True)
                self.assertNotEqual(install('0').returncode, 0)
                result = install('2')
                self.assertEqual(result.returncode, 0, result.stderr)
                self.assertEqual((work / 'keyboard-staged').exists(), module == build.AIO)
                conflict = build.AIO if module == build.SPACE else build.KEYS
                (work / 'modules' / conflict).mkdir(parents=True)
                self.assertIn('Remove ' + conflict, install('2').stdout)


if __name__ == '__main__':
    unittest.main()
