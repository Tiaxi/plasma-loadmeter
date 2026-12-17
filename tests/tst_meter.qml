import QtQuick
import QtTest
import "../package/contents/ui/Meter.js" as Meter

TestCase {
    name: "Meter"

    function test_modelNames() {
        compare(Meter.cpuModel("model name\t: AMD Ryzen 7 7700 8-Core Processor\n"), "AMD Ryzen 7 7700")
        compare(Meter.cpuModel("Hardware : Example ARM CPU"), "Example ARM CPU")
        compare(Meter.cpuModel(""), "")
        compare(Meter.gpuModel("Navi [Radeon] (Radeon Graphics)"), "Radeon Graphics")
        compare(Meter.gpuModel("Intel(R) Graphics (iGPU)"), "Intel(R) Graphics (iGPU)")
    }

    function test_gpuSelection() {
        const cards = [{id: "gpu1", name: "Integrated"}, {id: "gpu2", name: "Discrete"}]
        compare(Meter.selectedGpu(cards, "").name, "Integrated")
        compare(Meter.selectedGpu(cards, "gpu2").name, "Discrete")
        compare(Meter.selectedGpu([], ""), undefined)
        compare(Meter.selectedGpu(cards, "gpu0"), undefined)
        const choices = Meter.gpuChoices(cards, "gpu0", "Auto", "Unavailable")
        compare(choices[0].id, "")
        compare(choices[3].label, "gpu0 (Unavailable)")
        compare(Meter.gpuChoices(cards, "gpu2", "Auto", "Unavailable").length, 3)
    }

    function test_windowAndGaps() {
        let history = [100, 50, null, 0]
        compare(Meter.stats(history, 3), {average: "25%", peak: "50%"})
        compare(Meter.stats(history, 4), {average: "50%", peak: "100%"})
        compare(Meter.stats([null], 30), {average: "—", peak: "—"})
        for (let i = 0; i < 300; ++i)
            history = Meter.appendSample(history, i % 10)
        compare(history.length, 300)
        compare(Meter.stats(history, 300), {average: "5%", peak: "9%"})
    }
}
