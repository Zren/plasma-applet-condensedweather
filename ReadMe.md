# Condensed Weather

https://store.kde.org/p/1353451/

Current, hourly, and daily forecasts for KDE Plasma, using [Open-Meteo](https://open-meteo.com/).

Based on the [Win10 Weather skin for Rainmeter](https://www.deviantart.com/eclectic-tech/art/Win10-Weather-Patch-V3-a-780236969).

## Weather data

The Open-Meteo backend replaces the private KDE weather QML module and the legacy Plasma5Support weather data engine. No additional weather plugin, compiled helper, or API key is required for the free endpoint's non-commercial use.

Choose a location again if migrating from a previous provider. The applet stores the selected city's coordinates, uses its local time, and refreshes on the configured interval or on demand. On a temporary network failure, the last successful forecast for that location remains available in memory and is marked stale.

Forecasts and estimated current conditions are sourced from Open-Meteo; location search uses GeoNames. Data are adapted under [CC BY 4.0](https://creativecommons.org/licenses/by/4.0/). See the [Open-Meteo license](https://open-meteo.com/en/license) and [service terms](https://open-meteo.com/en/terms) (free hosted API for non-commercial use; limits apply). Official weather warnings are not provided by this forecast endpoint.

The details pane optionally shows the next four forecast hours, with local time, condition, temperature, and precipitation probability. The section is hidden at small widget heights so it does not overlap the existing forecast. Weekday abbreviations use the regional locale.

## Testing

Validated on Fedora Rawhide (Fedora 46) with KDE Plasma 6.8.4. The private weather module was unavailable in that environment. Other Plasma configurations need testing.

Run backend tests from the repository root:

```sh
node tests/test_backend.js
```

The QML smoke harnesses in `tests/` exercise the backend with simulated configuration and HTTP responses. To build the translations, use the project's existing `python3 ./kpac i18n` command (requires gettext); compiled locale files remain untracked.

## Screenshots

Open-Meteo backend with the optional hourly forecast, tested on Plasma 6.8.4:

![Condensed Weather with hourly forecast](docs/screenshots/plasma6-openmeteo.webp)

Original layout:

![](https://i.imgur.com/2mXTwMX.png)

