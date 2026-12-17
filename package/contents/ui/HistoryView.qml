pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Layouts
import QtQuick.Controls as QQC2
import org.kde.kirigami as Kirigami

ColumnLayout {
    id: view
    required property var cpuLoad
    required property var gpuLoad
    required property color cpuAccent
    required property color gpuAccent
    required property string cpuName
    required property string gpuName
    required property int seconds
    Layout.minimumWidth: Kirigami.Units.gridUnit * 16
    Layout.minimumHeight: Kirigami.Units.gridUnit * 13
    Layout.preferredWidth: Kirigami.Units.gridUnit * 20
    Layout.preferredHeight: Kirigami.Units.gridUnit * 16
    spacing: Kirigami.Units.smallSpacing

    Kirigami.Heading {
        text: view.seconds < 60 ? i18n("Last %1 seconds", view.seconds)
                               : i18np("Last minute", "Last %1 minutes", view.seconds / 60)
        level: 3
    }
    component Plot: ColumnLayout {
        id: plot
        required property string title
        required property string device
        required property var load
        required property color accent
        Layout.fillHeight: true
        Layout.fillWidth: true
        spacing: Kirigami.Units.smallSpacing
        RowLayout {
            QQC2.Label {
                text: plot.title
                color: plot.accent
                font.bold: true
            }
            QQC2.Label {
                text: plot.device
                textFormat: Text.PlainText
                elide: Text.ElideRight
                Layout.fillWidth: true
                Layout.minimumWidth: 0
            }
            QQC2.Label {
                text: plot.load.precise
                font.bold: true
            }
        }
        Rectangle {
            Layout.fillWidth: true
            Layout.fillHeight: true
            color: Qt.alpha(Kirigami.Theme.textColor, 0.06)
            Rectangle {
                anchors.centerIn: parent
                height: 1
                width: parent.width
                color: Qt.alpha(Kirigami.Theme.textColor, 0.14)
            }
            Repeater {
                model: view.seconds
                delegate: Rectangle {
                    required property int index
                    readonly property var sample: plot.load.history[index + plot.load.history.length - view.seconds]
                    readonly property real step: parent.width / view.seconds
                    x: Math.floor(index * step)
                    width: Math.max(1, Math.floor((index + 1) * step) - x - (step >= 3 ? 1 : 0))
                    anchors.bottom: parent.bottom
                    color: plot.accent
                    height: Math.max(0, Math.min(100, sample || 0)) * parent.height / 100
                }
            }
        }
        QQC2.Label {
            Layout.alignment: Qt.AlignRight
            text: i18n("Avg %1   Peak %2", plot.load.average, plot.load.peak)
            font: Kirigami.Theme.smallFont
            opacity: 0.8
        }
    }
    Plot { title: "CPU"; device: view.cpuName; load: view.cpuLoad; accent: view.cpuAccent }
    Plot { title: "GPU"; device: view.gpuName; load: view.gpuLoad; accent: view.gpuAccent }
}
