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
    property var requests: []
    function i18n(text) { for(var i=1;i<arguments.length;i++) text=text.replace("%"+i,arguments[i]); return text }
    function i18ndc(domain,context,text) { for(var i=3;i<arguments.length;i++) text=text.replace("%"+(i-2),arguments[i]); return text }
    function mockRequest() {
        var req = {
            readyState: 0, status: 0, responseText: "", aborted: false, url: "",
            open: function(verb,url) { this.url=url },
            send: function() {},
            abort: function() { this.aborted=true },
            complete: function(status,response) {
                this.readyState=4; this.status=status; this.responseText=JSON.stringify(response);
                this.onreadystatechange()
            }
        }
        requests.push(req)
        return req
    }
    Weather.WeatherData { id: weather; requestFactory: harness.mockRequest }
    Weather.WeatherStationPicker { id: picker; width: 400; height: 300; requestFactory: harness.mockRequest }
    function check(condition, description) { if (!condition) throw new Error(description) }
    Timer { interval: 10; running: true; onTriggered: {
        picker.searchLocation("Curitiba")
        check(picker.searching && requests.length===1, "geocoding pending")
        check(requests[0].url.includes("name=Curitiba"), "geocoding query")
        picker.searchLocation("Curitiba, Brasil")
        check(requests[0].aborted && requests.length===2, "obsolete search cancellation")
        requests[0].complete(200,{results:[{name:"Wrong",latitude:0,longitude:0}]})
        check(picker.source==="", "obsolete results ignored")
        requests[1].complete(200,{results:[{name:"Curitiba",admin1:"Paraná",country:"Brasil",latitude:-25.42778,longitude:-49.27306}]})
        check(picker.source.includes("Curitiba, Paraná, Brasil") && !picker.searching, "geocoding success")
        plasmoid.configuration.source=picker.source
        check(requests.length===3 && weather.connectingToSource, "forecast pending")
        var data={current:{time:"2026-12-24T16:00",temperature_2m:31,weather_code:51,is_day:1},
            daily:{time:["2026-12-24"],weather_code:[51],temperature_2m_max:[33.1],
            temperature_2m_min:[22.2],precipitation_probability_max:[69]}}
        requests[2].complete(200,data)
        check(weather.hasData && weather.currentTemp===31 && !weather.connectingToSource, "forecast loaded")
        weather.refresh()
        requests[3].complete(503,{})
        check(weather.stale && weather.currentTemp===31, "stale forecast retained")
        weather.refresh()
        plasmoid.configuration.source="openmeteo|weather|Other|0|0"
        check(requests[4].aborted && !weather.hasData && requests.length===6, "old location discarded")
        requests[4].complete(200,data)
        check(!weather.hasData, "obsolete forecast ignored")
        requests[5].complete(200,{error:true})
        check(!weather.hasData && !!weather.errorMessage, "invalid response surfaced")
        weather.refresh()
        requests[6].complete(200,data)
        check(weather.hasData && !weather.errorMessage, "recovered")
        console.log("QML NETWORK TEST PASS")
    }
    }
}
