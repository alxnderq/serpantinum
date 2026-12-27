import QtQuick
import QtTest
import "../src/quickshell/launcher/FileCategories.js" as FileCategories

TestCase {
    name: "FileCategories"
    readonly property var defaultIds: ["All", "Favorites", "Folders", "Documents", "Images",
                                       "Videos", "Audio", "Code", "Archives", "Other"]

    function test_definitionsAndLabels() {
        compare(FileCategories.defaultOrder(), defaultIds);
        const i18n = { t: (key, fallback) => key + ":" + fallback };
        const english = ["All files", "Favorites", "Folders", "Documents", "Images",
                         "Videos", "Audio", "Code", "Archives", "Other"];
        for (let i = 0; i < defaultIds.length; i++) {
            const id = defaultIds[i];
            compare(FileCategories.get(id).id, id);
            verify(FileCategories.get(id).icon.length > 0);
            compare(FileCategories.label(id, i18n), "applauncher.file_category." + id.toLowerCase() + ":" + english[i]);
        }
        compare(FileCategories.get("images"), null);
        compare(FileCategories.label("images", i18n), "");
    }

    function test_normalization() {
        const order = ["Images", "images", "Images", "Utility", "All"];
        const hidden = ["All", "Folders", "Folders", "Utility", false];
        compare(FileCategories.normalizeOrder(order), ["Images"].concat(defaultIds.filter(id => id !== "Images")));
        compare(FileCategories.normalizeHidden(hidden), ["Folders"]);
        compare(order, ["Images", "images", "Images", "Utility", "All"]);
        compare(hidden, ["All", "Folders", "Folders", "Utility", false]);
        compare(FileCategories.normalizeOrder("Audio"), defaultIds);
        compare(FileCategories.normalizeHidden("Audio"), []);
    }

    function test_visibilityAndFallback() {
        const typesWithoutFavorites = defaultIds.filter(id => id !== "Favorites");
        compare(FileCategories.visible([], ["All"], []), typesWithoutFavorites.map(id => ({ id: id })));
        compare(FileCategories.visible([], [], ["org.demo.App", "relative.pdf", false]), typesWithoutFavorites.map(id => ({ id: id })));
        compare(FileCategories.visible([], [], "/tmp/sample.pdf"), typesWithoutFavorites.map(id => ({ id: id })));
        const shown = FileCategories.visible(["Favorites", "Images"], ["Folders"], ["/tmp/Sample.pdf"]);
        compare(shown.map(category => category.id), ["Favorites", "Images", "All", "Documents", "Videos",
                                                     "Audio", "Code", "Archives", "Other"]);
        compare(FileCategories.effective("Favorites", shown), "Favorites");
        compare(FileCategories.effective("Images", shown), "Images");
        compare(FileCategories.effective("Folders", shown), "All");
        compare(FileCategories.effective("Unknown", shown), "All");
        const hidden = FileCategories.visible([], ["Favorites"], ["/tmp/Sample.pdf"]);
        compare(hidden.map(category => category.id), typesWithoutFavorites);
        compare(FileCategories.effective("Favorites", hidden), "All");
    }
}
