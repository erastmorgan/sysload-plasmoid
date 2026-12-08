/*
    SPDX-FileCopyrightText: 2026 erastmorgan
    SPDX-License-Identifier: MIT

    One compact panel line: CPU % · RAM used/total % · Swap used/total % · Disk used/total %.
    Data comes from ksystemstats (same source as Plasma's System Monitor widgets), no polling
    of external commands. Values turn orange/red above the warn/crit thresholds.
*/
import QtQuick
import QtQuick.Layouts
import org.kde.plasma.plasmoid
import org.kde.plasma.core as PlasmaCore
import org.kde.plasma.components as PC3
import org.kde.kirigami as Kirigami
import org.kde.ksysguard.sensors as Sensors

PlasmoidItem {
    id: root

    readonly property int interval: Plasmoid.configuration.intervalMs
    readonly property string disk: Plasmoid.configuration.diskSensor

    component S: Sensors.Sensor { updateRateLimit: root.interval }
    S { id: cpu;      sensorId: "cpu/all/usage" }
    S { id: ramUsed;  sensorId: "memory/physical/used" }
    S { id: ramTotal; sensorId: "memory/physical/total" }
    S { id: swUsed;   sensorId: "memory/swap/used" }
    S { id: swTotal;  sensorId: "memory/swap/total" }
    S { id: dUsed;    sensorId: root.disk + "/used" }
    S { id: dTotal;   sensorId: root.disk + "/total" }

    function gib(b) { const g = (b || 0) / 1073741824; return g < 10 ? g.toFixed(1) : g.toFixed(0) }
    function pct(u, t) { return t > 0 ? Math.round(100 * u / t) : 0 }
    function level(p, warn, crit) { return p >= crit ? 2 : p >= warn ? 1 : 0 }

    readonly property int cpuP: Math.round(cpu.value || 0)
    readonly property int ramP: pct(ramUsed.value, ramTotal.value)
    readonly property int swP:  pct(swUsed.value, swTotal.value)
    readonly property int dP:   pct(dUsed.value, dTotal.value)

    preferredRepresentation: compactRepresentation
    Plasmoid.backgroundHints: PlasmaCore.Types.NoBackground | PlasmaCore.Types.ConfigurableBackground

    toolTipMainText: i18n("Нагрузка системы")
    toolTipSubText: "CPU: " + cpuP + "%\n"
        + "RAM: " + gib(ramUsed.value) + " / " + gib(ramTotal.value) + " GiB (" + ramP + "%)\n"
        + "Swap: " + gib(swUsed.value) + " / " + gib(swTotal.value) + " GiB (" + swP + "%)\n"
        + Plasmoid.configuration.diskLabel + ": " + gib(dUsed.value) + " / " + gib(dTotal.value) + " GiB (" + dP + "%)"

    component Item_: RowLayout {
        id: it
        property string label
        property string value      // e.g. "27/47G"
        property int percent
        property int lvl
        property string widest     // template that fixes width, so the panel doesn't jitter
        spacing: Kirigami.Units.smallSpacing / 2
        PC3.Label {
            text: it.label
            opacity: 0.7
            font: Kirigami.Theme.smallFont
            Layout.alignment: Qt.AlignVCenter
        }
        PC3.Label {
            id: v
            text: it.value + (it.value ? " " : "") + it.percent + "%"
            font.features: { "tnum": 1 }
            color: it.lvl === 2 ? Kirigami.Theme.negativeTextColor
                 : it.lvl === 1 ? Kirigami.Theme.neutralTextColor : Kirigami.Theme.textColor
            horizontalAlignment: Text.AlignRight
            Layout.minimumWidth: tm.advanceWidth
            Layout.alignment: Qt.AlignVCenter
            TextMetrics { id: tm; font: v.font; text: it.widest }
        }
    }

    component Sep: PC3.Label { text: "•"; opacity: 0.85; leftPadding: 2; rightPadding: 2; Layout.alignment: Qt.AlignVCenter }

    compactRepresentation: MouseArea {
        Layout.minimumWidth: row.implicitWidth
        Layout.preferredWidth: row.implicitWidth
        Layout.fillHeight: true
        onClicked: root.expanded = !root.expanded
        hoverEnabled: true

        RowLayout {
            id: row
            anchors.centerIn: parent
            spacing: Kirigami.Units.smallSpacing
            Item_ { label: "CPU";  percent: root.cpuP; lvl: root.level(root.cpuP, 70, 90); widest: "100%" }
            Sep {}
            Item_ { label: "RAM";  value: root.gib(ramUsed.value) + "/" + root.gib(ramTotal.value) + "G"
                    percent: root.ramP; lvl: root.level(root.ramP, 80, 92); widest: "88/88G 100%" }
            Sep {}
            Item_ { label: "Swap"; value: root.gib(swUsed.value) + "/" + root.gib(swTotal.value) + "G"
                    percent: root.swP; lvl: root.level(root.swP, 50, 80); widest: "8.8/88G 100%" }
            Sep {}
            Item_ { label: Plasmoid.configuration.diskLabel
                    value: root.gib(dUsed.value) + "/" + root.gib(dTotal.value) + "G"
                    percent: root.dP; lvl: root.level(root.dP, 85, 93); widest: "888/888G 100%" }
        }
    }

    fullRepresentation: ColumnLayout {
        Layout.minimumWidth: Kirigami.Units.gridUnit * 14
        PC3.Label { text: root.toolTipSubText; font.features: { "tnum": 1 } }
    }
}
