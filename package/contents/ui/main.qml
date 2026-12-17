pragma ComponentBehavior: Bound
import QtQuick
import org.kde.plasma.plasmoid
import org.kde.plasma.core as PlasmaCore
import org.kde.ksysguard.sensors as Sensors

PlasmoidItem {
    id: root
    Plasmoid.status: PlasmaCore.Types.ActiveStatus
    Plasmoid.icon: "utilities-system-monitor"
    readonly property bool vertical: Plasmoid.formFactor === PlasmaCore.Types.Vertical
    readonly property color cpuColor: "#3daee9"
    readonly property color gpuColor: "#f69136"

    component Reading: Sensors.Sensor {
        updateRateLimit: 1000
        readonly property bool available: status === Sensors.Sensor.Ready && value != null && isFinite(value)
    }

    component Load: Reading {
        readonly property string precise: available ? formattedValue : i18n("Unavailable")
        property var history: []
        readonly property var samples: history.filter(x => x !== null)
        readonly property string average: samples.length ? Math.round(samples.reduce((a,b) => a+b, 0) / samples.length) + "%" : "—"
        readonly property string peak: samples.length ? Math.round(Math.max(...samples)) + "%" : "—"

        function record() {
            history = history.slice(-59).concat([available ? Number(value) : null])
        }
    }

    Load { id: cpu; sensorId: "cpu/all/usage" }
    Load { id: gpu; sensorId: "gpu/gpu0/usage" }
    Reading { id: cpuTemp; sensorId: "cpu/all/maximumTemperature" }
    Reading { id: gpuTemp; sensorId: "gpu/gpu0/temperature" }
    Reading { id: power; sensorId: "gpu/gpu0/power1" }
    Sensors.Sensor { id: gpuName; sensorId: "gpu/gpu0/name" }

    Timer {
        interval: 1000
        running: true
        repeat: true
        onTriggered: {
            cpu.record()
            gpu.record()
        }
    }

    readonly property string card: {
        const name = String(gpuName.value || "")
        const model = name.match(/\(([^()]+)\)$/)
        return model ? model[1] : name
    }

    toolTipMainText: i18n("CPU and GPU usage")
    toolTipSubText: [
        "CPU  " + cpu.precise + (cpuTemp.available ? "  ·  " + cpuTemp.formattedValue : ""),
        "GPU  " + gpu.precise + (gpuTemp.available ? "  ·  " + gpuTemp.formattedValue : "")
            + (power.available ? "  ·  " + power.formattedValue : ""),
        i18n("Average (%1 s)   CPU %2   GPU %3", cpu.history.length, cpu.average, gpu.average),
        card
    ].filter(Boolean).join("\n")

    preferredRepresentation: compactRepresentation
    compactRepresentation: CompactView {
        vertical: root.vertical
        cpuLoad: cpu
        gpuLoad: gpu
        cpuAccent: root.cpuColor
        gpuAccent: root.gpuColor
        onClicked: root.expanded = !root.expanded
    }
    fullRepresentation: HistoryView {
        cpuLoad: cpu
        gpuLoad: gpu
        cpuAccent: root.cpuColor
        gpuAccent: root.gpuColor
        gpuName: root.card
    }
}
