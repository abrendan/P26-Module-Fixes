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


if __name__ == '__main__':
    unittest.main()
