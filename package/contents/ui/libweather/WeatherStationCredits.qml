// SPDX-License-Identifier: GPL-2.0-or-later
import QtQuick
import QtQuick.Controls as QQC2
import QtQuick.Layouts

QQC2.Label {
    Layout.fillWidth: true
    wrapMode: Text.WordWrap
    textFormat: Text.RichText
    text: i18n("Weather data adapted from %1; location data from %2. %3.",
               '<a href="https://open-meteo.com/">Open-Meteo</a>',
               '<a href="https://www.geonames.org/">GeoNames</a>',
               '<a href="https://creativecommons.org/licenses/by/4.0/">CC BY 4.0</a>')
    onLinkActivated: Qt.openUrlExternally(link)
}
