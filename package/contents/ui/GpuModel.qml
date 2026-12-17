import QtQuick
import org.kde.ksysguard.sensors as Sensors
import "Meter.js" as Meter

Sensors.SensorTreeModel {
    id: tree
    property var devices: []

    function refresh() {
        const cards = []
        if (rowCount() > 0) {
            // Exclude the "all GPUs" aggregate and sensor group expressions.
            const role = Sensors.SensorTreeModel.SensorId
            const hits = match(index(0, 0), role, "^gpu/gpu[0-9]+/usage$", -1,
                               Qt.MatchRecursive | Qt.MatchRegularExpression)
            for (const hit of hits) {
                const id = data(hit, role).split("/")[1]
                const name = Meter.gpuModel(String(data(hit.parent, Qt.DisplayRole) || ""))
                cards.push({id, name, label: name ? name + " · " + id : id})
            }
            cards.sort((a, b) => Number(a.id.slice(3)) - Number(b.id.slice(3)))
        }
        devices = cards
    }
    Component.onCompleted: Qt.callLater(refresh)
    onRowsInserted: Qt.callLater(refresh)
    onRowsRemoved: Qt.callLater(refresh)
    onModelReset: Qt.callLater(refresh)
}
