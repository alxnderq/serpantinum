import QtQuick
import QtTest

Item {
    id: scene
    width: 600
    height: 280

    TestCase {
        name: "LauncherViews"
        when: windowShown

        property var fixture: Qt.createComponent("LauncherFixture.qml")
        property var host

        function init() {
            verify(fixture.status === Component.Ready, fixture.errorString());
            host = createTemporaryObject(fixture, scene);
            host.loadApps();
            host.executeFilter("");
            host.grabInputFocus();
        }

        function names() {
            return Array.from({ length: host.results.count }, (_, i) => host.results.get(i).name);
        }

        function configure(options) {
            host.reloadSettings({ launcher: Object.assign({ width: 600 }, options) });
            wait(0);
        }

        function test_disabledAndExistingRoutes() {
            verify(!host.categoryStrip || !host.categoryStrip.visible);
            compare(names(), ["Art", "Misc", "Widget", "Writer"]);
            let row = findChild(host, "row0");
            mouseClick(row, 20, 20, Qt.RightButton);
            compare(host.writes, 0);
            compare(host.launches, 0);
            mouseClick(row, 20, 20);
            compare(host.launches, 1);
            host.input.text = "widget";
            compare(names(), ["Widget", "widget"]);
            host.input.text = "p:plugin";
            compare(host.results.get(0).kind, "plugin");
            compare(names(), ["plugin"]);
            host.input.text = "> echo hello";
            compare(host.results.get(0).kind, "command");
            compare(host.results.get(0).payload, "echo hello");
            configure({ width: 700 });
            compare(host.hides, 1);
        }

        function test_categoriesAndKeyboard() {
            configure({ showCategories: true, categoryOrder: ["Graphics", "All"], hiddenCategories: ["All", "Office"] });
            verify(host.categoryStrip && host.categoryStrip.visible);
            compare(host.visibleCategories.map(c => c.id), ["Graphics", "All", "Other"]);
            host.grid = true;
            keyClick(Qt.Key_Right);
            compare(host.selectedAppIndex, 1);
            keyClick(Qt.Key_Left);
            compare(host.selectedAppIndex, 0);
            keyClick(Qt.Key_Left, Qt.ControlModifier);
            tryCompare(host, "selectedCategory", "Graphics");
            tryCompare(host.results, "count", 1);
            compare(names(), ["Art"]);
            keyClick(Qt.Key_W);
            verify(!host.categoryStrip.visible);
            compare(names(), ["Widget", "Writer", "w"]);
            host.input.cursorPosition = 0;
            keyClick(Qt.Key_Right, Qt.ControlModifier);
            compare(host.input.cursorPosition, 1);
            compare(host.selectedCategory, "Graphics");
            keyClick(Qt.Key_Backspace);
            compare(names(), ["Art"]);
            tryVerify(() => host.categoryStrip.currentItem?.text === "Graphics");
            tryVerify(() => host.categoryStrip.itemAtIndex(2) !== null);
            mouseClick(host.categoryStrip.itemAtIndex(2));
            tryCompare(host, "selectedCategory", "Other");
            tryVerify(() => names()[0] === "Misc");
            compare(names(), ["Misc"]);
            host.currentTabIndex = 2;
            verify(!host.categoryStrip.visible);
            keyClick(Qt.Key_Right);
            compare(host.selectedEmojiIndex, 1);
            keyClick(Qt.Key_Down);
            compare(host.selectedEmojiIndex, 6);
            keyClick(Qt.Key_Left, Qt.ControlModifier);
            compare(host.selectedCategory, "Other");
            compare(host.hides, 0);
        }

        function test_favorites_data() {
            return [{ tag: "list", grid: false, row: "row0", starY: 22 },
                    { tag: "grid", grid: true, row: "tile0", starY: 12 }];
        }

        function test_favorites(data) {
            configure({ showCategories: true });
            host.grid = data.grid;
            let row = findChild(host, data.row);
            verify(row);
            if (data.grid) mouseClick(row, 20, 20, Qt.RightButton);
            else mouseClick(row, 107, data.starY);
            compare(host.launches, 0);
            compare(host.writtenKey, "launcher.favorites");
            compare(host.settings.launcher, { width: 600, showCategories: true, favorites: ["org.demo.Art.desktop"] });
            compare(host.writes, 1);
            compare(host.flushes, 1);
            compare(host.hides, 0);
            compare(host.visibleCategories[1].id, "Favorites");
            keyClick(Qt.Key_Right, Qt.ControlModifier);
            tryCompare(host, "selectedCategory", "Favorites");
            tryCompare(host.results, "count", 1);
            if (data.grid) mouseClick(row, 107, data.starY);
            else mouseClick(row, 20, 20, Qt.RightButton);
            compare(host.launches, 0);
            compare(host.settings.launcher.favorites, []);
            compare(host.flushes, 2);
            tryCompare(host, "selectedCategory", "All");
            tryCompare(host.results, "count", 4);
            mouseClick(findChild(host, data.grid ? "tile2" : "row2"), 107, data.starY, Qt.RightButton);
            compare(host.writes, 2);
            compare(host.launches, 0);
            if (data.grid) host.tileWidth = 18;
            mouseClick(row, row.width / 2, data.grid ? 3 : data.starY);
            compare(host.launches, 1);
        }
    }
}
