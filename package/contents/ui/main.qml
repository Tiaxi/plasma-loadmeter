pragma ComponentBehavior: Bound
import QtQuick
import org.kde.plasma.plasmoid
import org.kde.plasma.core as PlasmaCore
import org.kde.ksysguard.sensors as Sensors
import "Meter.js" as Meter

PlasmoidItem {
    id: root
    Plasmoid.status: PlasmaCore.Types.ActiveStatus
    Plasmoid.icon: "utilities-system-monitor"
    readonly property var cfg: Plasmoid.configuration
    readonly property bool vertical: Plasmoid.formFactor === PlasmaCore.Types.Vertical
    readonly property color cpuColor: cfg.cpuColor
    readonly property color gpuColor: cfg.gpuColor
    readonly property int seconds: Math.max(30, Math.min(300, cfg.historySeconds))
    readonly property var device: Meter.selectedGpu(cards.devices, cfg.gpuId)
    readonly property string gpuPath: device ? "gpu/" + device.id + "/" : ""
    // The optional CPU data source is loaded dynamically.
    readonly property string processor: cpuModel.item?.modelName || "" // qmllint disable missing-property
    readonly property string card: device?.name || device?.id || cfg.gpuId

    Loader { id: cpuModel; source: "CpuModel.qml" }
    GpuModel { id: cards }

    component Reading: Sensors.Sensor {
        updateRateLimit: 1000
        readonly property bool available: sensorId !== "" && status === Sensors.Sensor.Ready && value != null && isFinite(value)
    }

    component Load: Reading {
        readonly property string precise: available ? formattedValue : i18n("Unavailable")
        property var history: []
        readonly property var summary: Meter.stats(history, root.seconds)
        readonly property string average: summary.average
        readonly property string peak: summary.peak
        onSensorIdChanged: history = []

        function record() {
            history = Meter.appendSample(history, available ? Number(value) : null)
        }
    }

    Load { id: cpu; sensorId: "cpu/all/usage" }
    Load { id: gpu; sensorId: root.gpuPath ? root.gpuPath + "usage" : "" }
    Reading { id: cpuTemp; sensorId: root.cfg.showThermals ? "cpu/all/maximumTemperature" : "" }
    Reading { id: gpuTemp; sensorId: root.cfg.showThermals && root.gpuPath ? root.gpuPath + "temperature" : "" }
    Reading { id: power; sensorId: root.cfg.showThermals && root.gpuPath ? root.gpuPath + "power1" : "" }

    Timer {
        interval: 1000
        running: true
        repeat: true
        onTriggered: {
            cpu.record()
            gpu.record()
        }
    }

    toolTipMainText: i18n("CPU and GPU usage")
    toolTipSubText: [
        "CPU  " + cpu.precise + (cfg.showThermals && cpuTemp.available ? "  ·  " + cpuTemp.formattedValue : ""),
        "GPU  " + gpu.precise + (cfg.showThermals && gpuTemp.available ? "  ·  " + gpuTemp.formattedValue : "")
            + (cfg.showThermals && power.available ? "  ·  " + power.formattedValue : ""),
        i18n("Average (%1 s)   CPU %2   GPU %3", Math.min(seconds, cpu.history.length), cpu.average, gpu.average),
        processor, card
    ].filter(Boolean).join("\n")

    preferredRepresentation: compactRepresentation
    compactRepresentation: CompactView {
        vertical: root.vertical
        cpuLoad: cpu
        gpuLoad: gpu
        cpuAccent: root.cpuColor
        gpuAccent: root.gpuColor
        fontScale: root.cfg.fontScale
        showBars: root.cfg.showBars
        onClicked: root.expanded = !root.expanded
    }
    fullRepresentation: HistoryView {
        cpuLoad: cpu
        gpuLoad: gpu
        cpuAccent: root.cpuColor
        gpuAccent: root.gpuColor
        cpuName: root.processor
        gpuName: root.card
        seconds: root.seconds
    }
}
