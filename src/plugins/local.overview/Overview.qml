import QtQuick
import Quickshell
import Quickshell.Hyprland
import Quickshell.Wayland
import qs.sdk

PluginWindow {
    id: panel
    layer: "overlay"
    exclusiveZone: -1
    anchors { top: true; bottom: true; left: true; right: true }
    WlrLayershell.keyboardFocus: WlrKeyboardFocus.Exclusive
    WlrLayershell.namespace: plugin?.setting("blur") ? "serpantinum-overview-blur" : "serpantinum-overview"
    readonly property bool allowed: !!plugin?.permissions.has("compositor") && plugin.compositor?.name === "hyprland"
    visible: allowed
    property int current: 1

    Component.onCompleted: {
        if (!allowed) {
            // The host is still evaluating its open state while creating this window.
            Qt.callLater(panel.close)
            return
        }
        // Capture the target once: focusing another workspace must not move the panel.
        const monitor = Hyprland.focusedMonitor
        screen = Quickshell.screens.find(s => s.name === monitor?.name) ?? Quickshell.screens[0]
        current = Math.max(1, monitor?.activeWorkspace?.id ?? 1)
        Hyprland.refreshToplevels()
    }
    onAllowedChanged: if (!allowed && plugin) close()

    Rectangle {
        anchors.fill: parent
        color: Qt.rgba(0, 0, 0, panel.plugin.setting("dim") / 100)
        MouseArea { anchors.fill: parent; onClicked: panel.close() }
    }

    Loader {
        active: panel.allowed
        anchors.centerIn: parent
        focus: true
        sourceComponent: Rectangle {
            id: card
            readonly property var theme: panel.plugin.theme
            readonly property int heading: panel.plugin.setting("header") ? 34 : 0
            width: grid.implicitWidth + 32
            height: grid.implicitHeight + heading + 32
            radius: grid.rounding + 6
            color: theme.mantle
            border.color: theme.surface1
            Text {
                x: 16; y: 14
                visible: card.heading > 0
                text: "Workspaces"
                color: card.theme.text
                font { pixelSize: 15; bold: true }
            }
            Text {
                anchors.right: parent.right
                anchors.rightMargin: 16
                y: 15
                visible: card.heading > 0 && grid.showCounts
                text: grid.total + (grid.total === 1 ? " window open" : " windows open")
                color: card.theme.subtext0
                font.pixelSize: 13
            }
            WorkspaceGrid {
                id: grid
                x: 16; y: 16 + card.heading
                current: panel.current
                columns: Math.max(1, Math.round(panel.plugin.setting("columns")))
                rows: Math.max(1, Math.round(panel.plugin.setting("rows")))
                gap: panel.plugin.setting("spacing")
                rounding: panel.plugin.setting("rounding")
                tileWidth: Math.floor(Math.min(panel.width * panel.plugin.setting("scale") / 100,
                    (panel.width - 48 - gap * (columns - 1)) / columns,
                    (panel.height - 48 - card.heading - gap * (rows - 1)) / rows * 16 / 9))
                surface: card.theme.base
                foreground: card.theme.text
                accent: card.theme.mauve
                showCounts: panel.plugin.setting("counts")
                showNumbers: panel.plugin.setting("numbers")
                windows: panel.allowed ? Hyprland.toplevels.values.filter(t => t?.workspace?.id > 0 && t.monitor && !t.lastIpcObject?.hidden)
                    .map(t => ({ workspace: t.workspace.id, client: t })) : []
                preview: Component {
                    WindowPreview {
                        live: panel.plugin.setting("live")
                        icons: panel.plugin.setting("icons")
                    }
                }
                onCancelled: panel.close()
                onSelected: workspace => {
                    if (panel.allowed) panel.plugin.compositor.focusWorkspace(workspace - 1)
                    panel.close()
                }
            }
        }
    }
}
