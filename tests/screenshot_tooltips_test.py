"""Run the screenshot tooltip checks without launching the shell or compositor."""

import json
from pathlib import Path
import re
import subprocess
import tempfile
import unittest


REPO = Path(__file__).resolve().parents[1]


class ScreenshotTooltipsTest(unittest.TestCase):
    def test_native_tooltip(self):
        with tempfile.TemporaryDirectory(prefix="screenshot-tooltips-", dir="/tmp") as scratch:
            result = subprocess.run(
                [
                    "qmltestrunner", "-input", str(REPO / "tests/tst_screenshot_tooltips.qml")
                ],
                env={
                    "PATH": "/usr/lib/qt6/bin:/usr/bin",
                    "HOME": scratch,
                    "XDG_CACHE_HOME": scratch,
                    "XDG_CONFIG_HOME": scratch,
                    "XDG_RUNTIME_DIR": scratch,
                    "QT_QPA_PLATFORM": "offscreen",
                    "QT_QUICK_BACKEND": "software",
                    "LC_ALL": "C",
                },
                capture_output=True,
                text=True,
                timeout=30,
            )
        self.assertEqual(result.returncode, 0, result.stdout + result.stderr)
        self.assertEqual(result.stderr, "")
        self.assertNotIn("QWARN", result.stdout)
        print(result.stdout, end="")

    def test_english_and_spanish_tooltip_labels(self):
        overlay = (REPO / "src/quickshell/screenshot/ScreenshotOverlay.qml").read_text()
        keys = set(re.findall(r'"screenshot\.tooltip\.([a-z_]+)"(?=[,)])', overlay))
        tools = overlay.split("readonly property var annotationTools: [", 1)[1].split("]", 1)[0]
        keys.update("tool_" + (tool or "pointer") for tool in re.findall(r'id: "([a-z]*)"', tools))
        for lang in ("en", "es"):
            with self.subTest(lang=lang):
                languages = REPO / "src/assets/languages"
                screenshot = json.loads((languages / f"{lang}.json").read_text())["screenshot"]
                self.assertTrue(screenshot["copy_to_clipboard"].strip())
                self.assertEqual(set(screenshot.get("tooltip", {})), keys)
                self.assertTrue(all(value.strip() for value in screenshot["tooltip"].values()))


if __name__ == "__main__":
    unittest.main()
