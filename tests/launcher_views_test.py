"""Run native Qt interactions against Launcher.qml with shell services replaced."""
import os
import re
from pathlib import Path
import shutil
import subprocess
import tempfile
import textwrap


root = Path(__file__).resolve().parents[1]
launcher = root / "src/quickshell/launcher"
source = (launcher / "Launcher.qml").read_text()


def between(start, end):
    first = source.index(start)
    return textwrap.dedent(source[first:source.index(end, first)])


def fixture():
    # Quickshell's live Shell.qml reload rejects inline favorite button types.
    if source.count('FavoriteButton {') != 2 or 'component AppFavoriteButton:' in source:
        raise AssertionError('Both layouts must instantiate the registered FavoriteButton directly')
    settings = between("    readonly property bool showCategories:", "    property bool specialQuery:")
    bar = between("                CategoryBar {", "                Item {\n                    id: listContainer")
    # Retain the real pointer targets in each delegate, omitting its glass and icon rendering.
    end = "                                        }\n                                    }"
    list_mouse = between("                                            MouseArea {\n                                                id: ma\n", end)
    grid_mouse = between("                                            MouseArea {\n                                                id: appGridMa\n", end)
    qml = '''import QtQuick
import "reusables/inputs"
import "Categories.js" as Categories
import "FileCategories.js" as FileCategories
import "UnitQuery.js" as UnitQuery
import "SearchProviders.js" as SearchProviders
Item {
    id: launcherWindow
    width: 600; height: 280
    property bool isVisible: false
    property bool mountedReady: false
    property string providerRoot: ""
    property int launches: 0
    property int hides: 0
    property int writes: 0
    property int flushes: 0
    property string writtenKey: ""
    property bool _destroyed: false
    property int configRevision: 0
    property string _lastLauncherConfigJson: ""
    property bool smartRanking: false
    property bool isKeyboardNav: false
    property int currentTabIndex: 0
    property string currentTabId: "apps"
    property bool _applyingSavedTab: false
    property var tabs: [ { id: "apps", run: executeFilter }, { id: "files", debounce: 80, run: executeFileSearch }, { id: "emojis" } ]
    property string pendingQuery: ""
    property int selectedAppIndex: 0
    property int selectedEmojiIndex: 0
    property int gridColumns: 2
    property bool specialQuery: false
    property bool appGridActive: grid && currentTabIndex === 0 && !specialQuery
    property bool grid: false
    property int tileWidth: 120
    readonly property alias categoryStrip: categoryBar
    property var rawLauncherSettings: Config.rawSettings.launcher
    property var allApps: []
    property string searchProvider: "google"
    readonly property alias input: searchInput
    readonly property var editor: searchInput.currentWindow?.activeFocusItem
    readonly property alias results: appModel
    property alias settings: Config.rawSettings
    function reloadSettings(next) { settings = next; Config.settingsLoaded(); }
    readonly property var appListLoader: ({ item: null })
    readonly property var appGridLoader: ({ item: null })
    Component.onCompleted: { I18n.rtl = false; Config.settingsLoaded(); isVisible = true; }
    function s(n) { return n; }
    function grabInputFocus() { searchInput.forceInputFocus(); }
    function activateIndex(index) { launches++; }
    function evaluateMath(query) { return null; }
    ''' + between("    function handleEscape()", "\n    }") + '''
    }
    Shortcut { sequence: "Escape"; onActivated: if (!launcherWindow.handleEscape()) launcherWindow.hides++ }
    function saveLastTab() {}
    function applyVisibleState() {}
    Timer { id: keyboardNavTimer }
    Timer { id: filterDebounceTimer; onTriggered: launcherWindow.runCurrentTabFilter(launcherWindow.pendingQuery) }
    QtObject { id: Caching; property string serpantinumDir: launcherWindow.providerRoot }
    ListModel { id: appModel }
    QtObject { id: emojiModel; property int count: 10 }
    QtObject { id: LauncherController; function hide() { launcherWindow.hides++; } }
    QtObject { id: PluginManager; property var launcherProviders: [
        { prefix: "p:", global: true, key: "plugin", obj: { query: text => [{ title: text }] } }
    ] }
    QtObject { id: WindowRegistry; function getWidgetLauncherEntries(i18n) {
        return [{ id: "widget", name: "Widget" }];
    } }
    property bool rtl: false
    onRtlChanged: I18n.rtl = rtl
    QtObject { id: Festive; property bool decorations: false }
    QtObject {
        id: Config
        property var rawSettings: ({ launcher: { width: 600 } })
        signal settingsLoaded()
        function setSetting(key, value) {
            let next = JSON.parse(JSON.stringify(rawSettings));
            next.launcher[key.split(".")[1]] = value;
            launcherWindow.writtenKey = key;
            launcherWindow.writes++;
            rawSettings = next;
        }
        function flushWrite() { launcherWindow.flushes++; settingsLoaded(); }
    }
    QtObject {
        id: DesktopEntries
        property var applications: ({ values: [
            { id: "org.demo.Art.desktop", name: "Art", categories: ["Graphics"] },
            { id: "org.demo.Misc", name: "Misc", categories: ["GTK"] },
            { id: "org.demo.Writer.desktop", name: "Writer", categories: ["Office"] }
        ] })
    }
    Item {
        id: contentContainer
        anchors.fill: parent
        property bool isSearchAtBottom: false
        Item { id: tabSwitch; y: 36; height: 28; property int currentIndex: 0 }
        Input {
            id: searchInput
            width: parent.width; height: 36
            unfocusOnOutsideClick: false
            ''' + between("                    editorKeyHandler:", "                    onTextEdited:") + between(
                "                    Keys.onDownPressed:", "                    Keys.onReturnPressed:") + '''
        }
        Connections {
            target: searchInput
            function onTextChanged() {
                if (launcherWindow.currentTabIndex !== 1) launcherWindow.executeFilter(searchInput.text);
            }
        }
        ''' + bar + '''
        Item {
            y: 115; width: parent.width; height: 45
            visible: !launcherWindow.appGridActive
            Repeater { model: appModel; delegate: Item {
                x: index * 120; width: 120; height: 44
                id: delegateRoot
                readonly property bool isSelected: index === launcherWindow.selectedAppIndex
                objectName: "row" + index
                ''' + list_mouse + '''
            } }
        }
        Item {
            y: 115; width: parent.width; height: 90
            visible: launcherWindow.appGridActive
            Repeater { model: appModel; delegate: Item {
                x: index * tileWidth; width: tileWidth; height: 80
                id: appGridDelegateRoot
                readonly property bool isSelected: index === launcherWindow.selectedAppIndex
                objectName: "tile" + index
                ''' + grid_mouse + '''
            } }
        }
    }
    ''' + settings + between("    function runCurrentTabFilter(", "    property string _lastSavedTab:") + between(
        "    onCurrentTabIndexChanged:", "    FileView {") + between(
        "    property var fileSearchRequest:", "    readonly property bool windowsTabActive:") + between(
        "    readonly property var _fileExtIcons:", "    Timer {\n        id: keyboardNavTimer") + between(
        "    onIsVisibleChanged:", "    onMountedReadyChanged:") + between(
        "    readonly property real categoryAreaHeight:", "    property real targetLauncherHeight:") + between(
        "    function makeItem(", "    function grabInputFocus(") + between(
        "    function loadApps(", "    ListModel {\n        id: appModel") + between(
        "    property var pluginBase:", "    Instantiator {") + between(
        "    function isSubsequence(", "    property var pluginBase:") + between(
        "    function applyModelItems(", "    function activateIndex(") + between(
        "    Connections {\n        target: Config", "    Connections {\n        target: I18n") + '''
}
'''
    return re.sub(r"\b(Config|LauncherController|WindowRegistry|PluginManager|Festive|DesktopEntries|Caching)\b",
                  lambda match: match[0][0].lower() + match[0][1:], qml)


