import QtQuick

Loader {
    id: tip

    required property Item target
    required property Item viewport
    required property var theme
    property var scaleFunc: value => value
    property string text: ""
    property string shortcutText: ""
    property bool hovered: false
    property bool pressed: false
    property bool available: true
    readonly property int delay: 350

    readonly property bool requested: available && hovered && !pressed && target && target.visible && target.enabled && text !== ""
    readonly property real gap: s(6)
    readonly property rect targetRect: {
        if (!active || !target) return Qt.rect(0, 0, 0, 0);
        // mapToItem does not track geometry changes in moving/clipped ancestors.
        for (let item = target; item && item !== viewport; item = item.parent) {
            void item.x;
            void item.y;
            void item.width;
            void item.height;
            void item.scale;
        }
        return target.mapToItem(viewport, 0, 0, target.width, target.height);
    }

    function s(value) {
        return scaleFunc(value);
    }

    // Keep the tip above clipped toolbars and popovers without adding an input surface.
    parent: viewport
    z: 120
    active: requested && hoverDelay.elapsed
    visible: active
    x: Math.round(Math.max(gap, Math.min(viewport.width - width - gap, targetRect.x + (targetRect.width - width) / 2)))
    y: {
        const above = targetRect.y - height - gap;
        const below = targetRect.y + targetRect.height + gap;
        return Math.round(above >= gap ? above : Math.max(gap, Math.min(below, viewport.height - height - gap)));
    }

    onRequestedChanged: {
        if (!requested) hoverDelay.elapsed = false;
    }

    Timer {
        id: hoverDelay
        property bool elapsed: false
        interval: tip.delay
        running: tip.requested && !elapsed
        onTriggered: elapsed = true
    }

    sourceComponent: Rectangle {
        radius: tip.theme.borderRadius
        color: tip.theme.base
        implicitWidth: content.implicitWidth + tip.s(20)
        implicitHeight: content.implicitHeight + tip.s(12)

        Row {
            id: content
            anchors.centerIn: parent
            spacing: tip.shortcutText === "" ? 0 : tip.s(8)

            Text {
                anchors.verticalCenter: parent.verticalCenter
                width: Math.min(implicitWidth, tip.s(320))
                wrapMode: Text.Wrap
                text: tip.text
                textFormat: Text.PlainText
                font.family: tip.theme.fontFamily
                font.pixelSize: tip.s(11)
                color: tip.theme.text
            }

            Rectangle {
                visible: tip.shortcutText !== ""
                anchors.verticalCenter: parent.verticalCenter
                width: shortcut.implicitWidth + tip.s(8)
                height: shortcut.implicitHeight + tip.s(4)
                radius: Math.min(tip.theme.borderRadius, tip.s(4))
                color: tip.theme.surface0

                Text {
                    id: shortcut
                    anchors.centerIn: parent
                    text: tip.shortcutText
                    textFormat: Text.PlainText
                    font.family: tip.theme.fontFamily
                    font.pixelSize: tip.s(10)
                    font.weight: Font.DemiBold
                    color: tip.theme.text
                }
            }
        }
    }
}
