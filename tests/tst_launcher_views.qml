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

        function chooseCategory(id) {
            const button = findChild(host, "categoryPicker");
            verify(button && button.visible);
            mouseClick(button);
            const menu = findChild(host, "categoryMenu");
            tryCompare(menu, "opened", true);
            const row = findChild(menu.contentItem, "category:" + id);
            verify(row && row.visible);
            mouseClick(row);
            tryCompare(menu, "visible", false);
            tryVerify(() => host.editor && host.editor.activeFocus);
        }

        function test_categorySelector() {
            configure({ showCategories: true, favorites: ["org.demo.Art.desktop"], showFileCategories: true });
            const all = findChild(host, "quick:All");
            const favorites = findChild(host, "quick:Favorites");
            verify(all && favorites && all.visible && favorites.visible);
            tryVerify(() => favorites.x >= all.x + all.width);
            mouseClick(favorites);
            tryCompare(host, "selectedCategory", "Favorites");
            mouseClick(all);
            tryCompare(host, "selectedCategory", "All");
            const picker = findChild(host, "categoryPicker");
            mouseClick(picker);
            const menu = findChild(host, "categoryMenu");
            tryCompare(menu, "opened", true);
            compare(menu.contentItem.model, ["Graphics", "Office", "Other"]);
            keyClick(Qt.Key_Escape);
            tryCompare(menu, "visible", false);
            compare(host.hides, 0);
            mouseClick(picker);
            tryCompare(menu, "opened", true);
            keyClick(Qt.Key_Down);
            keyClick(Qt.Key_Return);
            tryCompare(host, "selectedCategory", "Office");
            tryCompare(menu, "visible", false);
            mouseClick(all);
            host.currentTabIndex = 1;
            host.input.text = "photo";
            verify(!findChild(host, "quick:Favorites")?.visible);
            chooseCategory("Images");
            compare(host.selectedFileCategory, "Images");
            compare(host.input.text, "photo");
            compare(host.selectedCategory, "All");
            mouseClick(picker);
            tryCompare(menu, "opened", true);
            host.currentTabIndex = 2;
            tryCompare(menu, "visible", false);
            compare(host.launches, 0);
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
            host.editor.cursorPosition = 0;
            keyClick(Qt.Key_Right, Qt.ControlModifier);
            compare(host.editor.cursorPosition, 1);
            compare(host.selectedCategory, "Graphics");
            keyClick(Qt.Key_Backspace);
            compare(names(), ["Art"]);
            compare(findChild(host, "categoryPicker").text, "Graphics");
            chooseCategory("Other");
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

        function test_filesCategories() {
            host.currentTabIndex = 1;
            verify(!host.categoryStrip.visible);
            host.input.text = "one two";
            host.editor.cursorPosition = 0;
            keyClick(Qt.Key_Right, Qt.ControlModifier);
            compare(host.editor.cursorPosition, 4);
            compare(host.selectedFileCategory, "All");
            host.input.text = "";
            configure({ showCategories: true, showFileCategories: true,
                        fileCategoryOrder: ["All", "Images", "Documents"], hiddenFileCategories: ["All", "Documents"] });
            verify(host.categoryStrip.visible);
            compare(host.categoryStrip.model.map(c => c.id), ["All", "Images", "Folders", "Videos", "Audio", "Code", "Archives", "Other"]);
            compare(host.categoryStrip.accessibleName, "File categories");
            keyClick(Qt.Key_Right, Qt.ControlModifier);
            compare(host.selectedFileCategory, "Images");
            keyClick(Qt.Key_A);
            keyClick(Qt.Key_Left);
            compare(host.input.text, "a");
            compare(host.editor.cursorPosition, 0);
            verify(host.categoryStrip.visible);
            compare(host.selectedFileCategory, "Images");
            host.rtl = true;
            keyClick(Qt.Key_Right, Qt.ControlModifier);
            compare(host.selectedFileCategory, "All");
            keyClick(Qt.Key_Left, Qt.ControlModifier);
            compare(host.selectedFileCategory, "Images");
            host.currentTabIndex = 0;
            compare(host.selectedCategory, "All");
            host.input.text = "";
            chooseCategory("Graphics");
            compare(host.selectedCategory, "Graphics");
            host.currentTabIndex = 1;
            compare(host.selectedFileCategory, "Images");
            compare(host.hides, 0);
        }

        function sendFile(request, path) {
            request.received(JSON.stringify([{ name: path.split("/").pop(), path: path, isDir: false }]));
        }

        function test_fileFavorites() {
            const path = "/fixture/one 'é'.png";
            configure({ showCategories: true, favorites: ["org.demo.Art.desktop"], showFileCategories: true });
            host.currentTabIndex = 1;
            sendFile(host.fileSearchRequest, path);
            compare(host.results.get(0).payload, path);
            let row = findChild(host, "row0");
            mouseClick(row, 107, 22);
            compare(host.writtenKey, "launcher.fileFavorites");
            compare(host.settings.launcher.fileFavorites, [path]);
            compare(host.settings.launcher.favorites, ["org.demo.Art.desktop"]);
            compare(host.flushes, 1);
            keyClick(Qt.Key_Right, Qt.ControlModifier);
            compare(host.selectedFileCategory, "Favorites");
            tryVerify(() => host.fileSearchRequest?.inputJson === JSON.stringify([path]));
            sendFile(host.fileSearchRequest, path);
            row = findChild(host, "row0");
            mouseClick(row, 20, 20, Qt.RightButton);
            compare(host.settings.launcher.fileFavorites, []);
            compare(host.settings.launcher.favorites, ["org.demo.Art.desktop"]);
            compare(host.flushes, 2);
            compare(host.writes, 2);
            compare(host.hides, 0);
            compare(host.launches, 0);
            compare(host.selectedFileCategory, "All");
            verify(!host.visibleFileCategories.some(c => c.id === "Favorites"));
            tryVerify(() => host.fileSearchRequest?.command[0] === "serpantinum-core");
        }

        function test_staleFileResults() {
            configure({ showFileCategories: true });
            host.currentTabIndex = 1;
            const old = host.fileSearchRequest;
            host.input.text = "second";
            verify(!old.running);
            sendFile(old, "/stale/debounce");
            compare(names(), []);
            host.input.text = "";
            host.executeFileSearch("");
            sendFile(old, "/stale/query-aba");
            compare(names(), []);

            const beforeCategory = host.fileSearchRequest;
            host.selectCategory("Images");
            verify(!beforeCategory.running);
            host.selectCategory("All");
            host.executeFileSearch("");
            sendFile(beforeCategory, "/stale/category-aba");
            compare(names(), []);

            const beforeTab = host.fileSearchRequest;
            host.currentTabIndex = 0;
            verify(!beforeTab.running);
            sendFile(beforeTab, "/stale/apps");
            compare(names(), ["Art", "Misc", "Widget", "Writer"]);
            host.currentTabIndex = 1;
            sendFile(beforeTab, "/stale/tab-aba");
            compare(names(), []);

            const beforeClose = host.fileSearchRequest;
            host.isVisible = false;
            verify(!beforeClose.running);
            sendFile(beforeClose, "/stale/closed");
            compare(names(), []);
            host.isVisible = true;
            host.executeFileSearch("");
            sendFile(beforeClose, "/stale/reopened");
            compare(names(), []);
            sendFile(host.fileSearchRequest, "/fixture/current.txt");
            compare(names(), ["current.txt"]);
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
