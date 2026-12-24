import QtQuick
import QtQuick.Layouts
import "../package/contents/ui" as UI
Item {
    id: forecastLayout
    width: 300; height: 414
    property color textColor: "white"
    property color outlineColor: "black"
    property bool showOutline: false
    property string fontFamily: "Sans Serif"
    property var fontBold: Font.Normal
    property real fadedOpacity: 0.7
    property QtObject plasmoid: QtObject {
        property QtObject configuration: QtObject {
            property int detailsFontSize: 12
            property bool showWarnings: true
            property bool showHourlyForecast: true
        }
    }
    function i18n(text) { for(var i=1;i<arguments.length;i++) text=text.replace("%"+i,arguments[i]); return text }
    QtObject {
        id: weatherData
        property string localUpdateTime: "2026-12-24 16:30"
        property bool stale: false
        property string location: "Curitiba, Paraná, Brasil"
        property var warningsModel: []
        property var watchesModel: []
        property var hourlyForecastModel: [
            {time:"17:00",timestamp:"2026-12-24T17:00",icon:"weather-showers",temperature:30,probability:60,condition:"Rain"},
            {time:"18:00",timestamp:"2026-12-24T18:00",icon:"weather-few-clouds",temperature:28,probability:20,condition:"Partly cloudy"},
            {time:"19:00",timestamp:"2026-12-24T19:00",icon:"weather-clear-night",temperature:26,probability:0,condition:"Clear"},
            {time:"20:00",timestamp:"2026-12-24T20:00",icon:"weather-storm",temperature:24,probability:NaN,condition:"Thunderstorm"}
        ]
        function formatTempShort(value) {return Math.round(value)+"°"}
    }
    UI.DetailsView {
        id: details
        width: parent.width
        model: [{label:"Sensação térmica:",text:"33,9 °C"},{label:"Vento:",text:"E 0,4 m/s"},{label:"Visibilidade:",text:"46,7 km"},{label:"Pressão local:",text:"913,4 hPa"},{label:"Umidade:",text:"48%"}]
        height: parent.height
    }
    function check(condition, description) { if (!condition) throw new Error(description) }
    Timer { interval: 80; running: true; onTriggered: {
        var hourly = null
        for(var i=0; i<details.children.length; i++) if(details.children[i].model === weatherData.hourlyForecastModel) hourly=details.children[i]
        check(hourly !== null, "hourly view exists")
        check(hourly.visible, "hourly view visible in target size")
        check(hourly.implicitWidth <= 300, "hourly width fits panel")
        check(details.implicitHeight <= 414, "details fit widget height")
        check(hourly.y + hourly.height <= 414, "hourly stays inside widget")
        console.log("DETAILS layout",details.implicitWidth,details.implicitHeight,"hourly",hourly.x,hourly.y,hourly.width,hourly.height)
        var row = hourly.children[1]
        var cells = row.children.filter(function(child) { return child.modelData !== undefined })
        check(cells.length === 4, "four visible hourly columns")
        for (var j=0;j<cells.length;j++) {
            check(cells[j].width > 0 && cells[j].height > 0, "visible hourly cell")
            check(cells[j].x >= 0 && cells[j].x + cells[j].width <= row.width + 1, "cell fits row")
            if(j>0) check(cells[j].x >= cells[j-1].x + cells[j-1].width - 1, "no column overlap")
        }
        forecastLayout.height=300
        check(!hourly.visible, "hourly hides when height too small")
        forecastLayout.height=414
        check(hourly.visible, "hourly restores on resize")
        plasmoid.configuration.showHourlyForecast=false
        check(!hourly.visible, "hourly hides when disabled")
        console.log("HOURLY LAYOUT TEST PASS")
    }}
}
