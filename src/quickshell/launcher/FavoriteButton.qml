import QtQuick
import QtQuick.Controls.Basic

AbstractButton {
    id: root

    required property bool favorited
    required property string actionText
    required property string iconFont
    required property int glyphSize
    required property color iconColor

    padding: 0
    focusPolicy: Qt.NoFocus
    hoverEnabled: true
    Accessible.name: actionText
    ToolTip.text: actionText
    ToolTip.visible: hovered
    ToolTip.delay: 500

    background: Rectangle {
        radius: width / 2
        color: Qt.alpha(root.iconColor, root.down ? 0.24 : (root.hovered ? 0.12 : 0))
    }
    contentItem: Text {
        text: root.favorited ? "󰓎" : "󰓏"
        color: root.iconColor
        font.family: root.iconFont
        font.pixelSize: Math.max(1, Math.min(root.width, root.glyphSize))
        horizontalAlignment: Text.AlignHCenter
        verticalAlignment: Text.AlignVCenter
    }
}
