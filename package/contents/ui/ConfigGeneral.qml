import QtQuick
import QtQuick.Controls as QQC2
import QtQuick.Layouts
import org.kde.kirigami as Kirigami
import org.kde.kcmutils as KCM
import org.kde.kquickcontrols as KQControls
import "Meter.js" as Meter

KCM.SimpleKCM {
    id: page
    property string cfg_gpuId
    property string cfg_cpuColor
    property string cfg_gpuColor
    property alias cfg_fontScale: scaleSpin.value
    property alias cfg_showBars: bars.checked
    property int cfg_historySeconds
    property alias cfg_showThermals: thermals.checked

    GpuModel { id: cards }
    readonly property var choices: Meter.gpuChoices(cards.devices, cfg_gpuId,
        i18n("Automatic (first available)"), i18n("Unavailable"))

    Kirigami.FormLayout {
        QQC2.ComboBox {
            Kirigami.FormData.label: i18n("GPU:")
            Layout.maximumWidth: Kirigami.Units.gridUnit * 20
            model: page.choices
            textRole: "label"
            currentIndex: page.choices.findIndex(d => d.id === page.cfg_gpuId)
            onActivated: index => page.cfg_gpuId = page.choices[index].id
        }
        QQC2.ComboBox {
            Kirigami.FormData.label: i18n("History:")
            readonly property var durations: [30, 60, 120, 300]
            model: [i18n("30 seconds"), i18n("1 minute"), i18n("2 minutes"), i18n("5 minutes")]
            currentIndex: durations.indexOf(page.cfg_historySeconds)
            onActivated: index => page.cfg_historySeconds = durations[index]
        }
        QQC2.CheckBox {
            id: thermals
            Kirigami.FormData.label: i18n("Tooltip:")
            text: i18n("Show temperatures and GPU power")
        }

        Item { Kirigami.FormData.isSection: true }
        KQControls.ColorButton {
            Kirigami.FormData.label: i18n("CPU color:")
            color: page.cfg_cpuColor
            onAccepted: c => page.cfg_cpuColor = c.toString()
        }
        KQControls.ColorButton {
            Kirigami.FormData.label: i18n("GPU color:")
            color: page.cfg_gpuColor
            onAccepted: c => page.cfg_gpuColor = c.toString()
        }
        RowLayout {
            Kirigami.FormData.label: i18n("Panel font scale:")
            QQC2.SpinBox {
                id: scaleSpin
                from: 75
                to: 150
                stepSize: 5
            }
            QQC2.Label { text: "%" }
        }
        QQC2.CheckBox {
            id: bars
            text: i18n("Show usage bars in the panel")
        }
    }
}
