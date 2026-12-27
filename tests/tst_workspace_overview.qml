import QtQuick
import QtTest
import "../src/plugins/local.overview"

TestCase {
    name: "WorkspaceOverview"
    width: 900
    height: 500
    visible: true
    when: windowShown

    WorkspaceGrid {
        id: grid
        anchors.centerIn: parent
        columns: 5
        rows: 2
        tileWidth: 120
        gap: 12
        current: 6
        windows: [
            { workspace: 1 }, { workspace: 6 }, { workspace: 6 }, { workspace: -1 }
        ]
        preview: Component { Item { required property var modelData } }
    }
    SignalSpy { id: chosen; target: grid; signalName: "selected" }
    SignalSpy { id: cancelled; target: grid; signalName: "cancelled" }
    function init() {
        grid.forceActiveFocus()
        chosen.clear()
        cancelled.clear()
    }
    function test_globalTiles() {
        compare(grid.total, 3)
        compare(findChild(grid, "count6").text, "2")
        compare(findChild(grid, "count1").text, "1")
        verify(!findChild(grid, "count10").visible)
        compare(findChild(grid, "tile6").x, 0)
        verify(findChild(grid, "tile6").y > 0)
        mouseClick(findChild(grid, "tile10"))
        compare(chosen.count, 1)
        compare(chosen.signalArguments[0][0], 10)
    }
    function test_keyboard() {
        keyClick(Qt.Key_Right)
        keyClick(Qt.Key_Return)
        compare(chosen.count, 1)
        compare(chosen.signalArguments[0][0], 7)
    }
    function test_numericSelection() {
        keyClick(Qt.Key_1)
        keyClick(Qt.Key_0)
        compare(chosen.count, 2)
        compare(chosen.signalArguments[0][0], 1)
        compare(chosen.signalArguments[1][0], 10)
    }
    function test_escape() {
        keyClick(Qt.Key_Escape)
        compare(cancelled.count, 1)
        compare(chosen.count, 0)
    }
}
