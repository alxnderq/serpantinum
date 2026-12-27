.pragma library

var ALL_ID = "All";
var FAVORITES_ID = "Favorites";
var OTHER_ID = "Other";

var CATEGORIES = [
    { id: ALL_ID, icon: "󰀻", label: "All apps" },
    { id: FAVORITES_ID, icon: "󰓎", label: "Favorites" },
    { id: "AudioVideo", icon: "󰎆", label: "Multimedia" },
    { id: "Development", icon: "󰅩", label: "Development" },
    { id: "Education", icon: "󰑴", label: "Education" },
    { id: "Game", icon: "󰊴", label: "Games" },
    { id: "Graphics", icon: "󰏘", label: "Graphics" },
    { id: "Network", icon: "󰖟", label: "Internet" },
    { id: "Office", icon: "󰈙", label: "Office" },
    { id: "Science", icon: "󰂓", label: "Science" },
    { id: "Settings", icon: "󰒓", label: "Settings" },
    { id: "System", icon: "󰍹", label: "System" },
    { id: "Utility", icon: "󰓅", label: "Utilities" },
    { id: OTHER_ID, icon: "󰋖", label: "Other" }
];

function get(id) {
    return CATEGORIES.find(category => category.id === id) || null;
}

// Pass the I18n singleton from the calling QML binding.
function label(id, i18n) {
    let category = get(id);
    return category ? i18n.t("applauncher.category." + id.toLowerCase(), category.label) : "";
}

function defaultOrder() {
    return CATEGORIES.map(category => category.id);
}

function normalizeOrder(order) {
    let result = Array.isArray(order) ? order.filter((id, index) => get(id) && order.indexOf(id) === index) : [];
    return result.concat(defaultOrder().filter(id => !result.includes(id)));
}

function normalizeHidden(hidden) {
    return Array.isArray(hidden)
        ? hidden.filter((id, index) => id !== ALL_ID && get(id) && hidden.indexOf(id) === index)
        : [];
}

// DesktopEntry.categories is a Qt string sequence, not a .desktop file's raw field.
function categoriesFor(desktopCategories) {
    let result = [];
    if (desktopCategories && typeof desktopCategories !== "string") {
        for (let category of CATEGORIES) {
            let id = category.id;
            if (id !== ALL_ID && id !== FAVORITES_ID && id !== OTHER_ID
                && Array.prototype.indexOf.call(desktopCategories, id) !== -1) {
                result.push(id);
            }
        }
    }
    return result.length > 0 ? result : [OTHER_ID];
}

function isFavorite(item, favoriteIds) {
    return item.kind === "app" && typeof item.payload === "string" && item.payload !== ""
        && Array.isArray(favoriteIds) && favoriteIds.includes(item.payload);
}

// Classify app rows with categoriesFor() when building them. Widget rows have no categoryIds.
function visibleCategories(items, favoriteIds, order, hidden) {
    let counts = Object.create(null);
    for (let item of items) {
        if (item.kind !== "app") continue;
        counts[ALL_ID] = (counts[ALL_ID] || 0) + 1;
        if (isFavorite(item, favoriteIds)) counts[FAVORITES_ID] = (counts[FAVORITES_ID] || 0) + 1;
        for (let id of item.categoryIds) counts[id] = (counts[id] || 0) + 1;
    }

    let hiddenIds = normalizeHidden(hidden);
    return normalizeOrder(order)
        .filter(id => id === ALL_ID || (counts[id] > 0 && !hiddenIds.includes(id)))
        .map(id => ({ id: id, icon: get(id).icon, count: counts[id] || 0 }));
}

function effectiveCategory(id, visible) {
    return visible.some(category => category.id === id) ? id : ALL_ID;
}

// Only scope the existing search candidates; do not replace matching or ranking.
function filterApps(items, id, visible, favoriteIds, query) {
    if (query.trim().length > 0) return items;
    let active = effectiveCategory(id, visible);
    if (active === ALL_ID) return items;
    if (active === FAVORITES_ID) return items.filter(item => isFavorite(item, favoriteIds));
    return items.filter(item => item.kind === "app" && item.categoryIds.includes(active));
}
