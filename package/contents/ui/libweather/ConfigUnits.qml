// SPDX-License-Identifier: GPL-2.0-or-later
import QtQuick
import QtQuick.Controls as QQC2
import org.kde.kirigami as Kirigami
import org.kde.kcmutils as KCM

KCM.SimpleKCM {
    id: root
    property var configuration: plasmoid ? plasmoid.configuration : null

    Kirigami.FormLayout {
        ConfigUnitComboBox {
            configuration: root.configuration
            Kirigami.FormData.label: i18ndc("plasma_applet_org.kde.plasma.weather", "@label:listbox", "Temperature:")
            configKey: "temperatureUnitId"
            model: [
                {text: i18n("System default"), unitId: 0},
                {text: i18n("Celsius (°C)"), unitId: 6001},
                {text: i18n("Fahrenheit (°F)"), unitId: 6002},
                {text: i18n("Kelvin (K)"), unitId: 6000}
            ]
        }
        ConfigUnitComboBox {
            configuration: root.configuration
            Kirigami.FormData.label: i18ndc("plasma_applet_org.kde.plasma.weather", "@label:listbox", "Pressure:")
            configKey: "pressureUnitId"
            model: [
                {text: i18n("System default"), unitId: 0},
                {text: "hPa", unitId: 5008},
                {text: "kPa", unitId: 5007},
                {text: "mbar", unitId: 5022},
                {text: "inHg", unitId: 5028}
            ]
        }
        ConfigUnitComboBox {
            configuration: root.configuration
            Kirigami.FormData.label: i18ndc("plasma_applet_org.kde.plasma.weather", "@label:listbox", "Wind speed:")
            configKey: "windSpeedUnitId"
            model: [
                {text: i18n("System default"), unitId: 0},
                {text: "m/s", unitId: 9000},
                {text: "km/h", unitId: 9001},
                {text: "mph", unitId: 9002},
                {text: i18n("Knots (kn)"), unitId: 9005},
                {text: "Beaufort", unitId: 9008}
            ]
        }
        ConfigUnitComboBox {
            configuration: root.configuration
            Kirigami.FormData.label: i18ndc("plasma_applet_org.kde.plasma.weather", "@label:listbox", "Visibility:")
            configKey: "visibilityUnitId"
            model: [
                {text: i18n("System default"), unitId: 0},
                {text: "km", unitId: 2007},
                {text: "mi", unitId: 2024}
            ]
        }
    }
}
