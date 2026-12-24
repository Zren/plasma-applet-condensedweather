// SPDX-License-Identifier: GPL-2.0-or-later
.pragma library

function number(value) {
    return typeof value === "number" && isFinite(value) ? value : NaN
}

function validCoordinates(lat, lon) {
    return isFinite(lat) && isFinite(lon) && Math.abs(lat) <= 90 && Math.abs(lon) <= 180
}

function parseSource(source) {
    if (typeof source !== "string")
        return null
    var parts = source.split("|")
    if (parts.length !== 5 || parts[0] !== "openmeteo" || parts[1] !== "weather"
            || !parts[2].trim() || !parts[3].trim() || !parts[4].trim())
        return null
    var lat = Number(parts[3]), lon = Number(parts[4])
    return validCoordinates(lat, lon) ? { name: parts[2], latitude: lat, longitude: lon } : null
}

function searchUrl(query, language) {
    return "https://geocoding-api.open-meteo.com/v1/search?name=" + encodeURIComponent(query)
        + "&count=15&language=" + encodeURIComponent(language) + "&format=json"
}

function locations(response) {
    if (!response || response.error)
        throw new Error("Invalid geocoding response")
    if (response.results === undefined)
        return []
    if (!Array.isArray(response.results))
        throw new Error("Invalid geocoding results")
    var result = [], seen = {}
    response.results.forEach(function(place) {
        if (!place || !place.name || !validCoordinates(number(place.latitude), number(place.longitude)))
            return
        var fields = [place.name, place.admin1, place.country || place.country_code]
            .filter(function(field, index, all) { return !!field && all.indexOf(field) === index })
        var label = fields.join(", ").replace(/\|/g, " ")
        var source = ["openmeteo", "weather", label, place.latitude, place.longitude].join("|")
        if (!seen[source]) {
            seen[source] = true
            result.push({ display: label, source: source })
        }
    })
    return result
}

function forecastUrl(place) {
    return "https://api.open-meteo.com/v1/forecast?latitude=" + encodeURIComponent(place.latitude)
        + "&longitude=" + encodeURIComponent(place.longitude)
        + "&current=temperature_2m,relative_humidity_2m,apparent_temperature,is_day,weather_code,surface_pressure,wind_speed_10m,wind_direction_10m"
        + "&daily=weather_code,temperature_2m_max,temperature_2m_min,precipitation_probability_max"
        + "&hourly=visibility,temperature_2m,weather_code,precipitation_probability,is_day&temperature_unit=celsius&wind_speed_unit=kmh&timezone=auto&forecast_days=14"
}

function validForecast(response) {
    if (!response || response.error || !response.current || !response.daily
            || !isFinite(number(response.current.temperature_2m))
            || typeof response.current.time !== "string")
        return false
    var daily = response.daily
    return Array.isArray(daily.time) && daily.time.length > 0
        && daily.time.every(function(day) { return typeof day === "string" && /^\d{4}-\d{2}-\d{2}$/.test(day) })
        && Array.isArray(daily.weather_code) && Array.isArray(daily.temperature_2m_max)
        && Array.isArray(daily.temperature_2m_min) && Array.isArray(daily.precipitation_probability_max)
        && [daily.weather_code, daily.temperature_2m_max, daily.temperature_2m_min,
            daily.precipitation_probability_max].every(function(values) { return values.length === daily.time.length })
}

function conditionGroup(code) {
    switch (code) {
    case 0: return "clear"
    case 1: return "mainly-clear"
    case 2: return "partly-cloudy"
    case 3: return "overcast"
    case 45: case 48: return "fog"
    case 51: return "light-drizzle"
    case 53: case 55: return "drizzle"
    case 56: case 57: return "freezing-drizzle"
    case 61: return "light-rain"
    case 63: return "rain"
    case 65: return "heavy-rain"
    case 66: case 67: return "freezing-rain"
    case 71: case 73: case 75: case 77: return "snow"
    case 80: case 81: case 82: return "showers"
    case 85: case 86: return "snow-showers"
    case 95: return "thunderstorm"
    case 96: case 99: return "thunderstorm-hail"
    default: return "unknown"
    }
}

