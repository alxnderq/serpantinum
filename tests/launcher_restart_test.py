"""Exercise the real Config singleton across immediate Quickshell restarts."""
import json
import os
from pathlib import Path
import shutil
import subprocess
import tempfile
import unittest


SHELL = '''import QtQuick
import Quickshell
import "src/quickshell" as Shell

ShellRoot {
    Component.onDestruction: Shell.Config.flushOnExit()
    Timer {
        interval: 0
        running: Shell.Config.dataReady
        onTriggered: {
            if (Shell.Config.settingsJsonPath !== Quickshell.env("QS_SETTINGS")) {
                Qt.quit();
                return;
            }
            console.log("BEFORE", JSON.stringify(Shell.Config.rawSettings));
            if (Quickshell.env("EDIT") === "queued") {
                const next = Shell.Config.getSetting("launcher", {});
                next.gridRows = 5;
                Shell.Config.replaceSettings(Object.assign({}, Shell.Config.rawSettings, {launcher: next}));
            }
            if (Quickshell.env("EDIT") !== "no") {
                Shell.Config.setSetting("launcher.favorites", ["org.demo.App"]);
                Shell.Config.flushWrite();
            }
            Qt.callLater(Qt.quit);
        }
    }
}
'''


class LauncherRestart(unittest.TestCase):
    def test_immediate_exit(self):
        self.check_restart('yes', 4)

    def test_exit_during_another_write(self):
        self.check_restart('queued', 5)

    def test_first_save(self):
        self.check_restart('new', None)

    def check_restart(self, mode, rows):
        with tempfile.TemporaryDirectory() as directory:
            root = Path(directory)
            source = Path(__file__).resolve().parents[1] / 'src/quickshell'
            shutil.copytree(source, root / 'src/quickshell')
            shell = root / 'shell.qml'
            shell.write_text(SHELL)
            target = root / 'settings.json'
            initial = {'general': {'language': 'es'}, 'launcher': {'gridRows': 4, 'showCategories': True}}
            if mode == 'new':
                initial = {}
                target = settings = root / 'new' / 'settings.json'
                expected = {'launcher': {'favorites': ['org.demo.App']}}
            else:
                target.write_text(json.dumps(initial))
                settings = root / 'linked.json'
                settings.symlink_to(target)
                expected = {**initial, 'launcher': {**initial['launcher'], 'gridRows': rows, 'favorites': ['org.demo.App']}}
            for edit, before in [(mode, initial), ('no', expected)]:
                env = dict(PATH=os.defpath, LANG='C.UTF-8', HOME=directory, XDG_RUNTIME_DIR=directory,
                           DBUS_SESSION_BUS_ADDRESS=f'unix:path={root}/no-bus', EDIT=edit,
                           QS_SETTINGS=str(settings), QT_QPA_PLATFORM='offscreen', QT_QUICK_BACKEND='software')
                run = subprocess.run(['quickshell', '--no-color', '-p', str(shell)], env=env,
                                     text=True, capture_output=True, timeout=8)
                log = run.stdout + run.stderr
                self.assertEqual(run.returncode, 0, log)
                self.assertEqual([json.loads(line.split('BEFORE ', 1)[1]) for line in log.splitlines()
                                  if 'BEFORE ' in line], [before], log)
                self.assertEqual(settings.is_symlink(), mode != 'new')
                self.assertEqual(json.loads(target.read_text()), expected)


if __name__ == '__main__':
    unittest.main()
