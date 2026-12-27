"""Run launcher settings QtTests inside Quickshell, which supplies the QML plugins."""

import os
from pathlib import Path
import shutil
import subprocess
import tempfile


def main():
    qml = Path(__file__).with_name("tst_launcher_settings.qml").resolve()
    source = qml.parents[1] / "src"
    with tempfile.TemporaryDirectory(prefix="launcher-settings-") as scratch:
        sandbox = Path(scratch) / "config"
        # Quickshell only resolves JavaScript imports within its config directory.
        shutil.copytree(source / "quickshell", sandbox / "src" / "quickshell")
        languages = sandbox / "src" / "assets" / "languages"
        languages.mkdir(parents=True)
        for locale in ("en", "es", "ru"):
            shutil.copyfile(source / "assets" / "languages" / f"{locale}.json", languages / f"{locale}.json")
        shell = sandbox / "shell.qml"
        shell.write_text(qml.read_text().replace('"../src/', '"src/'), encoding="utf-8")
        settings = Path(scratch) / "launcher-settings.json"
        settings.write_text('{"general":{"language":"en","muteSfx":true},"theme":{"matugen":false}}\n')
        env = {
            "PATH": os.defpath,
            "LANG": "C.UTF-8",
            "HOME": scratch,
            "XDG_RUNTIME_DIR": scratch,
            "QS_SETTINGS": str(settings),
            "DBUS_SESSION_BUS_ADDRESS": f"unix:path={scratch}/no-bus",
            "QT_QPA_PLATFORM": "offscreen",
            "QT_QUICK_BACKEND": "software",
        }
        run = subprocess.run(
            ["quickshell", "--no-color", "-p", str(shell)],
            env=env, text=True, stdout=subprocess.PIPE, stderr=subprocess.STDOUT, timeout=20,
        )
    print(run.stdout, end="")
    print(f"Quickshell exit: {run.returncode}")
    # The Quickshell process exit status does not include the QtTest results.
    passed = "LauncherSettings totals: 6 passed, 0 failed, 0 skipped" in run.stdout
    return 0 if run.returncode == 0 and passed else 1


if __name__ == "__main__":
    raise SystemExit(main())
