.pragma library
.import "Categories.js" as Categories

var ALL_ID = Categories.ALL_ID;
var FAVORITES_ID = Categories.FAVORITES_ID;
var CATEGORIES = [
    { id: ALL_ID, icon: "󰈔", label: "All files" },
    Categories.get(FAVORITES_ID),
    { id: "Folders", icon: "󰉋", label: "Folders" },
    { id: "Documents", icon: "󰈙", label: "Documents" },
    { id: "Images", icon: "󰋩", label: "Images" },
    { id: "Videos", icon: "󰕧", label: "Videos" },
    { id: "Audio", icon: "󰎆", label: "Audio" },
    { id: "Code", icon: "󰅩", label: "Code" },
    { id: "Archives", icon: "󰛫", label: "Archives" },
    Categories.get(Categories.OTHER_ID)
];

function defaultOrder() {
    return CATEGORIES.map(category => category.id);
}

function normalizeOrder(order) {
    const known = Array.isArray(order) ? order.filter((id, index) => get(id) && order.indexOf(id) === index) : [];
    return known.concat(defaultOrder().filter(id => !known.includes(id)));
}

function normalizeHidden(hidden) {
    return Array.isArray(hidden)
        ? hidden.filter((id, index) => id !== ALL_ID && get(id) && hidden.indexOf(id) === index)
        : [];
}

function get(id) {
    return CATEGORIES.find(category => category.id === id) || null;
}

function label(id, i18n) {
    const category = get(id);
    return category ? i18n.t("applauncher.file_category." + id.toLowerCase(), category.label) : "";
}

function visible(order, hidden, favoritePaths) {
    const hiddenIds = normalizeHidden(hidden);
    const hasFavorites = Array.isArray(favoritePaths)
        && favoritePaths.some(path => typeof path === "string" && path.startsWith("/"));
    // The All results are capped, so their contents cannot prove a type is empty.
    return normalizeOrder(order)
        .filter(id => !hiddenIds.includes(id) && (id !== FAVORITES_ID || hasFavorites))
        .map(id => ({ id: id }));
}

function effective(id, visible) {
    return Categories.effectiveCategory(id, visible);
}
