.pragma library

var regions = ["auto", "en-US", "en-GB", "en-AU", "en-CA", "es-ES", "de-DE", "fr-FR", "it-IT", "pt-BR", "ja-JP", "zh-CN"];

function market(region, localeName) {
    if (regions.indexOf(region) > 0) return region;
    let localeMarket = localeName.replace("_", "-");
    return regions.indexOf(localeMarket) > 0 ? localeMarket : "en-US";
}

function resolution(screens) {
    if (screens.length === 0) return "";
    return screens.some(screen => {
        let scale = screen.devicePixelRatio || 1;
        return screen.width * scale > 1920 || screen.height * scale > 1080;
    }) ? "UHD" : "1920x1080";
}
