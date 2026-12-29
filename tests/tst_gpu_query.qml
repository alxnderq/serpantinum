import QtQuick
import QtTest
import "../src/quickshell/singletons/info/GpuQuery.js" as GpuQuery

TestCase {
    name: "GpuQuery"

    function test_readsUsageAndTemperature() {
        compare(GpuQuery.parse("12, 41\n"), { usage: 12, temp: 41 });
    }

    function test_roundsFractionalReadings() {
        // Some drivers report the temperature with decimals.
        compare(GpuQuery.parse("5, 42.84"), { usage: 5, temp: 43 });
    }

    function test_usesTheFirstGpu() {
        compare(GpuQuery.parse("0, 38\n99, 80\n"), { usage: 0, temp: 38 });
    }

    function test_reportsUnavailable_data() {
        return ["", "[N/A], 41", "12, [N/A]", "NVIDIA-SMI has failed", "12"]
            .map(text => ({ tag: text || "empty", text: text }));
    }

    function test_reportsUnavailable(data) {
        compare(GpuQuery.parse(data.text), { usage: -1, temp: -1 });
    }
}
