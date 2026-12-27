"""Run Launcher file dispatch with native Quickshell processes in an isolated home."""
import json
from pathlib import Path
import shutil
import subprocess
import sys
import tempfile
import unittest

sys.dont_write_bytecode = True
from launcher_views_test import launcher, prepare, root


class LauncherFileSearch(unittest.TestCase):
    def test_native_dispatch(self):
        with tempfile.TemporaryDirectory(prefix="launcher-file-search-") as scratch:
            path = Path(scratch)
            env = prepare(path)
            home = Path(env["HOME"])
            favorite = home / "one; 'é'.png"
            favorite.touch()
            favorite.with_suffix(".txt").touch()
            Path(env["QS_SETTINGS"]).write_text(json.dumps({"launcher": {
                "showFileCategories": False, "fileFavorites": [str(favorite)],
            }}))
            provider_root = path / "provider root"
            provider = provider_root / "scripts/launcher/files_by_type.py"
            provider.parent.mkdir(parents=True)
            shutil.copyfile(root / "src/scripts/launcher/files_by_type.py", provider)
            env["PROVIDER_ROOT"] = str(provider_root)

            core = path / "serpantinum-core"
            core.write_text('''#!/usr/bin/python3
import json, os, sys
print(json.dumps([dict(name=json.dumps(sys.argv[1:], separators=(",", ":")),
                       path=os.environ["HOME"] + "/core", isDir=False)]))
''')
            core.chmod(0o700)
            env["PATH"] = f"{path}:{env['PATH']}"
            shutil.copyfile(launcher / "FileSearch.qml", path / "FileSearch.qml")
            with (path / "qmldir").open("a") as qmldir:
                qmldir.write("LauncherFixture 1.0 LauncherFixture.qml\n")
                for line in (launcher / "qmldir").read_text().splitlines():
                    if line.startswith(("FileSearch ", "FavoriteButton ", "CategoryBar ", "CategoryChoice ")):
                        qmldir.write(line + "\n")
            shell = path / "shell.qml"
            shutil.copyfile(root / "tests/tst_launcher_file_search.qml", shell)
            run = subprocess.run(["quickshell", "--no-color", "-p", str(shell)], env=env,
                                 text=True, capture_output=True, timeout=10)
            log = run.stdout + run.stderr
            self.assertEqual(run.returncode, 0, log)
            self.assertNotIn("FAIL FILES", log)
            self.assertEqual([line.split("PASS FILES ", 1)[1] for line in log.splitlines() if "PASS FILES " in line],
                             ["Disabled", "All", "Images", "Favorites"], log)


if __name__ == "__main__":
    unittest.main(verbosity=2)
