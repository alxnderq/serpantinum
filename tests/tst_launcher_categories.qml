import QtQuick
import QtTest
import "../src/quickshell/launcher/Categories.js" as Categories

TestCase {
    name: "LauncherCategories"

    readonly property list<string> desktopCategories: ["Utility", "GTK", "AudioVideo", "Utility"]
    readonly property var defaultIds: ["All", "Favorites", "AudioVideo", "Development", "Education",
                                      "Game", "Graphics", "Network", "Office", "Science", "Settings",
                                      "System", "Utility", "Other"]

    function launcherItems() {
        return [
            { kind: "app", payload: "org.demo.Player", categoryIds: Categories.categoriesFor(desktopCategories) },
            { kind: "app", payload: "org.demo.Player.desktop", categoryIds: Categories.categoriesFor(["Utility"]) },
            { kind: "app", payload: "org.demo.Misc", categoryIds: Categories.categoriesFor([]) },
            { kind: "widget", payload: "widget-only" }
        ];
    }

    function ids(items) {
        return items.map(item => item.id);
    }

    function payloads(items) {
        return items.map(item => item.payload);
    }

    function test_definitionsAndLabels() {
        compare(Categories.ALL_ID, "All");
        compare(Categories.FAVORITES_ID, "Favorites");
        compare(Categories.defaultOrder(), defaultIds);
        let fallbackTranslator = { t: (key, fallback) => fallback };
        let localeTranslator = { t: (key, fallback) => key };
        let english = ["All apps", "Favorites", "Multimedia", "Development", "Education", "Games",
                       "Graphics", "Internet", "Office", "Science", "Settings", "System", "Utilities", "Other"];
        for (let i = 0; i < defaultIds.length; i++) {
            let id = defaultIds[i];
            compare(Categories.get(id).id, id);
            verify(Categories.get(id).icon.length > 0);
            compare(Categories.label(id, fallbackTranslator), english[i]);
            compare(Categories.label(id, localeTranslator), "applauncher.category." + id.toLowerCase());
        }
        compare(Categories.get("all"), null);
        compare(Categories.label("all", localeTranslator), "");
    }

    function test_normalizeSettings() {
        let order = ["Utility", "Favorites", "Utility", "all", "All", false];
        let hidden = ["All", "Favorites", "Utility", "Utility", "utility", false];
        compare(Categories.normalizeOrder(order), ["Utility", "Favorites", "All", "AudioVideo", "Development",
                                                  "Education", "Game", "Graphics", "Network", "Office", "Science",
                                                  "Settings", "System", "Other"]);
        compare(Categories.normalizeHidden(hidden), ["Favorites", "Utility"]);
        compare(order, ["Utility", "Favorites", "Utility", "all", "All", false]);
        compare(hidden, ["All", "Favorites", "Utility", "Utility", "utility", false]);
        compare(Categories.normalizeOrder("Utility"), defaultIds);
        compare(Categories.normalizeHidden("Utility"), []);
    }

    function test_classification() {
        compare(Categories.categoriesFor(desktopCategories), ["AudioVideo", "Utility"]);
        compare(Categories.categoriesFor(["Game", "Other", "Development", "Favorites", "All"]), ["Development", "Game"]);
        compare(Categories.categoriesFor(["GTK", "game"]), ["Other"]);
        compare(Categories.categoriesFor([]), ["Other"]);
        compare(Categories.categoriesFor(null), ["Other"]);
        compare(Categories.categoriesFor("AudioVideo;Utility;"), ["Other"]);
    }

    function test_visibleCounts() {
        let items = launcherItems();
        let favorites = ["org.demo.Player", "org.demo.Player", "org.demo.player", "missing", "widget-only"];
        let visible = Categories.visibleCategories(items, favorites, ["Utility", "Favorites"], ["All", "Other"]);
        compare(ids(visible), ["Utility", "Favorites", "All", "AudioVideo"]);
        compare(visible.map(category => category.count), [2, 1, 3, 1]);
        compare(visible.map(category => category.icon), ids(visible).map(id => Categories.get(id).icon));
        compare(ids(Categories.visibleCategories(items, favorites, [], ["Favorites"])), ["All", "AudioVideo", "Utility", "Other"]);
        let empty = Categories.visibleCategories([], favorites, [], ["All"]);
        compare(ids(empty), ["All"]);
        compare(empty[0].count, 0);
        compare(payloads(items), ["org.demo.Player", "org.demo.Player.desktop", "org.demo.Misc", "widget-only"]);
        compare(favorites, ["org.demo.Player", "org.demo.Player", "org.demo.player", "missing", "widget-only"]);
    }

    function test_filterAndFallback() {
        let items = launcherItems();
        let favorites = ["org.demo.Player.desktop", "org.demo.misc", "widget-only"];
        let visible = Categories.visibleCategories(items, favorites, [], []);
        verify(!Categories.isFavorite(items[0], favorites));
        verify(Categories.isFavorite(items[1], favorites));
        verify(!Categories.isFavorite(items[2], favorites));
        verify(!Categories.isFavorite(items[3], favorites));
        verify(!Categories.isFavorite(items[0], "org.demo.Player.desktop"));
        compare(Categories.effectiveCategory("Favorites", visible), "Favorites");
        compare(payloads(Categories.filterApps(items, "Favorites", visible, favorites, "")), ["org.demo.Player.desktop"]);
        compare(payloads(Categories.filterApps(items, "Utility", visible, favorites, "  ")), ["org.demo.Player", "org.demo.Player.desktop"]);
        compare(payloads(Categories.filterApps(items, "AudioVideo", visible, favorites, "")), ["org.demo.Player"]);
        compare(payloads(Categories.filterApps(items, "Favorites", visible, favorites, "  misc  ")), payloads(items));
        compare(payloads(Categories.filterApps(items, "All", visible, favorites, "")), payloads(items));

        visible = Categories.visibleCategories(items, favorites, [], ["Utility"]);
        compare(Categories.effectiveCategory("Utility", visible), "All");
        compare(payloads(Categories.filterApps(items, "Utility", visible, favorites, "")), payloads(items));
        favorites = ["org.demo.misc", "widget-only"];
        visible = Categories.visibleCategories(items, favorites, [], []);
        compare(Categories.effectiveCategory("Favorites", visible), "All");
        compare(payloads(Categories.filterApps(items, "Favorites", visible, favorites, "")), payloads(items));
        compare(Categories.effectiveCategory("unknown", visible), "All");
    }
}