function iconName(code, isDay) {
    switch (conditionGroup(code)) {
    case "clear": return isDay === false ? "weather-clear-night" : "weather-clear"
    case "mainly-clear": case "partly-cloudy":
        return isDay === false ? "weather-few-clouds-night" : "weather-few-clouds"
    case "overcast": return "weather-overcast"
    case "fog": return "weather-fog"
    case "light-drizzle": case "drizzle": case "light-rain": return "weather-showers-scattered"
    case "rain": case "heavy-rain": case "showers": return "weather-showers"
    case "freezing-drizzle": case "freezing-rain": return "weather-freezing-rain"
    case "snow": case "snow-showers": return "weather-snow"
    case "thunderstorm": case "thunderstorm-hail": return "weather-storm"
    default: return "weather-none-available"
    }
}

function temperature(celsius, unit) {
    switch (unit) {
    case 6000: return celsius + 273.15
    case 6002: return celsius * 9 / 5 + 32
    default: return celsius
    }
}

function temperatureSymbol(unit) {
    switch (unit) {
    case 6000: return "K"
    case 6002: return "°F"
    default: return "°C"
    }
}

function wind(kmh, unit) {
    switch (unit) {
    case 9000: return [kmh / 3.6, "m/s"]
    case 9002: return [kmh / 1.609344, "mph"]
    case 9005: return [kmh / 1.852, "kn"]
    case 9008:
        var thresholds = [0.5, 5.5, 11.5, 19.5, 28.5, 38.5, 49.5, 61.5, 74.5, 88.5, 102.5, 117.5]
        var scale = 0
        while (scale < thresholds.length && kmh >= thresholds[scale])
            scale++
        return [scale, "Bft"]
    default: return [kmh, "km/h"]
    }
}

function pressure(hpa, unit) {
    switch (unit) {
    case 5007: return [hpa / 10, "kPa"]
    case 5022: return [hpa, "mbar"]
    case 5028: return [hpa / 33.8638866667, "inHg"]
    default: return [hpa, "hPa"]
    }
}

function visibility(meters, unit) {
    return unit === 2024 ? [meters / 1609.344, "mi"] : [meters / 1000, "km"]
}

function currentVisibility(response) {
    var hourly = response.hourly
    if (!hourly || !Array.isArray(hourly.time) || !Array.isArray(hourly.visibility))
        return NaN
    // Use visibility from the hour containing the current model timestamp.
    var hour = response.current.time.slice(0, 13)
    for (var i = 0; i < hourly.time.length; i++)
        if (typeof hourly.time[i] === "string" && hourly.time[i].slice(0, 13) === hour)
            return number(hourly.visibility[i])
    return NaN
}

// Return only upcoming local forecast hours, never the already elapsed hour.
function upcomingHours(response, limit) {
    var hourly = response && response.hourly
    var current = response && response.current
    var result = []
    if (!hourly || !current || typeof current.time !== "string"
            || !Array.isArray(hourly.time) || !Array.isArray(hourly.temperature_2m)
            || !Array.isArray(hourly.weather_code))
        return result
    var timestampPattern = /^\d{4}-\d{2}-\d{2}T\d{2}:\d{2}$/
    if (!timestampPattern.test(current.time))
        return result

    var previous = ""
    for (var i = 0; i < hourly.time.length && result.length < limit; i++) {
        var timestamp = hourly.time[i]
        if (typeof timestamp !== "string" || !timestampPattern.test(timestamp)
                || timestamp <= current.time || timestamp <= previous)
            continue
        previous = timestamp

        var temp = number(hourly.temperature_2m[i])
        var code = number(hourly.weather_code[i])
        var probability = Array.isArray(hourly.precipitation_probability)
            ? number(hourly.precipitation_probability[i]) : NaN
        if (probability < 0 || probability > 100)
            probability = NaN
        var day = Array.isArray(hourly.is_day) ? hourly.is_day[i] : undefined

        result.push({
            time: timestamp.slice(11, 16),
            timestamp: timestamp,
            temperature: temp,
            code: code,
            probability: probability,
            icon: iconName(code, day === 0 ? false : true)
        })
    }
    return result
}

function directionIndex(degrees) {
    return isFinite(degrees) ? Math.round(((degrees % 360 + 360) % 360) / 45) % 8 : -1
}
