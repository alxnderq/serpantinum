import QtQuick
import Quickshell
import Quickshell.Wayland

Item {
    id: preview
    required property var modelData
    required property bool live
    required property bool icons
    readonly property var client: modelData.client
    readonly property var monitor: client?.monitor
    readonly property var info: client?.lastIpcObject
    readonly property var source: client?.wayland
    readonly property var desktop: DesktopEntries.heuristicLookup(source?.appId || info?.class || "")
    readonly property real sx: parent.width * (monitor?.scale || 1) / Math.max(1, monitor?.width ?? 1)
    readonly property real sy: parent.height * (monitor?.scale || 1) / Math.max(1, monitor?.height ?? 1)
    x: ((info?.at?.[0] ?? 0) - (monitor?.x ?? 0)) * sx
    y: ((info?.at?.[1] ?? 0) - (monitor?.y ?? 0)) * sy
    width: (info?.size?.[0] ?? 0) * sx
    height: (info?.size?.[1] ?? 0) * sy
    z: info?.floating ? 1 : 0
    ScreencopyView {
        id: frame
        anchors.fill: parent
        captureSource: preview.source ?? null
        live: preview.live
    }
    Image {
        anchors.centerIn: parent
        visible: preview.icons || !frame.hasContent
        width: Math.min(28, parent.width, parent.height)
        height: width
        sourceSize: Qt.size(32, 32)
        source: Quickshell.iconPath(preview.desktop?.icon || "application-x-executable")
    }
}
