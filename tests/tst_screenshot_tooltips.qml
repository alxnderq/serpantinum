import QtQuick
import QtTest
import "../src/quickshell/reusables/buttons" as Buttons

Item {
    id: testViewport
    width: 360
    height: 240

    QtObject {
        id: testTheme
        property color base: "#1e1e2e"
        property color text: "#cdd6f4"
        property color surface0: "#313244"
        property string fontFamily: "sans-serif"
        property int borderRadius: 8
    }

    MouseArea {
        id: canvas
        anchors.fill: parent
        property int clicks: 0
        onClicked: clicks++
    }

    Item {
        id: clippedRow
        x: 140
        y: 140
        width: 40
        height: 32
        clip: true

        MouseArea {
            id: action
            anchors.fill: parent
            hoverEnabled: true

            Buttons.ActionToolTip {
                id: tip
                target: action
                viewport: testViewport
                theme: testTheme
                hovered: action.containsMouse
                pressed: action.pressed
                text: "Copy to clipboard"
                shortcutText: "Ctrl+C"
            }
        }
    }

    TestCase {
        name: "ScreenshotActionToolTip"
        when: windowShown

        function init() {
            tip.available = true;
            clippedRow.x = 140;
            clippedRow.y = 140;
            tip.text = "Copy to clipboard";
            tip.shortcutText = "Ctrl+C";
            mouseMove(canvas, 340, 220);
            compare(tip.visible, false);
        }

        function test_delay_and_leave() {
            verify(tip.delay > 0 && tip.delay <= 600);
            mouseMove(action, 10, 10);
            compare(tip.visible, false);
            tryCompare(tip, "visible", true);
            mouseMove(canvas, 340, 220);
            compare(tip.visible, false);
        }

        function test_cancel_pending_and_hide_during_capture() {
            mouseMove(action, 10, 10);
            compare(tip.visible, false);
            tip.available = false;
            wait(tip.delay + 30);
            compare(tip.visible, false);
            tip.available = true;
            tryCompare(tip, "visible", true);
            tip.available = false;
            compare(tip.visible, false);
        }

        function test_press_and_click_through() {
            mouseMove(action, 10, 10);
            tryCompare(tip, "visible", true);
            mousePress(action, 10, 10);
            compare(tip.visible, false);
            mouseRelease(action, 10, 10);
            tryCompare(tip, "visible", true);

            const overTip = tip.mapToItem(canvas, 4, 4);
            const previousClicks = canvas.clicks;
            mouseClick(canvas, overTip.x, overTip.y);
            compare(canvas.clicks, previousClicks + 1);
            mouseMove(canvas, overTip.x, overTip.y);
            compare(tip.visible, false);
        }

        function test_theme_shortcut_and_edge_placement() {
            clippedRow.x = 0;
            clippedRow.y = 0;
            mouseMove(action, 10, 10);
            tryCompare(tip, "visible", true);
            const position = tip.mapToItem(canvas, 0, 0);
            verify(position.x >= 0);
            verify(position.y >= clippedRow.height);
            compare(tip.item.color, testTheme.base);
            compare(tip.item.radius, testTheme.borderRadius);

            const withShortcut = tip.width;
            tip.shortcutText = "";
            tryVerify(() => tip.width < withShortcut);
            const withoutShortcut = tip.width;
            tip.text = "Restore";
            tryVerify(() => tip.width < withoutShortcut);
            compare(tip.visible, true);
        }

        function test_follows_moving_ancestor() {
            mouseMove(action, 10, 10);
            tryCompare(tip, "visible", true);
            const start = Qt.point(tip.x, tip.y);
            clippedRow.x += 6;
            clippedRow.y += 4;
            compare(tip.x, start.x + 6);
            compare(tip.y, start.y + 4);
        }
    }
}
