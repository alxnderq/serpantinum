pragma ComponentBehavior: Bound
import QtQuick
import QtTest
import Quickshell
import Quickshell.Io
import "../src/quickshell" as Shell
import "../src/quickshell/guide" as Guide
import "../src/quickshell/launcher/Categories.js" as Categories
import "../src/quickshell/launcher/FileCategories.js" as FileCategories

ShellRoot {
    Window {
        id: testWindow
        width: 850
        height: 800
        visible: true
    }

    QtObject {
        id: guideContext
        property int currentTab: 0
        property bool visible: true
        function s(value) { return value; }
    }

    Component {
        id: tabComponent
        Guide.LauncherTab {
            rootObj: guideContext
            tabIndex: 0
        }
    }

    FileView {
        id: settingsFile
        path: Shell.Config.settingsJsonPath
        blockLoading: true
        printErrors: false
    }

    TestCase {
        id: test
        name: "LauncherSettings"
        windowShown: testWindow.visible
        when: windowShown

        // Quickshell does not install qmltestrunner's QtTest log sink.
        onCompletedChanged: {
            if (completed)
                console.log(`LauncherSettings totals: ${qtest_results.passCount} passed, ${qtest_results.failCount} failed, ${qtest_results.skipCount} skipped`);
        }

        property Item tab
        readonly property var settings: ({
            general: { language: "en", muteSfx: true },
            theme: { matugen: false },
            launcher: {
                favorites: ["org.demo.App", "org.demo.App.desktop"],
                appLayout: "grid", gridRows: 4, width: 820, smartRanking: false,
                extra: { value: "unchanged" }
            }
        })

        function initTestCase() {
            // Never write through Config without an explicit isolated settings path.
            const runtime = Quickshell.env("XDG_RUNTIME_DIR");
            verify(runtime && Shell.Config.settingsJsonPath === runtime + "/launcher-settings.json");
            tryCompare(Shell.Config, "dataReady", true);
            tryCompare(Shell.I18n, "isReady", true);
        }

        function init() {
            Shell.Config.replaceSettings(settings);
            checkSettings({});
            tab = createTemporaryObject(tabComponent, testWindow.contentItem);
            verify(tab);
        }

        function cleanup() {
            if (qtest_results.failed)
                console.error("Failed: " + qtest_results.functionName);
        }

        function control(name, parent) {
            const item = findChild(parent || tab, name);
            if (!item)
                console.error("Missing control: " + name);
            verify(item, "Missing control: " + name);
            return item;
        }

        function action(category, name) {
            return control(name, control("launcherCategoryRow:" + category));
        }

        function press(item) {
            verify(item.visible && item.enabled);
            item.forceActiveFocus();
            keyClick(Qt.Key_Space);
        }

        function checkSettings(patch) {
            const expected = Object.assign({}, settings, {
                launcher: Object.assign({}, settings.launcher, patch)
            });
            compare(Shell.Config.getSetting("launcher", {}), expected.launcher);
            tryVerify(() => {
                settingsFile.reload();
                const text = settingsFile.text();
                return text && Shell.Config.areEqual(JSON.parse(text), expected);
            }, 3000, "The isolated settings file must contain exactly the expected settings");
        }

        function test_enableDisable() {
            const toggle = control("launcherShowCategories");
            const reset = control("launcherCategoryReset");
            compare(toggle.checked, false);
            tryCompare(reset, "visible", false);
            checkSettings({});

            press(toggle);
            compare(toggle.checked, true);
            tryCompare(reset, "visible", true);
            checkSettings({ showCategories: true });

            press(toggle);
            compare(toggle.checked, false);
            tryCompare(reset, "visible", false);
            checkSettings({ showCategories: false });

            Shell.I18n.currentLang = "es";
            tryVerify(() => toggle.Accessible.name === "Mostrar categorías");
            Shell.I18n.currentLang = "ru";
            tryVerify(() => toggle.Accessible.name === "Показывать категории");
            Shell.I18n.currentLang = "en";
        }

        function test_reorderAndNormalize() {
            const rawOrder = ["Utility", "Unknown", "Utility"];
            Shell.Config.updateJsonBulk({ "launcher.showCategories": true, "launcher.categoryOrder": rawOrder });
            const up = action("Utility", "moveUp");
            const down = action("Utility", "moveDown");
            tryCompare(down, "visible", true);
            compare(up.enabled, false);
            compare(action("Other", "moveDown").enabled, false);
            checkSettings({ showCategories: true, categoryOrder: rawOrder });

            press(down);
            const expected = Categories.defaultOrder().filter(id => id !== "Utility");
            expected.splice(1, 0, "Utility");
            compare(up.enabled, true);
            const utility = control("launcherCategoryRow:Utility");
            const all = control("launcherCategoryRow:All");
            tryVerify(() => utility.y > all.y);
            checkSettings({ showCategories: true, categoryOrder: expected });

            press(up);
            expected.splice(1, 1);
            expected.unshift("Utility");
            compare(up.enabled, false);
            checkSettings({ showCategories: true, categoryOrder: expected });
        }

        function clickCategoryAction(row, action) {
            tryVerify(() => {
                row.ensureVisibleInFlickable();
                // A row is visible before the expanding group stops clipping its controls.
                for (let item = action.parent; item; item = item.parent) {
                    if (item.clip && !item.contains(action.mapToItem(item, action.width / 2, action.height / 2)))
                        return false;
                }
                return true;
            }, 3000, "The category control must be inside the expanded group and viewport");
            mouseClick(action);
        }

        function test_hideShowAndProtectAll() {
            const rawHidden = ["All", "Utility", "Utility", "Unknown"];
            Shell.Config.updateJsonBulk({ "launcher.showCategories": true, "launcher.hiddenCategories": rawHidden });
            const utilityRow = control("launcherCategoryRow:Utility");
            const utility = control("categoryVisibility", utilityRow);
            const all = control("launcherCategoryRow:All");
            const allVisibility = control("categoryVisibility", all);
            tryCompare(utility, "visible", true);
            verify(all.visible);
            verify(!allVisibility.enabled);
            clickCategoryAction(all, allVisibility);
            compare(utility.Accessible.name, "Show Utilities");
            checkSettings({ showCategories: true, hiddenCategories: rawHidden });

            clickCategoryAction(utilityRow, utility);
            compare(utility.Accessible.name, "Hide Utilities");
            checkSettings({ showCategories: true, hiddenCategories: [] });

            press(utility);
            compare(utility.Accessible.name, "Show Utilities");
            checkSettings({ showCategories: true, hiddenCategories: ["Utility"] });
        }

        function test_resetPreservesLatestFavoritesAndOptions() {
            const patch = {
                showCategories: true, categoryOrder: ["Other"], hiddenCategories: ["Favorites"],
                showFileCategories: true, fileCategoryOrder: ["Images"], hiddenFileCategories: ["Audio"],
                fileFavorites: [Quickshell.env("HOME") + "/notes.txt"]
            };
            const bulk = {};
            for (const key of Object.keys(patch))
                bulk["launcher." + key] = patch[key];
            Shell.Config.updateJsonBulk(bulk);
            const reset = control("launcherCategoryReset");
            tryCompare(reset, "visible", true);
            checkSettings(patch);

            const latestFavorites = ["org.demo.App.desktop", "org.demo.app"];
            Shell.Config.setSetting("launcher.favorites", latestFavorites);
            press(reset);
            checkSettings(Object.assign({}, patch, {
                favorites: latestFavorites, categoryOrder: Categories.defaultOrder(), hiddenCategories: []
            }));
            compare(control("launcherShowCategories").checked, true);
            compare(action("All", "moveUp").enabled, false);
            compare(action("Favorites", "categoryVisibility").Accessible.name, "Hide Favorites");
        }

        function test_fileCategoriesAreIndependent() {
            const toggle = control("launcherShowFileCategories");
            const reset = control("launcherFileCategoryReset");
            compare(toggle.checked, false);
            tryCompare(reset, "visible", false);
            checkSettings({});

            const patch = {
                showCategories: true, categoryOrder: ["Utility"], hiddenCategories: ["Other"],
                fileFavorites: [Quickshell.env("HOME") + "/Report.txt", Quickshell.env("HOME") + "/report.txt"]
            };
            Shell.Config.updateJsonBulk({
                "launcher.showCategories": patch.showCategories,
                "launcher.categoryOrder": patch.categoryOrder,
                "launcher.hiddenCategories": patch.hiddenCategories,
                "launcher.fileFavorites": patch.fileFavorites
            });
            compare(toggle.checked, false);
            checkSettings(patch);
            press(toggle);
            patch.showFileCategories = true;
            tryCompare(reset, "visible", true);
            checkSettings(patch);

            const images = control("launcherFileCategoryRow:Images");
            const videos = control("launcherFileCategoryRow:Videos");
            press(control("moveDown", images));
            patch.fileCategoryOrder = ["All", "Favorites", "Folders", "Documents", "Videos",
                                       "Images", "Audio", "Code", "Archives", "Other"];
            tryVerify(() => images.y > videos.y);
            checkSettings(patch);

            const visibility = control("categoryVisibility", images);
            verify(!control("categoryVisibility", control("launcherFileCategoryRow:All")).enabled);
            compare(visibility.Accessible.name, "Hide Images");
            press(visibility);
            compare(visibility.Accessible.name, "Show Images");
            patch.hiddenFileCategories = ["Images"];
            checkSettings(patch);

            press(reset);
            patch.fileCategoryOrder = FileCategories.defaultOrder();
            patch.hiddenFileCategories = [];
            checkSettings(patch);
            compare(control("launcherShowCategories").checked, true);
            compare(visibility.Accessible.name, "Hide Images");

            press(toggle);
            patch.showFileCategories = false;
            tryCompare(reset, "visible", false);
            checkSettings(patch);

            Shell.I18n.currentLang = "es";
            tryVerify(() => toggle.Accessible.name === "Mostrar categorías de archivos" && images.title === "Imágenes");
            Shell.I18n.currentLang = "ru";
            tryVerify(() => toggle.Accessible.name === "Показывать категории файлов" && images.title === "Изображения");
            Shell.I18n.currentLang = "en";
        }
    }
}
