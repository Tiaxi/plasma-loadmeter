import org.kde.plasma.plasma5support as P5Support
import "Meter.js" as Meter

// Loaded separately so missing Plasma 5 Support only hides the CPU name.
P5Support.DataSource {
    property string modelName: ""
    engine: "executable"
    connectedSources: ["grep -m1 -E '^(model name|Hardware)[[:space:]]*:' /proc/cpuinfo"]
    onNewData: (source, data) => {
        modelName = Meter.cpuModel(data.stdout || "")
        disconnectSource(source)
    }
}
