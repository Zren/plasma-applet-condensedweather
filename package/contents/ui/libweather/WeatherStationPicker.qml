// Version 6
// Based On: https://invent.kde.org/plasma/kdeplasma-addons/-/blame/master/applets/weather/package/contents/ui/config/WeatherStationPicker.qml

/*
 * SPDX-FileCopyrightText: 2022 Chris Holland <zrenfire@gmail.com>
 * SPDX-FileCopyrightText: 2016, 2018 Friedrich W. H. Kossebau <kossebau@kde.org>
 *
 * SPDX-License-Identifier: GPL-2.0-or-later
 */

import QtQuick
import QtQuick.Controls as QQC2
import QtQuick.Layouts
import org.kde.kirigami as Kirigami
import "OpenMeteo.js" as Meteo

ColumnLayout {
    id: root

    property string source: ""
    property var request: null
    property var requestFactory: function() { return new XMLHttpRequest() }
    property bool searching: false
    property bool initialized: false
    property string message: ""
    readonly property var providers: ["openmeteo"]

    function cancelSearch() {
        var old = request
        request = null
        timeoutTimer.stop()
        searching = false
        if (old)
            old.abort()
    }

    function resetSearch() {
        searchDelayTimer.stop()
        cancelSearch()
        source = ""
        locationListView.currentIndex = -1
        locationListModel.clear()
        message = ""
    }

    function searchLocation(searchText) {
        var query = (typeof searchText === "string" ? searchText : searchStringEdit.text).trim()
        resetSearch()
        if (query.length < 2)
            return
        var language = Qt.locale().name.split("_")[0]
        var incoming = requestFactory()
        request = incoming
        searching = true
        incoming.onreadystatechange = function() {
            if (incoming.readyState !== XMLHttpRequest.DONE || root.request !== incoming)
                return
            root.request = null
            timeoutTimer.stop()
            root.searching = false
            if (incoming.status !== 200) {
                root.message = i18n("Location search failed. Check your connection and try again.")
                return
            }
            try {
                var results = Meteo.locations(JSON.parse(incoming.responseText))
                for (var i = 0; i < results.length; i++)
                    locationListModel.append(results[i])
                if (locationListModel.count > 0) {
                    locationListView.currentIndex = 0
                    root.source = locationListModel.get(0).source
                } else {
                    root.message = i18n("No locations found.")
                }
            } catch (error) {
                root.message = i18n("Invalid location response. Try again later.")
            }
        }
        try {
            incoming.open("GET", Meteo.searchUrl(query, language))
            timeoutTimer.restart()
            incoming.send()
        } catch (error) {
            cancelSearch()
            message = i18n("Location search failed. Check your connection and try again.")
        }
    }

    ListModel { id: locationListModel }

    Timer {
        id: searchDelayTimer
        interval: 600
        onTriggered: root.searchLocation()
    }

    Timer {
        id: timeoutTimer
        interval: 20000
        onTriggered: {
            root.cancelSearch()
            root.message = i18n("Location search timed out.")
        }
    }

    RowLayout {
        Layout.fillWidth: true

        Kirigami.SearchField {
            id: searchStringEdit
            Layout.fillWidth: true
            Layout.minimumWidth: implicitWidth
            focus: true
            placeholderText: i18ndc("plasma_applet_org.kde.plasma.weather", "@info:placeholder", "Enter location")
            onTextChanged: {
                if (!root.initialized) return
                root.resetSearch()
                if (text.trim().length >= 2)
                    searchDelayTimer.restart()
            }
            Keys.onUpPressed: {
                if (locationListView.currentIndex > 0)
                    locationListView.currentIndex--
            }
            Keys.onDownPressed: {
                if (locationListView.currentIndex < locationListModel.count - 1)
                    locationListView.currentIndex++
            }
        }
        QQC2.Button {
            text: i18n("Search")
            icon.name: "search"
            enabled: searchStringEdit.text.trim().length >= 2 && !root.searching
            onClicked: root.searchLocation()
        }
    }

    QQC2.ScrollView {
        Layout.fillWidth: true
        Layout.fillHeight: true
        ListView {
            id: locationListView
            model: locationListModel
            clip: true
            focus: true
            activeFocusOnTab: true
            keyNavigationEnabled: true
            currentIndex: -1

            onCurrentIndexChanged: {
                root.source = currentIndex >= 0 && currentIndex < locationListModel.count
                      ? locationListModel.get(currentIndex).source : ""
            }

            delegate: QQC2.ItemDelegate {
                width: locationListView.width
                text: model.display
                highlighted: ListView.isCurrentItem
                onClicked: {
                    locationListView.forceActiveFocus()
                    locationListView.currentIndex = index
                }
            }

            QQC2.Label {
                anchors.fill: parent
                anchors.margins: Kirigami.Units.smallSpacing
                horizontalAlignment: Text.AlignHCenter
                verticalAlignment: Text.AlignVCenter
                wrapMode: Text.WordWrap
                text: root.message
                visible: !!text && !root.searching
            }
            QQC2.BusyIndicator {
                anchors.centerIn: parent
                running: root.searching
                visible: running
            }
        }
    }

    QQC2.Label {
        Layout.fillWidth: true
        text: '<a href="https://www.geonames.org/">GeoNames</a> / <a href="https://open-meteo.com/">Open-Meteo</a>'
        onLinkActivated: Qt.openUrlExternally(link)
        horizontalAlignment: Text.AlignHCenter
    }

    Component.onCompleted: {
        initialized = true
        searchStringEdit.forceActiveFocus()
    }
    Component.onDestruction: {
        if (request) {
            request.onreadystatechange = function() {}
            request.abort()
        }
    }
}
