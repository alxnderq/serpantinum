import QtQuick
import QtTest
import "../src/quickshell/guide/ShortcutList.js" as ShortcutList

TestCase {
    name: "ShortcutList"

    function bind(modmask, key, description) {
        return { modmask: modmask, key: key, keycode: 0, description: description || "" };
    }

    readonly property var binds: [
        bind(64, "mouse:272", "Windows: Drag window"),
        bind(65, "Left", "Windows: Shrink width"),
        bind(1, "Print", "Capture: Screenshot editor"),
        bind(0, "XF86AudioPlay", "Media: Play or pause"),
        bind(76, "T")
    ]

    function test_buildsReadableKeys() {
        let groups = ShortcutList.build(binds, "");
        compare(groups.map(g => g.name), ["Windows", "Capture", "Media", "Other"]);
        compare(groups[0].items[0], { title: "Drag window", keys: ["Super", "Left click"] });
        compare(groups[0].items[1].keys, ["Super", "Shift", "Left"]);
        compare(groups[2].items[0].keys, ["Play"]);
        compare(groups[3].items[0], { title: "", keys: ["Super", "Ctrl", "Alt", "T"] });
    }

    function test_filtersByTitleGroupOrKeys() {
        compare(ShortcutList.build(binds, "drag").length, 1);
        compare(ShortcutList.build(binds, "CAPTURE")[0].items.length, 1);
        compare(ShortcutList.build(binds, "super shift")[0].items[0].title, "Shrink width");
        compare(ShortcutList.build(binds, "nothing here"), []);
    }

    function test_toleratesBadInput() {
        compare(ShortcutList.build(null, ""), []);
        compare(ShortcutList.parse("not json"), []);
    }
}
