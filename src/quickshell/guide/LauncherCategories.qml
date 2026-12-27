pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import "../"
import "../reusables"
import "../launcher/Categories.js" as Categories

SettingsGroup {
    id: editor

    required property ConfigSection config

    readonly property var categoryOrder: Categories.normalizeOrder(config.get("categoryOrder"))
    readonly property var hiddenCategories: Categories.normalizeHidden(config.get("hiddenCategories"))

    settingId: "launcher_show_categories"
    searchKeywords: "launcher apps category categories filter visibility order"
    icon: "󰀻"
    title: I18n.t("guide.launcher.categories.show_title", "Show categories")
    description: I18n.t("guide.launcher.categories.show_desc", "Show the category bar in the launcher. When disabled, the launcher shows all apps as usual.")
    expanded: config.get("showCategories", false) === true

    function moveCategory(categoryId, step) {
        const order = categoryOrder.slice();
        const from = order.indexOf(categoryId);
        const to = from + step;
        if (from < 0 || to < 0 || to >= order.length) return;
        order.splice(from, 1);
        order.splice(to, 0, categoryId);
        config.set("categoryOrder", order);
    }

    function toggleCategory(categoryId) {
        if (categoryId === Categories.ALL_ID) return;
        const next = hiddenCategories.includes(categoryId)
            ? hiddenCategories.filter(id => id !== categoryId)
            : hiddenCategories.concat(categoryId);
        config.set("hiddenCategories", next);
    }

    Toggle {
        objectName: "launcherShowCategories"
        Layout.alignment: Qt.AlignRight | Qt.AlignVCenter
        Accessible.role: Accessible.CheckBox
        Accessible.name: editor.title
        Accessible.checked: checked
        checked: editor.expanded
        accentColor: ThemeBackend.mauve
        baseColor: ThemeBackend.surface1
        handleColor: ThemeBackend.crust
        handleOffColor: ThemeBackend.text
        onToggled: value => editor.config.set("showCategories", value)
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
            title: I18n.t("guide.launcher.categories.title", "Application categories")
            description: I18n.t("guide.launcher.categories.desc", "Reorder categories or change their visibility. Empty categories are hidden automatically.")

            ClickButton {
                id: reset
                objectName: "launcherCategoryReset"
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
                onClicked: editor.config.setMany({ categoryOrder: Categories.defaultOrder(), hiddenCategories: [] })
            }
        },
        GridLayout {
            Layout.fillWidth: true
            columns: 1
            rowSpacing: 0

            Repeater {
                // Keep the same delegate (and keyboard focus) as its layout row changes.
                model: Categories.defaultOrder()

                SettingsRow {
                    id: categoryRow
                    required property string modelData
                    readonly property int position: editor.categoryOrder.indexOf(modelData)
                    readonly property bool categoryHidden: editor.hiddenCategories.includes(modelData)

                    objectName: "launcherCategoryRow:" + modelData
                    Layout.row: position
                    Layout.column: 0
                    rootObj: editor.rootObj
                    searchable: false
                    verticalPadding: editor.s(3)
                    iconSize: 28
                    icon: Categories.get(modelData).icon
                    title: Categories.label(modelData, I18n)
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
                        enabled: categoryRow.modelData !== Categories.ALL_ID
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
