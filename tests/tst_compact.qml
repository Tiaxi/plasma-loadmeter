import QtQuick
import QtTest
import "../package/contents/ui" as LoadMeter

TestCase {
    name: "Compact"
    when: windowShown
    width: 120
    height: 100

    LoadMeter.CompactView {
        id: meter
        vertical: true
        width: 60
        height: vertical ? panelHeight : 40
        cpuAccent: "#3daee9"
        gpuAccent: "#f69136"
        cpuLoad: ({available: true, value: 9.6})
        gpuLoad: ({available: true, value: 100})
    }

    function test_reading_data() {
        return [
            {tag: "round", value: 9.6, available: true, text: "10", fill: 5},
            {tag: "idle", value: 0, available: true, text: "0", fill: 0},
            {tag: "full", value: 100, available: true, text: "100", fill: 56},
            {tag: "missing", value: null, available: false, text: "—", fill: 0}
        ]
    }

    function test_reading(data) {
        const height = meter.height
        meter.gpuLoad = {available: data.available, value: data.value}
        compare(findChild(meter, "GPUDigits").text, data.text)
        compare(findChild(meter, "GPUUnit").text, data.available ? "%" : "")
        compare(findChild(meter, "GPUFill").width, data.fill)
        compare(findChild(meter, "CPUDigits").text, "10")
        compare(meter.height, height)
    }

    function test_alignment() {
        meter.gpuLoad = {available: true, value: 100}
        for (const prefix of ["CPU", "GPU"]) {
            const digits = findChild(meter, prefix + "Digits")
            const unit = findChild(meter, prefix + "Unit")
            // Fractional vertical centering blurs the digits at small sizes.
            compare(digits.height, digits.implicitHeight)
            compare(digits.y, Math.floor(digits.y))
            compare(digits.y + digits.baselineOffset, unit.y + unit.baselineOffset)
            verify(!digits.truncated)
            verify(digits.x + digits.width <= unit.x)
        }
    }

    function test_settings() {
        const previousHeight = meter.panelHeight
        const baseSize = meter.valuePx
        meter.showBars = false
        compare(meter.panelHeight, previousHeight - 8)
        meter.showBars = true
        for (const scale of [75, 125, 150]) {
            meter.fontScale = scale
            verify(scale > 100 ? meter.valuePx > baseSize : meter.valuePx < baseSize)
            test_alignment()
        }
        meter.fontScale = 100
        compare(meter.panelHeight, previousHeight)
    }
}
