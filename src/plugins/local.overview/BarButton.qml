import QtQuick
import qs.sdk

BarFace {
    id: button
    tooltip: plugin?.setting("tooltip") ? "Workspace Overview" : ""
    onClicked: toggleWindow("overview")
    PluginIcon {
        text: button.plugin?.setting("icon") || "󰕰"
        font.pixelSize: button.s(16)
    }
}
