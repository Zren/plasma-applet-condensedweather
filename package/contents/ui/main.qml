import QtQuick
import QtQuick.Layouts
import org.kde.plasma.core as PlasmaCore
import org.kde.plasma.components as PlasmaComponents3
import org.kde.plasma.plasmoid

import "./libweather" as LibWeather

PlasmoidItem {
	id: widget

	LibWeather.WeatherData {
		id: weatherData
	}

	Plasmoid.icon: weatherData.currentConditionIconName
	toolTipMainText: weatherData.currentConditions || i18n("Weather")
    toolTipSubText: [weatherData.location, weatherData.currentTemp === weatherData.currentTemp
            ? weatherData.formatTemp(weatherData.currentTemp, false, false) : "",
        weatherData.localUpdateTime, weatherData.errorMessage, "Open-Meteo"].filter(function(text) { return !!text }).join(" · ")

	fullRepresentation: Item {
		readonly property bool isDesktopContainment: plasmoid.location == PlasmaCore.Types.Floating
		Plasmoid.backgroundHints: isDesktopContainment && !plasmoid.configuration.showBackground ? PlasmaCore.Types.NoBackground : PlasmaCore.Types.DefaultBackground

		property Item contentItem: weatherData.needsConfiguring ? configureButton : forecastLayout
		Layout.preferredWidth: 400 * Screen.devicePixelRatio
		Layout.preferredHeight: 200 * Screen.devicePixelRatio
		width: Layout.preferredWidth
		height: Layout.preferredHeight

		PlasmaComponents3.Button {
			id: configureButton
			anchors.centerIn: parent
			visible: weatherData.needsConfiguring
			text: i18nd("plasma_applet_org.kde.plasma.weather", "Set location…")
			onClicked: Plasmoid.internalAction("configure").trigger()
			Layout.minimumWidth: implicitWidth
			Layout.minimumHeight: implicitHeight
		}

		ForecastLayout {
			id: forecastLayout
			anchors.fill: parent
			visible: !weatherData.needsConfiguring && weatherData.hasData
        }

        ColumnLayout {
            anchors.centerIn: parent
            width: Math.min(parent.width, 300 * Screen.devicePixelRatio)
            visible: !weatherData.needsConfiguring && !weatherData.hasData
            PlasmaComponents3.BusyIndicator {
                Layout.alignment: Qt.AlignHCenter
                running: weatherData.connectingToSource
                visible: running
            }
            PlasmaComponents3.Label {
                Layout.fillWidth: true
                horizontalAlignment: Text.AlignHCenter
                wrapMode: Text.WordWrap
                text: weatherData.connectingToSource ? i18n("Loading weather…") : weatherData.errorMessage
            }
            PlasmaComponents3.Button {
                Layout.alignment: Qt.AlignHCenter
                visible: !weatherData.connectingToSource
                text: i18n("Refresh")
                onClicked: weatherData.refresh()
            }
        }

	}

	Plasmoid.contextualActions: [
		PlasmaCore.Action {
			text: i18n("Refresh")
			icon.name: "view-refresh"
			onTriggered: weatherData.refresh()
		}
	]

	Component.onCompleted: {
		// Plasmoid.internalAction("configure").trigger()
	}
}
