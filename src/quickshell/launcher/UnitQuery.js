.pragma library
.import "../quickactions/actions/ConverterEngine.js" as Conv

// "<number> <unit> to|in <unit>". Currency is left out because it needs rates.
var PATTERN = /^([-−]?\d+(?:[.,]\d+)?)\s*(\S+(?: oz)?)\s+(?:to|in)\s+(\S+(?: oz)?)$/i;

var ALIASES = {
    "millimeter": "mm", "centimeter": "cm", "meter": "m", "kilometer": "km",
    "inch": "in", "inches": "in", "foot": "ft", "feet": "ft", "yard": "yd", "mile": "mi",
    "gram": "g", "kilogram": "kg", "kilo": "kg", "ounce": "oz", "pound": "lb", "lbs": "lb",
    "liter": "L", "litre": "L", "milliliter": "mL", "gallon": "gal", "cup": "cup",
    "c": "°C", "celsius": "°C", "f": "°F", "fahrenheit": "°F", "kelvin": "K",
    "mm2": "mm²", "cm2": "cm²", "m2": "m²", "km2": "km²", "in2": "in²", "ft2": "ft²", "mi2": "mi²", "m3": "m³",
    "kmh": "km/h", "kph": "km/h",
    "sec": "s", "second": "s", "minute": "min", "hr": "h", "hour": "h", "day": "d",
    "week": "wk", "month": "mo", "year": "yr", "byte": "B"
};

function findUnit(text) {
    var lower = text.toLowerCase();
    var singular = lower.replace(/s$/, "");
    var name = ALIASES[lower] || ALIASES[singular] || text;
    var insensitive = null;
    for (var category in Conv.UNITS) {
        var ids = Conv.unitIds(category);
        for (var i = 0; i < ids.length; i++) {
            if (ids[i] === name) return { id: ids[i], category: category };
            if (!insensitive && ids[i].toLowerCase() === name.toLowerCase())
                insensitive = { id: ids[i], category: category };
        }
    }
    return insensitive;
}

function evaluate(query) {
    var match = PATTERN.exec((query || "").trim());
    if (!match) return null;
    var from = findUnit(match[2]);
    var to = findUnit(match[3]);
    if (!from || !to || from.category !== to.category) return null;

    var amount = Number(match[1].replace("−", "-").replace(",", "."));
    var result = Conv.formatValue(Conv.convert(from.category, from.id, to.id, amount), from.category);
    if (result === "") return null;
    return {
        title: Conv.formatValue(amount, from.category) + " " + from.id + " = " + result + " " + to.id,
        value: result.replace("−", "-")
    };
}
