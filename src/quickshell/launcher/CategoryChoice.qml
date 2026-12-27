pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Controls.Basic

AbstractButton {
    id: button
    required property var bar
    required property string symbol
    property string trailing: ""
    property bool highlighted: false
    property color baseColor: bar.backgroundColor

    height: bar.height
    horizontalPadding: 10
    focusPolicy: Qt.NoFocus
    hoverEnabled: true
    Accessible.checkable: true
    background: Rectangle {
        radius: button.bar.radius
        color: button.checked ? button.bar.accentColor : button.hovered || button.highlighted
            ? Qt.alpha(button.bar.accentColor, 0.22) : button.baseColor
    }
    contentItem: Row {
        spacing: 6
        readonly property color ink: button.checked ? button.bar.accentTextColor : button.bar.textColor
        Text {
            id: glyph
            text: button.symbol
            font.family: button.bar.iconFont
            font.pixelSize: 16
            color: parent.ink
            anchors.verticalCenter: parent.verticalCenter
        }
        Text {
            width: Math.max(0, parent.width - glyph.width - parent.spacing - (suffix.visible ? suffix.width + parent.spacing : 0))
            text: button.text
            textFormat: Text.PlainText
            font.family: button.bar.fontFamily
            font.pixelSize: button.bar.fontSize
            color: parent.ink
            elide: Text.ElideRight
            anchors.verticalCenter: parent.verticalCenter
        }
        Text {
            id: suffix
            visible: text !== ""
            text: button.trailing
            font.family: button.bar.iconFont
            font.pixelSize: 14
            color: parent.ink
            anchors.verticalCenter: parent.verticalCenter
        }
    }
}
