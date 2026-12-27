import QtQuick
import Quickshell
import Quickshell.Io
import "../"
import "BingDaily.js" as BingDaily

Item {
    id: root
    visible: false

    readonly property bool ready: Config.dataReady && root.stateLoaded
    readonly property bool carouselEnabled: Config.getSetting("wallpaperCarousel.enabled", false) === true
    readonly property bool bingEnabled: Config.getSetting("wallpaperCarousel.source", "local") === "bing"
    readonly property string market: BingDaily.market(Config.getSetting("wallpaperCarousel.bingRegion", "auto"), Qt.locale().name)
    readonly property string resolution: root.bingEnabled ? BingDaily.resolution(Quickshell.screens) : ""
    readonly property string mode: !root.carouselEnabled ? "" : !root.bingEnabled ? "local" :
        root.resolution ? root.market + "/" + root.resolution : ""
    readonly property int interval: Wallpaper.clampCarouselInterval(Config.getSetting("wallpaperCarousel.interval", Wallpaper.carouselDefaultInterval))

    property bool stateLoaded: false
    property bool active: false
    property real lastChange: 0
    property var shown: []
    property string bingPath: ""
    property real nextBingCheck: 0
    property int generation: 0

    onReadyChanged: root.sync()
    onCarouselEnabledChanged: root.sync()
    onIntervalChanged: { if (root.mode === "local") root.schedule(); }
    onModeChanged: {
        // Reject pending results even if the user switches away and back before they finish.
        root.generation++;
        root.nextBingCheck = 0;
        root.schedule();
    }

    function save() {
        let data = { "active": root.active, "lastChange": root.lastChange, "shown": root.shown };
        if (root.bingPath) data.bingPath = root.bingPath;
        stateFile.save(data);
    }

    function sync() {
        if (!root.ready) return;
        if (root.carouselEnabled && !root.active) {
            let current = Wallpaper.getWallpaperPath("");
            root.active = true;
            root.lastChange = Date.now();
            root.shown = current ? [current] : [];
            root.save();
        } else if (!root.carouselEnabled && root.active) {
            root.active = false;
            root.lastChange = 0;
            root.shown = [];
            root.bingPath = "";
            root.save();
        }
        root.schedule();
    }

    function schedule() {
        tick.stop();
        if (!root.ready || !root.mode || !root.active) return;
        let local = root.mode === "local";
        let remaining = (local ? root.lastChange + root.interval * 1000 : root.nextBingCheck) - Date.now();
        if (remaining <= 0) {
            if (local) {
                root.advance();
                return;
            }
            if (daily.running) return;
            root.fetchDaily();
            remaining = root.nextBingCheck - Date.now();
        }
        tick.interval = Math.max(250, Math.min(remaining, 60000));
        tick.start();
    }

    function advance() {
        if (lister.running) return;
        lister.requestGeneration = root.generation;
        lister.command = ["bash", "-c", Wallpaper.listScript, "carousel", Wallpaper.wallpaperDir];
        lister.running = true;
    }

    function fetchDaily() {
        // Poll the market's feed rather than assuming it changes at local midnight.
        root.nextBingCheck = Date.now() + 60 * 60 * 1000;
        daily.requestGeneration = root.generation;
        daily.command = ["python3", "-B", Caching.serpantinumDir + "/scripts/wallpaper/bing_daily.py",
            "--market", root.market, "--resolution", root.resolution,
            "--cache-dir", Caching.getCacheDir("wallpaper") + "/bing-daily"];
        daily.running = true;
    }

    function pick(files) {
        let pool = files.filter(f => root.shown.indexOf(f) === -1);
        let seen = root.shown;
        if (pool.length === 0) {
            let last = seen.length > 0 ? seen[seen.length - 1] : "";
            pool = files.length > 1 ? files.filter(f => f !== last) : files;
            seen = [];
        }
        root.lastChange = Date.now();
        if (pool.length > 0) {
            let picked = pool[Math.floor(Math.random() * pool.length)];
            root.shown = seen.concat([picked]);
            root.bingPath = "";
            Wallpaper.setWallpaper("all", picked, "");
        }
        root.save();
    }

    Timer {
        id: tick
        repeat: false
        onTriggered: root.schedule()
    }

    Process {
        id: lister
        property int requestGeneration: -1
        stdout: StdioCollector { id: listedFiles }
        onExited: {
            if (root.mode === "local" && lister.requestGeneration === root.generation) {
                root.pick(listedFiles.text.split("\n").map(s => s.trim()).filter(s => s.length > 0));
            }
            Qt.callLater(root.schedule);
        }
    }

    Process {
        id: daily
        property int requestGeneration: -1
        stdout: StdioCollector { id: dailyResult }
        onExited: function(exitCode, exitStatus) {
            if (exitCode === 0 && exitStatus === 0 && daily.requestGeneration === root.generation) {
                let path = dailyResult.text.trim();
                if (path && path !== root.bingPath) {
                    Wallpaper.setWallpaper("all", path, "");
                    root.bingPath = path;
                    root.save();
                }
            }
            Qt.callLater(root.schedule);
        }
    }

    JsonStateFile {
        id: stateFile
        path: Caching.getStateDir("wallpaper") + "/carousel.json"
        onLoaded: function(json) {
            let data = JSON.parse(json);
            if (!root.stateLoaded && data && typeof data === "object") {
                root.active = data.active === true;
                root.lastChange = Number(data.lastChange) || 0;
                root.shown = Array.isArray(data.shown) ? data.shown.filter(s => typeof s === "string") : [];
                root.bingPath = typeof data.bingPath === "string" ? data.bingPath : "";
            }
            root.stateLoaded = true;
        }
        onLoadFailed: root.stateLoaded = true
    }
}
