import QtQuick
import Qt.labs.folderlistmodel

FolderListModel {
    required property var config
    readonly property bool daily: config.getSetting("wallpaperCarousel.enabled", false)
                                  && config.getSetting("wallpaperCarousel.source", "local") === "bing"

    nameFilters: ["bing-*.jpg"]
    showDirs: false

    function setDaily(enabled) {
        if (enabled === daily) return;
        if (enabled) config.setSetting("wallpaperCarousel.source", "bing");
        if (config.getSetting("wallpaperCarousel.enabled", false) !== enabled)
            config.setSetting("wallpaperCarousel.enabled", enabled);
    }

    function items() {
        const rows = [];
        for (let i = 0; i < count; ++i) {
            rows.push({fileName: get(i, "fileName"), filePath: get(i, "filePath"),
                       fileUrl: String(get(i, "fileUrl"))});
        }
        // The date follows the market, so alphabetical order alone groups by region.
        const date = row => row.fileName.split("-").slice(-2)[0];
        return rows.sort((a, b) => date(b).localeCompare(date(a)));
    }

    function pathFor(name) {
        for (let i = 0; i < count; ++i) {
            if (get(i, "fileName") === name) return get(i, "filePath");
        }
        return "";
    }
}
