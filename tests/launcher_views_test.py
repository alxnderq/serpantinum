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
import "Categories.js" as Categories
import "SearchProviders.js" as SearchProviders
Item {
    id: launcherWindow
    width: 600; height: 280
    property bool isVisible: false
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
    readonly property alias input: editor
    readonly property alias results: appModel
    property alias settings: Config.rawSettings
    function reloadSettings(next) { settings = next; Config.settingsLoaded(); }
    readonly property var appListLoader: ({ item: null })
    readonly property var appGridLoader: ({ item: null })
    Component.onCompleted: { Config.settingsLoaded(); isVisible = true; }
    function s(n) { return n; }
    function grabInputFocus() { editor.forceActiveFocus(); }
    function activateIndex(index) { launches++; }
    function evaluateMath(query) { return null; }
    Timer { id: keyboardNavTimer }
    Timer { id: filterDebounceTimer }
    ListModel { id: appModel }
    QtObject { id: emojiModel; property int count: 10 }
    QtObject { id: LauncherController; function hide() { launcherWindow.hides++; } }
    QtObject { id: PluginManager; property var launcherProviders: [
        { prefix: "p:", global: true, key: "plugin", obj: { query: text => [{ title: text }] } }
    ] }
    QtObject { id: WindowRegistry; function getWidgetLauncherEntries(i18n) {
        return [{ id: "widget", name: "Widget" }];
    } }
    QtObject { id: I18n; property bool rtl: false; property int layoutDirection: Qt.LeftToRight
        function t(key, fallback) { return typeof fallback === "string" ? fallback : key; } }
    QtObject { id: ThemeBackend; property color surface0: "black"
        property color text: "white"; property color mauve: "violet"
        property color crust: "black"; property string fontFamily: "sans"; property string iconFont: "sans"
        property int borderRadius: 8; property bool glassActive: false; property bool liquidGlass: false }
    QtObject { id: Festive; property bool decorations: false }
    QtObject {
        id: Config
        property var rawSettings: ({ launcher: { width: 600 } })
        signal settingsLoaded()
        function setSetting(key, value) {
            let next = JSON.parse(JSON.stringify(rawSettings));
            next.launcher.favorites = value;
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
        Item { id: tabSwitch; y: 36; height: 28 }
        FocusScope {
            id: searchInput
            width: parent.width; height: 36
            property alias text: editor.text
            TextInput {
                id: editor; anchors.fill: parent
                onTextChanged: launcherWindow.executeFilter(text)
            }
            ''' + between("                    Keys.onDownPressed:", "                    Keys.onReturnPressed:") + '''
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
    ''' + settings + between("    readonly property real categoryAreaHeight:", "    property real targetLauncherHeight:") + between(
        "    function makeItem(", "    function grabInputFocus(") + between(
        "    function loadApps(", "    ListModel {\n        id: appModel") + between(
        "    property var pluginBase:", "    Instantiator {") + between(
        "    function isSubsequence(", "    property var pluginBase:") + between(
        "    function applyModelItems(", "    function activateIndex(") + between(
        "    Connections {\n        target: Config", "    Connections {\n        target: I18n") + '''
}
'''
    return re.sub(r"\b(Config|I18n|ThemeBackend|LauncherController|WindowRegistry|PluginManager|Festive|DesktopEntries)\b",
                  lambda match: match[0][0].lower() + match[0][1:], qml)


with tempfile.TemporaryDirectory(prefix="launcher-views-") as scratch:
    path = Path(scratch)
    home = path / "home"
    runtime = path / "runtime"
    home.mkdir()
    runtime.mkdir(mode=0o700)
    for file in ("Categories.js", "SearchProviders.js", "CategoryBar.qml", "FavoriteButton.qml"):
        shutil.copyfile(launcher / file, path / file)
    shutil.copyfile(root / "tests/tst_launcher_views.qml", path / "tst_launcher_views.qml")
    (path / "LauncherFixture.qml").write_text(fixture())
    env = dict(os.environ, HOME=str(home), XDG_RUNTIME_DIR=str(runtime), XDG_CONFIG_HOME=str(home),
               XDG_DATA_HOME=str(home), XDG_CACHE_HOME=str(home), QT_QPA_PLATFORM="offscreen", QT_QUICK_BACKEND="software")
    raise SystemExit(subprocess.call(["/usr/lib/qt6/bin/qmltestrunner", "-input", str(path / "tst_launcher_views.qml")], env=env))
