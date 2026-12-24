// Version 2

import QtQuick

QtObject {
	id: displayUnits
	property var configuration: plasmoid ? plasmoid.configuration : null

	// https://doc.qt.io/qt-5/qml-qtqml-locale.html#measurementSystem-prop
	readonly property bool localeUsesMetric: Qt.locale().measurementSystem == Locale.MetricSystem

	//---
	readonly property int locale_temperatureUnitId: {
		if (localeUsesMetric) {
			return 6001 // Celsius
		} else {
			return 6002 // Fahrenheit
		}
	}
	readonly property int locale_windSpeedUnitId: {
		if (localeUsesMetric) {
			return 9000 // MeterPerSecond
		} else {
			return 9002 // MilePerHour
		}
	}
	readonly property int locale_pressureUnitId: {
		if (localeUsesMetric) {
			return 5008 // Hectopascal
		} else {
			return 5028 // InchesOfMercury
		}
	}
	readonly property int locale_visibilityUnitId: {
		if (localeUsesMetric) {
			return 2007 // Kilometer
		} else {
			return 2024 // Mile
		}
	}

	//---
	readonly property int temperatureUnitId: {
		if (!configuration || configuration.temperatureUnitId === 0) { // Use locale default
			return locale_temperatureUnitId
		} else {
			return configuration.temperatureUnitId
		}
	}
	readonly property int windSpeedUnitId: {
		if (!configuration || configuration.windSpeedUnitId === 0) { // Use locale default
			return locale_windSpeedUnitId
		} else {
			return configuration.windSpeedUnitId
		}
	}
	readonly property int pressureUnitId: {
		if (!configuration || configuration.pressureUnitId === 0) { // Use locale default
			return locale_pressureUnitId
		} else {
			return configuration.pressureUnitId
		}
	}
	readonly property int visibilityUnitId: {
		if (!configuration || configuration.visibilityUnitId === 0) { // Use locale default
			return locale_visibilityUnitId
		} else {
			return configuration.visibilityUnitId
		}
	}

	//---
	function setDisplayUnit(key, nextValue) {
		// console.log('setDisplayUnit', key, nextValue)
		var localeUnitId = displayUnits['locale_' + key + 'UnitId']
		if (!configuration) return
		var configUnitId = configuration[key + 'UnitId']
		// console.log('\t', 'localeUnitId', localeUnitId)
		// console.log('\t', 'configUnitId', configUnitId)

		if (localeUnitId === nextValue) {
			if (configUnitId != 0) {
				// console.log('\t\t', 'config', key + 'UnitId', 0)
				configuration[key + 'UnitId'] = 0
			}
		} else if (configUnitId === nextValue) {
			return
		} else { // configUnitId !== nextValue
			// console.log('\t\t', 'config', key + 'UnitId', nextValue)
			configuration[key + 'UnitId'] = nextValue
		}
	}
	function setTemperatureUnitId(nextValue) {
		setDisplayUnit('temperature', nextValue)
	}
	function setWindSpeedUnitId(nextValue) {
		setDisplayUnit('windSpeed', nextValue)
	}
	function setPressureUnitId(nextValue) {
		setDisplayUnit('pressure', nextValue)
	}
	function setVisibilityUnitId(nextValue) {
		setDisplayUnit('visibility', nextValue)
	}
}
