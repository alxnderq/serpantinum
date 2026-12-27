import QtQuick
import QtQuick.Layouts
import "../../"
import "../../reusables"
import "../../reusables/guide"
import "../../wallpaper/BingDaily.js" as BingDaily

SettingsGroup {
    id: section
    required property var tab

    readonly property bool carouselEnabled: Config.getSetting("wallpaperCarousel.enabled", false) === true
    readonly property bool bingEnabled: Config.getSetting("wallpaperCarousel.source", "local") === "bing"
    readonly property int carouselInterval: Wallpaper.clampCarouselInterval(Config.getSetting("wallpaperCarousel.interval", Wallpaper.carouselDefaultInterval))

    rootObj: section.tab.rootObj
    settingId: "wallpaper_carousel"
    searchKeywords: "wallpaper carousel slideshow rotate cycle random automatic change shuffle timer bing daily"
    icon: "󰸉"
    title: I18n.t("guide.theme.wallpaper.carousel.title", "Wallpaper carousel")
    description: I18n.t("guide.theme.wallpaper.carousel.desc", "Rotate wallpapers from your directory or show Bing’s daily image")
    expanded: section.carouselEnabled

    Toggle {
        Layout.alignment: Qt.AlignRight | Qt.AlignVCenter
        checked: section.carouselEnabled
        accentColor: ThemeBackend.mauve
        baseColor: ThemeBackend.surface1
        handleColor: ThemeBackend.crust
        handleOffColor: ThemeBackend.text
        onToggled: function(c) {
            Config.setSetting("wallpaperCarousel.enabled", c);
        }
    }

    component CarouselDropdown: Dropdown {
        id: selector
        required property string settingKey
        required property string labelKey
        required property var values
        readonly property var storedValue: Config.getSetting(selector.settingKey, selector.values[0])

        Layout.preferredWidth: section.rootObj.s(200)
        Layout.preferredHeight: section.rootObj.s(32)
        Layout.alignment: Qt.AlignVCenter
        options: selector.values.map(value => I18n.t(selector.labelKey + "." + value, value))
        currentIndex: Math.max(0, selector.values.indexOf(selector.storedValue))
        fuzzySearch: false
        fontFamily: ThemeBackend.fontFamily
        accentColor: ThemeBackend.mauve
        baseColor: ThemeBackend.surface0
        hoverColor: ThemeBackend.surface1
        dropdownColor: ThemeBackend.surface0
        borderColor: Qt.alpha(ThemeBackend.surface2, 0.6)
        textColor: ThemeBackend.text
        activeTextColor: ThemeBackend.crust
        cornerRadius: ThemeBackend.borderRadius
        fontPixelSize: section.rootObj.s(11)
        onValueChanged: function(index) {
            if (index >= 0 && index < selector.values.length && selector.values[index] !== selector.storedValue) {
                Config.setSetting(selector.settingKey, selector.values[index]);
            }
        }
    }

    subSettings: [
        SettingsRow {
            rootObj: section.tab.rootObj
            settingId: "wallpaper_carousel_source"
            searchKeywords: "wallpaper carousel source local bing daily"
            baseColor: Qt.alpha(ThemeBackend.surface1, 0.35)
            icon: "󰸉"
            title: I18n.t("guide.theme.wallpaper.carousel.source.title", "Wallpaper source")
            description: I18n.t("guide.theme.wallpaper.carousel.source.desc", "Choose local rotation or the Bing image of the day")

            CarouselDropdown {
                settingKey: "wallpaperCarousel.source"
                labelKey: "guide.theme.wallpaper.carousel.source"
                values: ["local", "bing"]
            }
        },
        SettingsRow {
            rootObj: section.tab.rootObj
            settingId: "wallpaper_carousel_bing_region"
            searchKeywords: "wallpaper carousel bing daily region country market locale"
            hiddenByConfig: !section.bingEnabled
            baseColor: Qt.alpha(ThemeBackend.surface1, 0.35)
            icon: "󰖟"
            title: I18n.t("guide.theme.wallpaper.carousel.region.title", "Bing region")
            description: I18n.t("guide.theme.wallpaper.carousel.region.desc", "Choose which region’s daily image to show")

            CarouselDropdown {
                settingKey: "wallpaperCarousel.bingRegion"
                labelKey: "guide.theme.wallpaper.carousel.region"
                values: BingDaily.regions
            }
        },
        SettingsRow {
            rootObj: section.tab.rootObj
            settingId: "wallpaper_carousel_interval"
            hiddenByConfig: section.bingEnabled
            searchKeywords: "wallpaper carousel interval frequency how often seconds period delay timer"
            baseColor: Qt.alpha(ThemeBackend.surface1, 0.35)
            icon: "󰔛"
            title: I18n.t("guide.theme.wallpaper.carousel.interval.title", "Change interval")
            description: I18n.t("guide.theme.wallpaper.carousel.interval.desc", "Seconds between wallpaper changes, from 10 seconds up to a week")

            NumberSelector {
                id: intervalSelector
                Layout.alignment: Qt.AlignRight | Qt.AlignVCenter
                implicitWidth: rootObj.s(140)
                implicitHeight: rootObj.s(32)
                from: Wallpaper.carouselMinInterval
                to: Wallpaper.carouselMaxInterval
                stepSize: 10
                decimals: 0
                suffix: "s"
                value: section.carouselInterval
                baseColor: ThemeBackend.surface0
                accentColor: ThemeBackend.mauve
                buttonColor: ThemeBackend.surface1
                buttonTextColor: ThemeBackend.text
                textColor: ThemeBackend.text
                subTextColor: ThemeBackend.subtext0
                borderColor: Qt.alpha(ThemeBackend.surface2, 0.6)
                cornerRadius: ThemeBackend.borderRadius
                fontFamily: ThemeBackend.fontFamily
                fontPixelSize: rootObj.s(11)
                onValueChanged: {
                    let v = Wallpaper.clampCarouselInterval(intervalSelector.value);
                    if (section.carouselInterval !== v) {
                        Config.setSetting("wallpaperCarousel.interval", v);
                    }
                }
            }
        }
    ]
}
