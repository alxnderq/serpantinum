import QtQuick
import QtQuick.Controls.Basic
import "./Categories.js" as Categories

AbstractButton {
    id: root

    required property var launcher
    required property var row
    required property bool rtl
    readonly property bool favorited: row.kind === "file" ? launcher.fileFavorites.includes(row.payload) : Categories.isFavorite(row, launcher.favoriteIds)
    required property string actionText
    required property string iconFont
    readonly property int glyphSize: launcher.s(16)
    required property color iconColor

    visible: launcher.canFavoriteFile(row) || (launcher.categoriesActive && row.kind === "app" && row.payload !== "")
    width: Math.min(parent.width, launcher.s(24))
    height: width
    anchors.left: rtl ? parent.left : undefined
    anchors.right: rtl ? undefined : parent.right
    onClicked: launcher.toggleFavorite(row)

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
