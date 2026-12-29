import QtQuick
import QtTest
import "../src/quickshell/launcher/UnitQuery.js" as UnitQuery

TestCase {
    name: "LauncherUnitQuery"

    function result(query) {
        let found = UnitQuery.evaluate(query);
        return found === null ? null : found.title;
    }

    function test_convertsBetweenUnits_data() {
        return [
            { tag: "length", query: "5 ft to cm", title: "5 ft = 152.4 cm" },
            { tag: "no space, 'in' keyword", query: "10km in mi", title: "10 km = 6.213711922 mi" },
            { tag: "inches as source", query: "2 in to mm", title: "2 in = 50.8 mm" },
            { tag: "temperature aliases", query: "100 c to f", title: "100 °C = 212 °F" },
            { tag: "negative", query: "-40 F to C", title: "−40 °F = −40 °C" },
            { tag: "decimal comma", query: "1,5 kg to g", title: "1.5 kg = 1500 g" },
            { tag: "unit names", query: "3 feet to meters", title: "3 ft = 0.9144 m" },
            { tag: "area alias", query: "1 m2 to ft2", title: "1 m² = 10.76391042 ft²" },
            { tag: "data keeps case", query: "1 GiB to MB", title: "1 GiB = 1073.741824 MB" }
        ];
    }

    function test_convertsBetweenUnits(data) {
        compare(result(data.query), data.title);
    }

    function test_copiesPlainNumber() {
        compare(UnitQuery.evaluate("-40 F to C").value, "-40");
    }

    function test_ignoresOtherQueries_data() {
        return ["", "firefox", "128*7", "5 ft", "5 ft to", "5 ft to kg", "5 foo to bar",
                "> 5 ft to cm", "5 usd to eur", "sqrt 4 to m"].map(q => ({ tag: q || "empty", query: q }));
    }

    function test_ignoresOtherQueries(data) {
        compare(result(data.query), null);
    }
}
