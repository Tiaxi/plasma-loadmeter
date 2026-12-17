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
    required property string gpuName
    Layout.minimumWidth: Kirigami.Units.gridUnit * 16
    Layout.minimumHeight: Kirigami.Units.gridUnit * 12
    Layout.preferredWidth: Kirigami.Units.gridUnit * 19
    Layout.preferredHeight: Kirigami.Units.gridUnit * 14
    spacing: Kirigami.Units.smallSpacing

    Kirigami.Heading {
        text: i18n("Last 60 seconds")
        level: 3
    }
    component Plot: ColumnLayout {
        id: plot
        required property string title
        required property var load
        required property color accent
        Layout.fillHeight: true
        Layout.fillWidth: true
        RowLayout {
            QQC2.Label {
                text: plot.title + "  " + plot.load.precise
                color: plot.accent
                font.bold: true
                Layout.fillWidth: true
            }
            QQC2.Label {
                text: i18n("Avg %1   Peak %2", plot.load.average, plot.load.peak)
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
            Row {
                anchors.fill: parent
                Repeater {
                    model: 60
                    delegate: Item {
                        required property int index
                        readonly property var sample: plot.load.history[index + plot.load.history.length - 60]
                        width: parent.width / 60
                        height: parent.height
                        Rectangle {
                            anchors.bottom: parent.bottom
                            color: plot.accent
                            width: Math.max(1, parent.width - 1)
                            height: Math.max(0, Math.min(100, parent.sample || 0)) * parent.height / 100
                        }
                    }
                }
            }
        }
    }
    Plot { title: "CPU"; load: view.cpuLoad; accent: view.cpuAccent }
    Plot { title: "GPU"; load: view.gpuLoad; accent: view.gpuAccent }
    QQC2.Label {
        Layout.fillWidth: true
        text: view.gpuName
        elide: Text.ElideRight
        opacity: 0.75
    }
}
