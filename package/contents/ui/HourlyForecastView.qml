// SPDX-License-Identifier: GPL-2.0-or-later
// Compact hourly forecast integrated into the existing Condensed Weather details pane.
import QtQuick
import QtQuick.Layouts
import org.kde.kirigami as Kirigami
import org.kde.plasma.core as PlasmaCore

ColumnLayout {
    id: hourlyView
    property var model: []
    property int fontSize: 12 * Screen.devicePixelRatio
    spacing: Kirigami.Units.smallSpacing

    WLabel {
        Layout.fillWidth: true
        horizontalAlignment: Text.AlignHCenter
        text: i18n("Next hours")
        font.pixelSize: hourlyView.fontSize
        opacity: forecastLayout.fadedOpacity
    }

    RowLayout {
        Layout.fillWidth: true
        spacing: Kirigami.Units.smallSpacing
        Repeater {
            model: hourlyView.model
            delegate: Item {
                id: slot
                required property var modelData
                Layout.fillWidth: true
                Layout.alignment: Qt.AlignTop
                implicitWidth: slotLayout.implicitWidth
                implicitHeight: slotLayout.implicitHeight

                ColumnLayout {
                    id: slotLayout
                    anchors.fill: parent
                    spacing: Kirigami.Units.smallSpacing

                    WLabel {
                        Layout.alignment: Qt.AlignHCenter
                        text: slot.modelData.time
                        font.pixelSize: hourlyView.fontSize
                        opacity: forecastLayout.fadedOpacity
                    }

                    Kirigami.Icon {
                        Layout.alignment: Qt.AlignHCenter
                        Layout.preferredWidth: Math.max(32 * Screen.devicePixelRatio, hourlyView.fontSize * 2.5)
                        Layout.preferredHeight: Layout.preferredWidth
                        source: slot.modelData.icon
                        roundToIconSize: false
                    }

                    WLabel {
                        Layout.alignment: Qt.AlignHCenter
                        text: isFinite(slot.modelData.temperature)
                              ? weatherData.formatTempShort(slot.modelData.temperature) : "—"
                        font.pixelSize: hourlyView.fontSize
                    }

                    WLabel {
                        Layout.alignment: Qt.AlignHCenter
                        text: isFinite(slot.modelData.probability)
                              ? slot.modelData.probability + "%" : "—"
                        font.pixelSize: hourlyView.fontSize
                        opacity: forecastLayout.fadedOpacity
                    }
                }

                PlasmaCore.ToolTipArea {
                    anchors.fill: parent
                    mainText: slot.modelData.condition + " · " + slot.modelData.timestamp.replace("T", " ")
                }
            }
        }
    }

    WLabel {
        Layout.fillWidth: true
        horizontalAlignment: Text.AlignHCenter
        text: i18n("Precipitation probability")
        font.pixelSize: hourlyView.fontSize
        opacity: forecastLayout.fadedOpacity
    }
}
