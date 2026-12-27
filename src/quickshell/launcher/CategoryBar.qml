pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Controls.Basic

ListView {
    id: root

    required property string accessibleName
    required property var labelFor
    required property string fontFamily
    required property int fontSize
    required property real radius
    required property color textColor
    required property color backgroundColor
    required property color accentColor
    required property color accentTextColor
    signal selected(string categoryId)

    Accessible.role: Accessible.ToolBar
    Accessible.name: accessibleName
    orientation: ListView.Horizontal
    boundsBehavior: Flickable.StopAtBounds
    keyNavigationEnabled: false
    clip: true

    function revealSelection() {
        if (currentIndex >= 0 && currentIndex < count) positionViewAtIndex(currentIndex, ListView.Contain);
    }
    onCurrentIndexChanged: Qt.callLater(revealSelection)
    onCountChanged: Qt.callLater(revealSelection)
    onWidthChanged: Qt.callLater(revealSelection)

    delegate: AbstractButton {
        id: chip
        required property int index
        required property var modelData
        width: Math.min(root.width, implicitWidth)
        height: root.height
        horizontalPadding: root.height / 3
        focusPolicy: Qt.NoFocus
        hoverEnabled: true
        checked: index === root.currentIndex
        Accessible.checkable: true
        text: root.labelFor(modelData.id)
        onClicked: root.selected(modelData.id)

        background: Rectangle {
            radius: root.radius
            color: chip.checked ? root.accentColor : (chip.hovered ? Qt.alpha(root.accentColor, 0.2) : root.backgroundColor)
        }
        contentItem: Text {
            text: chip.text
            textFormat: Text.PlainText
            color: chip.checked ? root.accentTextColor : root.textColor
            font.family: root.fontFamily
            font.pixelSize: root.fontSize
            horizontalAlignment: Text.AlignHCenter
            verticalAlignment: Text.AlignVCenter
            elide: Text.ElideRight
        }
    }
}
