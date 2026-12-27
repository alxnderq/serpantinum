pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Controls.Basic

Item {
    id: root
    required property string accessibleName
    required property var labelFor
    required property var iconFor
    required property string iconFont
    required property string allText
    required property string categoryText
    required property string fontFamily
    required property int fontSize
    required property real radius
    required property color textColor
    required property color backgroundColor
    required property color accentColor
    required property color accentTextColor
    required property color menuColor
    required property bool openUpward
    required property var model
    required property int currentIndex
    required property int layoutDirection
    required property real spacing
    readonly property string currentId: model[currentIndex]?.id ?? "All"
    readonly property var types: model.map(c => c.id).filter(id => id !== "All" && id !== "Favorites")
    readonly property bool menuOpen: menu.visible
    signal selected(string categoryId)
    signal menuClosed()

    Accessible.role: Accessible.ToolBar
    Accessible.name: accessibleName
    LayoutMirroring.enabled: layoutDirection === Qt.RightToLeft
    LayoutMirroring.childrenInherit: true
    onVisibleChanged: if (!visible) dismiss()
    function dismiss() {
        if (menu.visible) menu.close();
    }

    Row {
        id: quick
        anchors.left: parent.left
        spacing: root.spacing * 2
        Repeater {
            model: root.model.filter(c => c.id === "All" || c.id === "Favorites")
            delegate: CategoryChoice {
                required property var modelData
                objectName: "quick:" + modelData.id
                bar: root
                width: Math.min(root.width * 0.28, modelData.id === "All" ? 92 : 122)
                symbol: root.iconFor(modelData.id)
                text: modelData.id === "All" ? root.allText : root.labelFor(modelData.id)
                checked: root.currentId === modelData.id
                onClicked: root.selected(modelData.id)
            }
        }
    }
    Text {
        anchors.right: picker.left
        anchors.rightMargin: 12
        anchors.verticalCenter: parent.verticalCenter
        text: root.categoryText
        font.family: root.fontFamily
        font.pixelSize: root.fontSize
        color: root.textColor
        visible: picker.visible && picker.hasType && root.width - picker.width - quick.width > implicitWidth + 20
    }
    CategoryChoice {
        id: picker
        objectName: "categoryPicker"
        bar: root
        anchors.right: parent.right
        width: Math.min(224, Math.max(0, root.width - quick.width - 8))
        visible: root.types.length > 0
        readonly property bool hasType: root.types.includes(root.currentId)
        symbol: hasType ? root.iconFor(root.currentId) : "󰈲"
        text: hasType ? root.labelFor(root.currentId) : root.categoryText
        trailing: menu.visible ? "󰅃" : "󰅀"
        highlighted: menu.visible
        Accessible.role: Accessible.ComboBox
        Accessible.name: root.categoryText + ": " + text
        onClicked: menu.visible ? menu.close() : menu.open()
    }
    Popup {
        id: menu
        objectName: "categoryMenu"
        parent: picker
        width: picker.width
        padding: 5
        y: root.openUpward ? -height - 4 : picker.height + 4
        height: Math.min(250, root.types.length * root.height + 2 * padding)
        margins: 4
        focus: true
        closePolicy: Popup.CloseOnEscape | Popup.CloseOnPressOutsideParent
        onOpened: {
            options.currentIndex = Math.max(0, root.types.indexOf(root.currentId));
            options.forceActiveFocus();
        }
        onClosed: root.menuClosed()
        background: Rectangle {
            color: root.menuColor
            radius: root.radius
            border.color: Qt.alpha(root.textColor, 0.25)
        }
        contentItem: ListView {
            id: options
            clip: true
            model: root.types
            boundsBehavior: Flickable.StopAtBounds
            ScrollIndicator.vertical: ScrollIndicator {}
            function choose(id) {
                if (!id) return;
                menu.close();
                root.selected(id);
            }
            Keys.onReturnPressed: choose(model[currentIndex])
            Keys.onEnterPressed: choose(model[currentIndex])
            delegate: CategoryChoice {
                required property string modelData
                objectName: "category:" + modelData
                bar: root
                width: options.width
                baseColor: "transparent"
                text: root.labelFor(modelData)
                symbol: root.iconFor(modelData)
                checked: root.currentId === modelData
                trailing: checked ? "󰄬" : ""
                highlighted: ListView.isCurrentItem && options.activeFocus
                onClicked: options.choose(modelData)
            }
        }
    }
}
