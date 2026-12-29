.pragma library

// Turns `hyprctl binds -j` output into groups. Descriptions follow "Group: Title".
var MODIFIERS = [[64, "Super"], [4, "Ctrl"], [1, "Shift"], [8, "Alt"]];

var KEY_NAMES = {
    "mouse:272": "Left click",
    "mouse:273": "Right click",
    "SPACE": "Space",
    "RETURN": "Enter",
    "XF86AudioPlay": "Play",
    "XF86AudioPause": "Pause",
    "XF86AudioPrev": "Previous track",
    "XF86AudioNext": "Next track",
    "XF86AudioMute": "Mute",
    "XF86AudioMicMute": "Mic mute",
    "XF86AudioLowerVolume": "Volume down",
    "XF86AudioRaiseVolume": "Volume up",
    "XF86MonBrightnessDown": "Brightness down",
    "XF86MonBrightnessUp": "Brightness up",
    "XF86PowerOff": "Power button"
};

function parse(text) {
    try {
        var data = JSON.parse(text);
        return Array.isArray(data) ? data : [];
    } catch (e) {
        return [];
    }
}

function keysFor(bind) {
    var keys = MODIFIERS.filter(function (m) { return bind.modmask & m[0]; })
                        .map(function (m) { return m[1]; });
    var key = bind.key || (bind.keycode ? "Code " + bind.keycode : "");
    if (key) keys.push(KEY_NAMES[key] || key);
    return keys;
}

function build(binds, query) {
    var words = (query || "").toLowerCase().split(/\s+/).filter(Boolean);
    var groups = [];
    var byName = {};
    (binds || []).forEach(function (bind) {
        var description = bind.description || "";
        var split = description.indexOf(": ");
        var name = split > 0 ? description.slice(0, split) : "Other";
        var item = { title: split > 0 ? description.slice(split + 2) : description, keys: keysFor(bind) };
        var haystack = (name + " " + item.title + " " + item.keys.join(" ")).toLowerCase();
        if (!words.every(function (w) { return haystack.indexOf(w) !== -1; })) return;
        if (!byName[name]) {
            byName[name] = { name: name, items: [] };
            groups.push(byName[name]);
        }
        byName[name].items.push(item);
    });
    // Undescribed shortcuts go last. Not sorted: Qt's sort does not keep the order.
    var other = byName["Other"];
    return other ? groups.filter(function (g) { return g !== other; }).concat([other]) : groups;
}
