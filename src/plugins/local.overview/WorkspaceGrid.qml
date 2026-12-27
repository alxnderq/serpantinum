import QtQuick

Grid {
    id: grid
    required property int tileWidth
    required property int gap
    required property int current
    required property var windows
    required property Component preview
    property color surface: "#252630"
    property color foreground: "#ececf6"
    property color accent: "#b9bcff"
    property int rounding: 12
    property bool showCounts: true
    property bool showNumbers: true
    readonly property int capacity: columns * rows
    readonly property int first: Math.floor((Math.max(1, current) - 1) / capacity) * capacity + 1
    readonly property var groups: {
        const result = Array.from({length: capacity}, () => [])
        for (const win of windows) {
            const slot = win.workspace - first
            if (slot >= 0 && slot < capacity) result[slot].push(win)
        }
        return result
    }
    readonly property int total: groups.reduce((sum, group) => sum + group.length, 0)
    property int cursor: current
    signal selected(int workspace)
    signal cancelled()
    spacing: gap
    focus: true
    Keys.onPressed: event => {
        if (event.key < Qt.Key_0 || event.key > Qt.Key_9) return
        const slot = event.key === Qt.Key_0 ? 10 : event.key - Qt.Key_0
        if (slot > capacity) return
        event.accepted = true
        selected(first + slot - 1)
    }
    Keys.onEscapePressed: cancelled()
    Keys.onReturnPressed: selected(cursor)
    Keys.onEnterPressed: selected(cursor)
    Keys.onLeftPressed: cursor = Math.max(first, cursor - 1)
    Keys.onRightPressed: cursor = Math.min(first + capacity - 1, cursor + 1)
    Keys.onUpPressed: if (cursor - columns >= first) cursor -= columns
    Keys.onDownPressed: if (cursor + columns < first + capacity) cursor += columns

    component Badge: Text {
        color: "white"
        font.pixelSize: 13
        font.bold: true
        horizontalAlignment: Text.AlignHCenter
        verticalAlignment: Text.AlignVCenter
        width: Math.max(24, implicitWidth + 10)
        height: 22
        Rectangle { anchors.fill: parent; z: -1; radius: 7; color: "#e6101119" }
    }

    Repeater {
        model: grid.capacity
        Rectangle {
            id: tile
            required property int index
            readonly property int number: grid.first + index
            readonly property var clients: grid.groups[index] ?? []
            objectName: "tile" + number
            width: grid.tileWidth
            height: Math.round(width * 9 / 16)
            radius: grid.rounding
            color: grid.surface
            Text {
                anchors.centerIn: parent
                visible: !tile.clients.length && grid.showNumbers
                text: tile.number
                color: grid.foreground
                opacity: 0.35
                font.pixelSize: Math.round(tile.height * 0.24)
                font.bold: true
            }
            Item {
                anchors.fill: parent
                anchors.margins: 4
                clip: true
                Repeater { model: tile.clients; delegate: grid.preview }
            }
            Rectangle {
                anchors.fill: parent
                radius: tile.radius
                color: "transparent"
                border.width: grid.cursor === tile.number ? 3 : 1
                border.color: grid.cursor === tile.number || mouse.containsMouse ? grid.accent : "#24ffffff"
            }
            Badge {
                x: 8; y: 8
                visible: tile.clients.length > 0 && grid.showNumbers
                text: tile.number
            }
            Badge {
                objectName: "count" + tile.number
                x: parent.width - width - 8; y: 8
                visible: tile.clients.length > 0 && grid.showCounts
                text: tile.clients.length
            }
            MouseArea {
                id: mouse
                anchors.fill: parent
                hoverEnabled: true
                cursorShape: Qt.PointingHandCursor
                onClicked: grid.selected(tile.number)
            }
        }
    }
}