def prepare(path):
    home = path / "home"
    runtime = path / "runtime"
    home.mkdir()
    runtime.mkdir(mode=0o700)
    for file in ("Categories.js", "FileCategories.js", "SearchProviders.js", "CategoryBar.qml", "CategoryChoice.qml", "FavoriteButton.qml"):
        shutil.copyfile(launcher / file, path / file)
    # The fixture is flat, so the converter sits next to the script that imports it.
    (path / "UnitQuery.js").write_text((launcher / "UnitQuery.js").read_text()
                                       .replace("../quickactions/actions/", ""))
    shutil.copyfile(launcher.parent / "quickactions/actions/ConverterEngine.js", path / "ConverterEngine.js")
    inputs = path / "reusables/inputs"
    inputs.mkdir(parents=True)
    # qmltestrunner cannot load the Quickshell built-in import used only for clipboard here.
    source_inputs = launcher.parent / "reusables/inputs"
    (inputs / "Input.qml").write_text((source_inputs / "Input.qml").read_text().replace("import Quickshell\n", ""))
    shutil.copyfile(source_inputs / "AnimatedCharField.qml", inputs / "AnimatedCharField.qml")
    (inputs.parent / "GlassFill.qml").write_text('''import QtQuick
Item { property bool active: false; property real radius; property color tintColor; property real press; property real tintAmount }
''')
    (inputs.parent / "StyledScrollBar.qml").write_text('import QtQuick.Controls\nScrollBar {}\n')
    (path / "qmldir").write_text(''.join(f"singleton {name} 1.0 {name}.qml\n" for name in ("I18n", "ThemeBackend", "Sounds")))
    (path / "I18n.qml").write_text('''pragma Singleton
import QtQuick
QtObject {
    property bool rtl: false
    property int layoutDirection: rtl ? Qt.RightToLeft : Qt.LeftToRight
    property int textAlignment: rtl ? Text.AlignRight : Text.AlignLeft
    function t(key, fallback) { return typeof fallback === "string" ? fallback : key; }
}
''')
    (path / "ThemeBackend.qml").write_text('''pragma Singleton
import QtQuick
QtObject {
    property color surface0: "black"; property color surface1: "black"; property color text: "white"
    property color blue: "blue"; property color mauve: "violet"; property color crust: "black"
    property color subtext0: "white"; property color red: "red"; property color peach: "orange"
    property string fontFamily: "sans"; property string iconFont: "sans"
    property int borderRadius: 8; property bool glassActive: false; property bool liquidGlass: false
}
''')
    (path / "Sounds.qml").write_text('pragma Singleton\nimport QtQuick\nQtObject { function playSfx(path) {} }\n')
    (path / "LauncherFixture.qml").write_text(fixture())
    return dict(PATH=os.defpath, LANG="C.UTF-8", HOME=str(home), XDG_RUNTIME_DIR=str(runtime),
                XDG_CONFIG_HOME=str(home), XDG_DATA_HOME=str(home), XDG_CACHE_HOME=str(home),
                DBUS_SESSION_BUS_ADDRESS=f"unix:path={path}/no-bus", QS_SETTINGS=str(path / "settings.json"),
                QT_QPA_PLATFORM="offscreen", QT_QUICK_BACKEND="software")


if __name__ == "__main__":
    with tempfile.TemporaryDirectory(prefix="launcher-views-") as scratch:
        path = Path(scratch)
        env = prepare(path)
        (path / "FileSearch.qml").write_text('''import QtQuick
QtObject {
    required property string inputJson
    property var command
    property bool running
    signal received(string output)
}
''')
        shutil.copyfile(root / "tests/tst_launcher_views.qml", path / "tst_launcher_views.qml")
        raise SystemExit(subprocess.call(["/usr/lib/qt6/bin/qmltestrunner", "-input", str(path / "tst_launcher_views.qml")], env=env))
