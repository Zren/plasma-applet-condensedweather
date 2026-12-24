const assert = require("node:assert/strict");
const fs = require("node:fs");
const vm = require("node:vm");
const p = process.argv[2] || "package/contents/ui/libweather/OpenMeteo.js";
const m = vm.createContext({});
vm.runInContext(fs.readFileSync(p, "utf8").replace(/^\.pragma library\s*$/m, ""), m);
const input = {
  current: { time: "2026-12-24T16:00", temperature_2m:31, relative_humidity_2m:48,
    apparent_temperature:33.9, weather_code:51, is_day:1, surface_pressure:913.7,
    wind_speed_10m:2.2, wind_direction_10m:204 },
  daily: { time:["2026-12-24","2026-12-25"], weather_code:[51,95],
    temperature_2m_max:[33.1,34.6],temperature_2m_min:[22.2,22.3],precipitation_probability_max:[69,53]},
  hourly: {time:["2026-12-24T15:00","2026-12-24T16:00"],visibility:[8000,10000]}
};
assert(m.validForecast(input));
assert(!m.validForecast({current:{temperature_2m:null}}));
assert(!m.validForecast({...input, daily:{...input.daily, time:["oops","2026-12-25"]}}));
assert(!m.validForecast({...input, daily:{...input.daily, weather_code:[51]}}));
assert.equal(m.number(null).toString(),"NaN");
assert.equal(m.number(0),0);
const cities = m.locations({results:[{name:"Curitiba",admin1:"Paraná",country:"Brasil",latitude:-25.42778,longitude:-49.27306},
  {name:"Curitiba",admin1:"Puebla",country:"México",latitude:19.10498,longitude:-98.28768},
  {name:"Invalid",latitude:null,longitude:0}]});
assert.equal(cities.length,2);
assert.equal(cities[0].display,"Curitiba, Paraná, Brasil");
const city = m.parseSource(cities[0].source);
assert.equal(city.latitude,-25.42778); assert.equal(city.longitude,-49.27306);
assert.equal(m.parseSource("bbcukmet|weather|Curitiba|999"),null);
assert.equal(m.parseSource("openmeteo|weather|x| |0"),null);
assert.equal(m.parseSource("openmeteo|weather|x|91|0"),null);
assert.equal(m.parseSource("openmeteo|weather|x|0|0").longitude,0);
assert(m.forecastUrl(city).includes("forecast_days=14"));
assert(m.searchUrl("São Paulo","pt").includes("S%C3%A3o%20Paulo"));
assert.equal(m.locations({}).length,0);
assert.throws(()=>m.locations({error:true}));
assert.equal(m.temperature(31,6002),87.8);
assert.equal(m.temperature(0,6000),273.15);
assert.equal(m.temperature(31,6001),31);
assert.equal(m.wind(3.6,9000)[0],1);
assert.equal(m.wind(1.609344,9002)[0],1);
assert.equal(m.wind(1.852,9005)[0],1);
assert.equal(m.wind(120,9008)[0],12);
assert.equal(m.pressure(1013,5007)[0],101.3);
assert.equal(m.visibility(1609.344,2024)[0],1);
assert.equal(m.visibility(1000,2007)[0],1);
assert.equal(m.currentVisibility(input),10000);
assert.equal(m.directionIndex(204),5);
assert.equal(m.iconName(0,false),"weather-clear-night");
assert.equal(m.iconName(51,true),"weather-showers-scattered");
assert.equal(m.iconName(95,true),"weather-storm");
assert.equal(m.iconName(null,true),"weather-none-available");
console.log("Open-Meteo JavaScript tests: PASS");
