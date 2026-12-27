pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import "../"
import "../reusables"
import "../launcher/Categories.js" as Categories
import "../launcher/FileCategories.js" as FileCategories

SettingsGroup {
    id: editor

    required property ConfigSection config

    property bool fileCategories: false

    readonly property var categoryModel: fileCategories ? FileCategories : Categories
    readonly property string showKey: fileCategories ? "showFileCategories" : "showCategories"
    readonly property string orderKey: fileCategories ? "fileCategoryOrder" : "categoryOrder"
    readonly property string hiddenKey: fileCategories ? "hiddenFileCategories" : "hiddenCategories"
    readonly property string controlPrefix: fileCategories ? "launcherFileCategory" : "launcherCategory"
    readonly property var categoryOrder: categoryModel.normalizeOrder(config.get(orderKey))
    readonly property var hiddenCategories: categoryModel.normalizeHidden(config.get(hiddenKey))

    settingId: fileCategories ? "launcher_show_file_categories" : "launcher_show_categories"
    searchKeywords: fileCategories ? "launcher files category categories filter visibility order" : "launcher apps category categories filter visibility order"
    icon: categoryModel.get(categoryModel.ALL_ID).icon
    title: fileCategories
        ? I18n.t("guide.launcher.file_categories.show_title", "Show file categories")
        : I18n.t("guide.launcher.categories.show_title", "Show categories")
    description: fileCategories
        ? I18n.t("guide.launcher.file_categories.show_desc", "Show the category bar when searching files. When disabled, file search works as usual.")
        : I18n.t("guide.launcher.categories.show_desc", "Show the category bar in the launcher. When disabled, the launcher shows all apps as usual.")
    expanded: config.get(showKey, false) === true

    function moveCategory(categoryId, step) {
        const order = categoryOrder.slice();
        const from = order.indexOf(categoryId);
        const to = from + step;
        if (from < 0 || to < 0 || to >= order.length) return;
        order.splice(from, 1);
        order.splice(to, 0, categoryId);
        config.set(orderKey, order);
    }

    function toggleCategory(categoryId) {
        if (categoryId === categoryModel.ALL_ID) return;
        const next = hiddenCategories.includes(categoryId)
            ? hiddenCategories.filter(id => id !== categoryId)
            : hiddenCategories.concat(categoryId);
        config.set(hiddenKey, next);
    }

    Toggle {
        objectName: editor.fileCategories ? "launcherShowFileCategories" : "launcherShowCategories"
        Layout.alignment: Qt.AlignRight | Qt.AlignVCenter
        Accessible.role: Accessible.CheckBox
        Accessible.name: editor.title
        Accessible.checked: checked
        checked: editor.expanded
        accentColor: ThemeBackend.mauve
        baseColor: ThemeBackend.surface1
        handleColor: ThemeBackend.crust
        handleOffColor: ThemeBackend.text
        onToggled: value => editor.config.set(editor.showKey, value)
    }

    component CategoryAction: IconButton {
        id: action
        size: editor.s(28)
        iconFontSize: editor.s(15)
        cornerRadius: ThemeBackend.borderRadius
        accentColor: ThemeBackend.surface1
        textColor: ThemeBackend.text
        action_highlight: activeFocus
        // Handle activation without synthesizing a QQuickMouseEvent.
        Keys.onSpacePressed: clicked()
        Keys.onReturnPressed: clicked()
        Keys.onEnterPressed: clicked()
        Accessible.role: Accessible.Button
        Accessible.onPressAction: {
            if (action.enabled) action.clicked();
        }
        ToolTip.text: Accessible.name
        ToolTip.delay: 500
        ToolTip.visible: isHoveredOrHighlighted
    }

    subSettings: [
        SettingsRow {
            rootObj: editor.rootObj
            searchable: false
            title: editor.fileCategories
                ? I18n.t("guide.launcher.file_categories.title", "File categories")
                : I18n.t("guide.launcher.categories.title", "Application categories")
            description: editor.fileCategories
                ? I18n.t("guide.launcher.file_categories.desc", "Reorder categories or change their visibility. The Favorites category is hidden when empty.")
                : I18n.t("guide.launcher.categories.desc", "Reorder categories or change their visibility. Empty categories are hidden automatically.")

            ClickButton {
                id: reset
                objectName: editor.controlPrefix + "Reset"
                buttonText: I18n.t("guide.launcher.categories.reset", "Reset order and visibility")
                buttonIcon: "󰜉"
                accentColor: ThemeBackend.surface1
                textColor: ThemeBackend.text
                cornerRadius: ThemeBackend.borderRadius
                action_highlight: activeFocus
                Keys.onSpacePressed: clicked()
                Keys.onReturnPressed: clicked()
                Keys.onEnterPressed: clicked()
                Accessible.role: Accessible.Button
                Accessible.name: buttonText
                Accessible.onPressAction: {
                    if (reset.enabled) reset.clicked();
                }
                onClicked: editor.config.setMany({ [editor.orderKey]: editor.categoryModel.defaultOrder(), [editor.hiddenKey]: [] })
            }
        },
        GridLayout {
            Layout.fillWidth: true
            columns: 1
            rowSpacing: 0

            Repeater {
                // Keep the same delegate (and keyboard focus) as its layout row changes.
                model: editor.categoryModel.defaultOrder()

                SettingsRow {
                    id: categoryRow
                    required property string modelData
                    readonly property int position: editor.categoryOrder.indexOf(modelData)
                    readonly property bool categoryHidden: editor.hiddenCategories.includes(modelData)

                    objectName: editor.controlPrefix + "Row:" + modelData
                    Layout.row: position
                    Layout.column: 0
                    rootObj: editor.rootObj
                    searchable: false
                    verticalPadding: editor.s(3)
                    iconSize: 28
                    icon: editor.categoryModel.get(modelData).icon
                    title: editor.categoryModel.label(modelData, I18n)
                    titleColor: categoryHidden ? ThemeBackend.subtext0 : ThemeBackend.text

                    CategoryAction {
                        objectName: "moveUp"
                        enabled: categoryRow.position > 0
                        buttonIcon: "󰁝"
                        Accessible.name: I18n.t("guide.launcher.categories.move_up", "Move {category} up").replace("{category}", categoryRow.title)
                        onClicked: editor.moveCategory(categoryRow.modelData, -1)
                    }

                    CategoryAction {
                        objectName: "moveDown"
                        enabled: categoryRow.position < editor.categoryOrder.length - 1
                        buttonIcon: "󰁅"
                        Accessible.name: I18n.t("guide.launcher.categories.move_down", "Move {category} down").replace("{category}", categoryRow.title)
                        onClicked: editor.moveCategory(categoryRow.modelData, 1)
                    }

                    CategoryAction {
                        objectName: "categoryVisibility"
                        enabled: categoryRow.modelData !== editor.categoryModel.ALL_ID
                        buttonIcon: categoryRow.categoryHidden ? "󰈉" : "󰈈"
                        Accessible.name: (categoryRow.categoryHidden
                            ? I18n.t("guide.launcher.categories.show", "Show {category}")
                            : I18n.t("guide.launcher.categories.hide", "Hide {category}")).replace("{category}", categoryRow.title)
                        onClicked: editor.toggleCategory(categoryRow.modelData)
                    }
                }
            }
        }
    ]
}
