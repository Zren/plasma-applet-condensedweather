import QtQuick
import "../package/contents/ui/libweather" as Weather
Item {
    id: harness
    property QtObject plasmoid: QtObject {
        property QtObject configuration: QtObject {
            property string source: ""
            property int updateInterval: 30
            property int temperatureUnitId: 6001
            property int windSpeedUnitId: 9001
            property int pressureUnitId: 5008
            property int visibilityUnitId: 2007
        }
    }
    function i18n(text) {
        for (var i=1; i<arguments.length; i++)
            text=text.replace("%"+i, arguments[i])
        return text
    }
    Weather.WeatherData { id: weather }
    Weather.ConfigUnitComboBox { id: combo; configuration: plasmoid.configuration; configKey: "temperatureUnitId"; model: [{text:"Celsius",unitId:6001},{text:"Fahrenheit",unitId:6002}] }
    function check(condition, description) {
        if (!condition) throw new Error(description)
    }
    Component.onCompleted: {
        check(weather.needsConfiguring && !weather.hasData, "initially no location");
        weather.initialized = false
        plasmoid.configuration.source = "openmeteo|weather|Curitiba, Paraná, Brasil|-25.42778|-49.27306"
        check(!weather.needsConfiguring, "coordinate selection")
        weather.response = {
          current:{time:"2026-12-24T16:00",temperature_2m:31,relative_humidity_2m:48,apparent_temperature:33.9,
            weather_code:51,is_day:1,surface_pressure:913.7,wind_speed_10m:2.2,wind_direction_10m:204},
          daily:{time:["2026-12-24","2026-12-25"],weather_code:[51,95],temperature_2m_max:[33.1,34.6],
            temperature_2m_min:[22.2,22.3],precipitation_probability_max:[69,53]},
          hourly:{time:["2026-12-24T16:00","2026-12-24T17:00","2026-12-24T18:00","2026-12-24T19:00","2026-12-24T20:00"],
            visibility:[10000,9000,8000,7000,6000], temperature_2m:[31,29,28,26,24],
            weather_code:[51,2,1,0,2], precipitation_probability:[60,30,20,0,null], is_day:[1,1,1,0,0]}
        }
        check(weather.hasData, "data")
        check(weather.currentTemp === 31, "temperature")
        check(weather.detailsModel.length === 5, "details")
        check(weather.dailyForecastModel.length === 2, "daily")
        check(weather.hourlyForecastModel.length === 4, "hourly")
        check(weather.hourlyForecastModel[0].time === "17:00", "first upcoming hour")
        check(weather.hourlyForecastModel[2].icon === "weather-clear-night", "night icon")
        check(weather.hourlyForecastModel[2].probability === 0, "zero precip probability")
        check(isNaN(weather.hourlyForecastModel[3].probability), "missing precip probability")
        check(weather.dayLabel("2026-12-24", Qt.locale("pt_BR")).toLowerCase().indexOf("qui") === 0, "Brazilian weekday")
        check(weather.dayLabel("2026-12-27", Qt.locale("pt_BR")).toLowerCase().indexOf("dom") === 0, "Brazilian Sunday")
        check(weather.dailyForecastModel[0].forecastLabel.includes("69"), "probability")
        check(weather.formatTempShort(31) === "31°", "Celsius")
        check(combo.currentIndex === 0, "unit selection")
        plasmoid.configuration.temperatureUnitId = 6002
        check(weather.formatTempShort(31) === "88°", "Fahrenheit")
        check(combo.currentIndex === 1, "unit selection binding")
        weather.errorMessage = "test failure"
        check(weather.stale && weather.hasData, "stale data")
        console.log("QML WEATHER TEST PASS")
    }
}
