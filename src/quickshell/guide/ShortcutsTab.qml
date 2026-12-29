import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Io
import "../"
import "../reusables"
import "../reusables/guide"
import "ShortcutList.js" as ShortcutList

GuideTab {
    id: shortcutsTabRoot

    property var binds: []
    property string query: ""
    readonly property bool supported: Compositor.name === "hyprland"
    readonly property var groups: ShortcutList.build(binds, query)

    function s(val) {
        return rootObj.s(val);
    }

    // Reload on every visit so config edits show up.
    onVisibleChanged: if (visible && supported) bindsProcess.running = true
    Component.onCompleted: if (visible && supported) bindsProcess.running = true

    Process {
        id: bindsProcess
        command: ["hyprctl", "binds", "-j"]
        stdout: StdioCollector {
            onStreamFinished: shortcutsTabRoot.binds = ShortcutList.parse(this.text)
        }
    }

    GuideScrollView {
        rootObj: shortcutsTabRoot.rootObj

        Input {
            Layout.fillWidth: true
            visible: shortcutsTabRoot.supported
            leadingIcon: "󰍉"
            placeholderText: I18n.t("guide.shortcuts.search", "Search shortcuts")
            onTextEdited: function (newText) { shortcutsTabRoot.query = newText; }
            onCleared: shortcutsTabRoot.query = ""
        }

        Text {
            Layout.fillWidth: true
            visible: shortcutsTabRoot.groups.length === 0
            horizontalAlignment: Text.AlignHCenter
            wrapMode: Text.Wrap
            color: ThemeBackend.subtext0
            font.family: ThemeBackend.fontFamily
            font.pixelSize: shortcutsTabRoot.s(13)
            text: shortcutsTabRoot.supported
                ? I18n.t("guide.shortcuts.empty", "No shortcuts found")
                : I18n.t("guide.shortcuts.unsupported", "The shortcut list is only available on Hyprland")
        }

        Repeater {
            model: shortcutsTabRoot.groups

            ColumnLayout {
                id: group
                required property var modelData
                Layout.fillWidth: true
                spacing: shortcutsTabRoot.s(6)

                Text {
                    Layout.topMargin: shortcutsTabRoot.s(8)
                    text: group.modelData.name
                    color: ThemeBackend.blue
                    font.family: ThemeBackend.fontFamily
                    font.pixelSize: shortcutsTabRoot.s(13)
                    font.bold: true
                }

                Repeater {
                    model: group.modelData.items

                    RowLayout {
                        id: row
                        required property var modelData
                        Layout.fillWidth: true
                        spacing: shortcutsTabRoot.s(6)

                        Text {
                            Layout.fillWidth: true
                            text: row.modelData.title || I18n.t("guide.shortcuts.undescribed", "No description")
                            opacity: row.modelData.title ? 1.0 : 0.6
                            elide: Text.ElideRight
                            color: ThemeBackend.text
                            font.family: ThemeBackend.fontFamily
                            font.pixelSize: shortcutsTabRoot.s(13)
                        }

                        Repeater {
                            model: row.modelData.keys

                            Rectangle {
                                id: keyCap
                                required property string modelData
                                implicitWidth: keyLabel.implicitWidth + shortcutsTabRoot.s(14)
                                implicitHeight: keyLabel.implicitHeight + shortcutsTabRoot.s(6)
                                radius: shortcutsTabRoot.s(6)
                                color: ThemeBackend.surface0

                                Text {
                                    id: keyLabel
                                    anchors.centerIn: parent
                                    text: keyCap.modelData
                                    color: ThemeBackend.text
                                    font.family: ThemeBackend.fontFamily
                                    font.pixelSize: shortcutsTabRoot.s(11)
                                }
                            }
                        }
                    }
                }
            }
        }
    }
}
