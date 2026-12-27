import QtQuick
import Quickshell
import Quickshell.Io
import "."

ShellRoot {
    id: test
    property int stage: 0
    readonly property var cases: [
        ["Disabled", "no ; split"], ["All", "still ; one"],
        ["Images", "~/one; 'é'"], ["Favorites", "one; 'é'"]
    ]

    FileView {
        id: settings
        path: Quickshell.env("QS_SETTINGS")
        blockLoading: true
    }
    LauncherFixture {
        id: host
        providerRoot: Quickshell.env("PROVIDER_ROOT")
    }
    Timer {
        interval: 0
        running: true
        onTriggered: {
            host.reloadSettings(JSON.parse(settings.text()));
            host.input.text = "  " + test.cases[0][1] + "  ";
            host.currentTabIndex = 1;
        }
    }
    Connections {
        target: host.results
        function onCountChanged() {
            if (host.currentTabIndex === 1 && host.results.count > 0) Qt.callLater(test.checkResults);
        }
    }

    function checkResults() {
        const [category, query] = cases[stage];
        const usesCore = stage < 2;
        const path = usesCore ? Quickshell.env("HOME") + "/core" : host.fileFavorites[0];
        const name = usesCore ? JSON.stringify(["launcher", "files", query]) : path.split("/").pop();
        const row = host.results.get(0);
        if (host.results.count !== 1 || row.kind !== "file" || row.payload !== path || row.description !== path || row.name !== name) {
            console.error("FAIL FILES", category, row.name, row.kind, row.payload, row.description);
            Qt.quit();
            return;
        }
        console.log("PASS FILES", category);
        if (++stage === cases.length) {
            Qt.quit();
            return;
        }
        host.reloadSettings({ launcher: { showFileCategories: true, fileFavorites: host.fileFavorites } });
        host.selectCategory(cases[stage][0]);
        host.input.text = "  " + cases[stage][1] + "  ";
    }
}
