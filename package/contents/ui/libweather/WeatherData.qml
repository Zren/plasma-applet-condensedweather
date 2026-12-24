// Open-Meteo backend for Condensed Weather.
// SPDX-License-Identifier: GPL-2.0-or-later
import QtQuick
import "OpenMeteo.js" as Meteo

QtObject {
    id: root

    property var configuration: plasmoid ? plasmoid.configuration : null
    readonly property string weatherSource: configuration ? configuration.source : ""
    readonly property var place: Meteo.parseSource(weatherSource)
    readonly property bool needsConfiguring: !place
    readonly property bool hasData: response !== null
    readonly property bool weatherSourceIsEnvcan: false
    readonly property bool dataStartsWithNight: false
    readonly property int updateInterval: configuration ? Math.max(30, Math.min(3600, configuration.updateInterval || 30)) : 30

    property var response: null
    property var request: null
    property var requestFactory: function() { return new XMLHttpRequest() }
    property bool connectingToSource: false
    property bool initialized: false
    property string errorMessage: ""
    readonly property bool stale: hasData && !!errorMessage

    property QtObject displayUnits: DisplayUnits { configuration: root.configuration }

    function cancelRequest() {
        var old = request
        request = null
        timeoutTimer.stop()
        connectingToSource = false
        if (old)
            old.abort()
    }

    function refresh() {
        var selectedPlace = Meteo.parseSource(weatherSource)
        if (!selectedPlace || !initialized)
            return
        cancelRequest()
        var incoming = requestFactory()
        request = incoming
        connectingToSource = true
        // Keep an existing error visible until a successful refresh.
        incoming.onreadystatechange = function() {
            if (incoming.readyState !== XMLHttpRequest.DONE || root.request !== incoming)
                return
            root.request = null
            timeoutTimer.stop()
            root.connectingToSource = false
            if (incoming.status !== 200) {
                root.errorMessage = i18n("Weather update failed. Check your connection and try again.")
                return
            }
            try {
                var next = JSON.parse(incoming.responseText)
                if (!Meteo.validForecast(next))
                    throw new Error("Invalid forecast")
                root.response = next
                root.errorMessage = ""
            } catch (error) {
                root.errorMessage = i18n("Invalid weather response. Try again later.")
            }
        }
        try {
            incoming.open("GET", Meteo.forecastUrl(selectedPlace))
            timeoutTimer.restart()
            incoming.send()
        } catch (error) {
            cancelRequest()
            errorMessage = i18n("Weather update failed. Check your connection and try again.")
        }
    }

    onWeatherSourceChanged: {
        if (!initialized) return
        cancelRequest()
        response = null
        errorMessage = ""
        refresh()
    }

    property Timer timeoutTimer: Timer {
        interval: 30000
        onTriggered: {
            root.cancelRequest()
            root.errorMessage = i18n("Weather request timed out. Try again later.")
        }
    }

    property Timer refreshTimer: Timer {
        interval: root.updateInterval * 60000
        repeat: true
        running: root.initialized && !root.needsConfiguring
        onTriggered: root.refresh()
    }

    Component.onCompleted: {
        initialized = true
        refresh()
    }
    Component.onDestruction: {
        initialized = false
        if (request) {
            request.onreadystatechange = function() {}
            request.abort()
        }
    }

    function conditionLabel(code) {
        switch (Meteo.conditionGroup(code)) {
        case "clear": return i18n("Clear sky")
        case "mainly-clear": return i18n("Mainly clear")
        case "partly-cloudy": return i18n("Partly cloudy")
        case "overcast": return i18n("Overcast")
        case "fog": return i18n("Fog")
        case "light-drizzle": return i18n("Light drizzle")
        case "drizzle": return i18n("Drizzle")
        case "freezing-drizzle": return i18n("Freezing drizzle")
        case "light-rain": return i18n("Light rain")
        case "rain": return i18n("Rain")
        case "heavy-rain": return i18n("Heavy rain")
        case "freezing-rain": return i18n("Freezing rain")
        case "snow": return i18n("Snow")
        case "showers": return i18n("Rain showers")
        case "snow-showers": return i18n("Snow showers")
        case "thunderstorm": return i18n("Thunderstorm")
        case "thunderstorm-hail": return i18n("Thunderstorm with hail")
        default: return i18n("Unknown conditions")
        }
    }

    function dayLabel(value, locale) {
        var parts = value.split("-")
        // Construct a date from calendar fields (not a UTC ISO date).
        var date = new Date(Number(parts[0]), Number(parts[1]) - 1, Number(parts[2]), 12)
        // QLocale numbers Monday as 1 and Sunday as 7; JS Date uses Sunday = 0.
        // Use the active regional locale rather than the generic QDate format.
        return (locale || Qt.locale()).dayName(date.getDay() || 7, Locale.ShortFormat)
    }

    readonly property var current: hasData ? response.current : ({})
    readonly property string currentConditionIconName: Meteo.iconName(current.weather_code, current.is_day !== 0)
    readonly property string currentConditions: hasData ? conditionLabel(current.weather_code) : ""
    readonly property real currentTemp: Meteo.number(current.temperature_2m)
    readonly property string location: place ? place.name : ""
    readonly property string oberservationTimestamp: current.time || ""
    readonly property string localUpdateTime: oberservationTimestamp.replace("T", " ")
    readonly property string todaysForecastLabel: dailyForecastModel.length ? dailyForecastModel[0].forecastLabel : currentConditions
    readonly property var dailyForecastModel: {
        if (!hasData)
            return []
        var daily = response.daily
        var model = []
        for (var i = 0; i < daily.time.length; i++) {
            var code = daily.weather_code[i]
            var condition = conditionLabel(code)
            var probability = Meteo.number(daily.precipitation_probability_max[i])
            model.push({
                dayLabel: dayLabel(daily.time[i]),
                forecastIcon: Meteo.iconName(code, true),
                condition: condition,
                tempHigh: Meteo.number(daily.temperature_2m_max[i]),
                tempLow: Meteo.number(daily.temperature_2m_min[i]),
                popPercent: probability,
                forecastLabel: isFinite(probability) ? i18n("%1 (rain: %2%)", condition, probability) : condition
            })
        }
        return model
    }

    // Four upcoming hourly slots in the selected city's local time.
    readonly property var hourlyForecastModel: {
        if (!hasData)
            return []
        return Meteo.upcomingHours(response, 4).map(function(hour) {
            return {
                time: hour.time,
                timestamp: hour.timestamp,
                temperature: hour.temperature,
                icon: hour.icon,
                probability: hour.probability,
                condition: root.conditionLabel(hour.code)
            }
        })
    }

    function formatTemp(value, rounded, degreesOnly) {
        if (!isFinite(value))
            return ""
        var unit = displayUnits.temperatureUnitId
        var converted = Meteo.temperature(value, unit)
        var formatted = Number(converted).toLocaleString(Qt.locale(), "f", rounded ? 0 : 1)
        return formatted + (degreesOnly && unit !== 6000 ? "°" : " " + Meteo.temperatureSymbol(unit))
    }

    function formatTempShort(value) {
        return formatTemp(value, true, true)
    }

    function formatValue(pair, precision) {
        return Number(pair[0]).toLocaleString(Qt.locale(), "f", precision) + " " + pair[1]
    }

    readonly property var detailsModel: {
        if (!hasData)
            return []
        var model = []
        var apparent = Meteo.number(current.apparent_temperature)
        if (isFinite(apparent))
            model.push({label: i18n("Feels like:"), text: formatTemp(apparent, false, false)})
        var speed = Meteo.number(current.wind_speed_10m)
        if (isFinite(speed)) {
            var index = Meteo.directionIndex(Meteo.number(current.wind_direction_10m))
            var directions = [i18n("N"), i18n("NE"), i18n("E"), i18n("SE"), i18n("S"), i18n("SW"), i18n("W"), i18n("NW")]
            var unit = displayUnits.windSpeedUnitId
            var windText = formatValue(Meteo.wind(speed, unit), unit === 9008 ? 0 : 1)
            if (speed > 0 && index >= 0)
                windText = directions[index] + " " + windText
            model.push({label: i18n("Wind:"), text: windText})
        }
        var visibility = Meteo.currentVisibility(response)
        if (isFinite(visibility))
            model.push({label: i18n("Visibility:"), text: formatValue(Meteo.visibility(visibility, displayUnits.visibilityUnitId), 1)})
        var pressure = Meteo.number(current.surface_pressure)
        if (isFinite(pressure))
            model.push({label: i18n("Surface pressure:"), text: formatValue(Meteo.pressure(pressure, displayUnits.pressureUnitId), displayUnits.pressureUnitId === 5028 ? 2 : 1)})
        var humidity = Meteo.number(current.relative_humidity_2m)
        if (isFinite(humidity))
            model.push({label: i18n("Humidity:"), text: Number(humidity).toLocaleString(Qt.locale(), "f", 0) + "%"})
        return model
    }

    // Open-Meteo forecast endpoint does not provide official weather alerts.
    readonly property var warningsModel: []
    readonly property var watchesModel: []
}
