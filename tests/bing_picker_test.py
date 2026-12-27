"""Run the Bing picker model against isolated folders and settings."""
from pathlib import Path
import subprocess
import tempfile
import unittest


class BingPickerTest(unittest.TestCase):
    def test_archive_and_daily_settings(self):
        module = Path(__file__).resolve().parents[1] / 'src/quickshell/wallpaper'
        with tempfile.TemporaryDirectory() as tmp:
            root = Path(tmp)
            archive = root / 'Bing'
            archive.mkdir()
            (root / 'empty').mkdir()
            older = 'bing-en-US-20261226-UHD.jpg'
            for name in (older, 'bing-en-US-20261227-UHD.jpg', 'unrelated.jpg'):
                (archive / name).touch()
            (root / older).touch()
            picker = (module / 'WallpaperPicker.qml').read_text()
            start = picker.index('    function applyWallpaper(')
            apply = picker[start:picker.index('\n    }', start) + 6]
            case = root / 'tst_bing.qml'
            case.write_text('''import QtQuick
import QtTest
import "MODULE" as Wallpapers
TestCase {
    name: "BingPicker"
    id: window
    property string currentFilter: "Bing"
    property string targetWallName: ""
    property string srcDir: "LOCAL_PATH"
    property bool isApplying: false
    property var thumbLookup: ({})
    property var applied: []
    property var applyUnlockTimer: ({ restart: () => {} })
    property var wallpaperHistoryReader: ({ reload: () => {} })
    function getMonitorOutputs() { return "DP-2" }
    function getOriginalFileName(name) { return name }
    function getCleanBaseName(name) { return name }
    function setWallpaperOnMonitors(path, transition) { applied.push([path, transition]) }
    APPLY_METHOD
    QtObject {
        id: settings
        property string source: "local"
        property bool running: true
        function getSetting(key, fallback) {
            return key === "wallpaperCarousel.source" ? source : running
        }
        function setSetting(key, value) {
            if (key === "wallpaperCarousel.source") source = value
            else if (key === "wallpaperCarousel.enabled") running = value
            else fail(key)
        }
    }
    Wallpapers.BingArchive {
        id: bingArchive
        folder: Qt.resolvedUrl("Bing")
        config: settings
    }
    function test_archive() {
        const archive = bingArchive
        tryCompare(archive, "count", 2)
        compare(archive.items()[0].fileName, "bing-en-US-20261227-UHD.jpg")
        const old = archive.items()[1]
        compare(old.fileName, "OLDER")
        compare(old.fileUrl, String(Qt.resolvedUrl("Bing/OLDER")))
        compare(archive.pathFor(old.fileName), "OLD_PATH")
        applyWallpaper(old.fileName, false)
        compare(applied, [["OLD_PATH", "fade"]])
        verify(settings.running && settings.source === "local")
        compare(srcDir, "LOCAL_PATH")
        currentFilter = "All"
        isApplying = false
        applyWallpaper(old.fileName, false)
        compare(applied[1], ["LOCAL_PATH/OLDER", "fade"])
        archive.folder = Qt.resolvedUrl("empty")
        tryCompare(archive, "count", 0)
        compare(archive.items().length, 0)
        compare(archive.pathFor(old.fileName), "")
    }
    function test_daily() {
        const archive = bingArchive
        for (const source of ["local", "bing"]) {
            for (const enabled of [false, true]) {
                settings.source = source
                settings.running = enabled
                compare(archive.daily, enabled && source === "bing")
                archive.setDaily(false)
                compare(settings.running, source === "local" && enabled)
                compare(settings.source, source)
                archive.setDaily(true)
                verify(archive.daily && settings.running && settings.source === "bing")
            }
        }
    }
}
'''.replace('MODULE', module.as_uri()).replace('OLDER', older)
                .replace('OLD_PATH', str(archive / older)).replace('LOCAL_PATH', tmp)
                .replace('APPLY_METHOD', apply))
            result = subprocess.run(['qmltestrunner', '-input', str(case)],
                                    env={'PATH': '/usr/lib/qt6/bin:/usr/bin', 'HOME': tmp,
                                         'XDG_RUNTIME_DIR': tmp, 'QT_QPA_PLATFORM': 'offscreen',
                                         'QT_QUICK_BACKEND': 'software'},
                                    capture_output=True, text=True, timeout=20)
            self.assertEqual(result.returncode, 0, result.stdout + result.stderr)
            self.assertEqual(result.stderr, '')
            print(result.stdout, end='')


if __name__ == '__main__':
    unittest.main()
