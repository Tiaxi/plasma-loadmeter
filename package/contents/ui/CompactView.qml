pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Layouts
import org.kde.kirigami as Kirigami

MouseArea {
    id: view
    required property bool vertical
    required property var cpuLoad
    required property var gpuLoad
    required property color cpuAccent
    required property color gpuAccent
    property int fontScale: 100
    property bool showBars: true
    hoverEnabled: true

    // Reserve room for 100% in both rows so the panel never shifts with load.
    readonly property int pad: 2
    readonly property int fontPx: Math.max(6, Math.floor(Math.min(12,
        vertical ? 100 * (width - 2 * pad) / reference.advanceWidth : (height - 12) / 2.24)))
    readonly property int barSpace: showBars ? 4 : 0
    readonly property int baseHeight: Math.ceil(fontPx * 1.12) + (vertical ? 1 : 0)
    readonly property int scaledHeight: Math.round(baseHeight * fontScale / 100)
    readonly property int labelHeight: vertical ? scaledHeight
        : Math.min(scaledHeight, Math.max(7, Math.floor(height / 2) - barSpace))
    readonly property int valuePx: Math.max(6, Math.floor(labelHeight / 1.12))
    // Keep room for three digits when enlarging the text in a narrow panel.
    readonly property int unitPx: Math.max(6, Math.min(valuePx, Math.floor(width / 5)))
    readonly property int titlePx: Math.max(6, Math.min(Math.floor(width / 6),
        Math.round((fontPx - 1) * fontScale / 100), labelHeight - 1))
    readonly property int rowHeight: labelHeight + barSpace
    readonly property int panelHeight: 2 * rowHeight + 2
    readonly property int panelWidth: Math.ceil(74 * fontScale / 100)
    implicitHeight: vertical ? panelHeight : 40
    implicitWidth: vertical ? 60 : panelWidth
    Layout.minimumHeight: vertical ? panelHeight : -1
    Layout.preferredHeight: vertical ? panelHeight : -1
    Layout.maximumHeight: vertical ? panelHeight : -1
    Layout.minimumWidth: vertical ? -1 : panelWidth
    Layout.preferredWidth: vertical ? -1 : panelWidth
    Layout.maximumWidth: vertical ? -1 : panelWidth

    TextMetrics {
        id: reference
        font.family: Kirigami.Theme.defaultFont.family
        font.pixelSize: 100
        font.features: { "tnum": 1 }
        text: "GPU 100%"
    }

    component Label: Text {
        font.family: Kirigami.Theme.defaultFont.family
        font.pixelSize: view.fontPx
        font.features: { "tnum": 1 }
        color: Kirigami.Theme.textColor
    }
    component MeterRow: Item {
        id: row
        required property string title
        required property var load
        required property color accent
        width: view.width - 2 * view.pad
        height: view.rowHeight
        Label {
            id: nameLabel
            y: Math.floor((view.labelHeight - height) / 2)
            text: row.title
            color: row.accent
            font.weight: Font.DemiBold
            font.pixelSize: view.titlePx
        }
        Label {
            id: digits
            objectName: row.title + "Digits"
            // Use the natural line height and snap to whole pixels like Net Meter.
            y: Math.floor((view.labelHeight - height) / 2)
            anchors.left: nameLabel.right
            anchors.leftMargin: 1
            anchors.right: unit.left
            anchors.rightMargin: Math.round(view.unitPx * 0.22)
            horizontalAlignment: Text.AlignRight
            font.pixelSize: view.valuePx
            fontSizeMode: Text.HorizontalFit
            minimumPixelSize: 6
            text: row.load.available ? Math.round(row.load.value) : "—"
        }
        Label {
            id: unit
            objectName: row.title + "Unit"
            anchors.right: parent.right
            anchors.baseline: digits.baseline
            font.pixelSize: view.unitPx
            opacity: 0.7
            text: row.load.available ? "%" : ""
        }
        Rectangle {
            visible: view.showBars
            y: view.labelHeight
            width: parent.width
            height: 3
            radius: 1
            color: Qt.alpha(Kirigami.Theme.textColor, 0.14)
            Rectangle {
                height: parent.height
                objectName: row.title + "Fill"
                width: row.load.available ? Math.round(parent.width * Math.min(100, Math.max(0, row.load.value)) / 100) : 0
                radius: 1
                color: row.accent
            }
        }
    }
    Column {
        anchors.centerIn: parent
        MeterRow { title: "CPU"; load: view.cpuLoad; accent: view.cpuAccent }
        MeterRow { title: "GPU"; load: view.gpuLoad; accent: view.gpuAccent }
    }
}
