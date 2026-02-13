class AppAssets {
  const AppAssets._();

  // Icons
  static const String searchIcon = 'assets/icons/icon.png';
  static const String iconCity = 'assets/icons/City.png';
  static const String iconDesign = 'assets/icons/Design.png';
  static const String iconRain = 'assets/icons/Rain.png';
  static const String iconTeam = 'assets/icons/Team.png';

  // Illustrations / states
  static const String emptyState = 'assets/images/cloudy.png';
  static const String errorState = 'assets/images/storm.png';

  // Weather icons (day/night family for card contexts)
  static const String weatherClearDay = 'assets/images/clear_day.png';
  static const String weatherClearNight = 'assets/images/clear_night.png';
  static const String weatherCloudyDay = 'assets/images/cloudy_day.png';
  static const String weatherCloudyNight = 'assets/images/cloudy_night.png';
  static const String weatherOvercast = 'assets/images/cloudy.png';
  static const String weatherFogDay = 'assets/images/fog_day.png';
  static const String weatherFogNight = 'assets/images/fog_night.png';
  static const String weatherRainDay = 'assets/images/rain_day.png';
  static const String weatherRainNight = 'assets/images/rain_night.png';
  static const String weatherSnowDay = 'assets/images/snow_day.png';
  static const String weatherSnowNight = 'assets/images/snow_night.png';
  static const String weatherThunderDay = 'assets/images/thunder_day.png';
  static const String weatherThunderNight = 'assets/images/thunder_night.png';
  static const String weatherDefaultDay = 'assets/images/cloudy_day.png';
  static const String weatherDefaultNight = 'assets/images/cloudy_night.png';

  // Weather icons (classic family for details/header contexts)
  static const String weatherClassicClearDay = 'assets/images/sun.png';
  static const String weatherClassicClearNight = 'assets/images/moon.png';
  static const String weatherClassicCloud = 'assets/images/cloud.png';
  static const String weatherClassicFog = 'assets/images/fog.png';
  static const String weatherClassicRain = 'assets/images/rainfall.png';
  static const String weatherClassicSnow = 'assets/images/snow.png';
  static const String weatherClassicThunder = 'assets/images/thunder.png';
  static const String weatherClassicFallback = weatherClassicCloud;

  // Metric icons (phase 1 surfaces)
  static const String metricWindSpeed = 'assets/images/wind.png';
  static const String metricWindDirection = 'assets/images/windsock.png';
  static const String metricHumidity = 'assets/images/humidity.png';
  static const String metricDay = 'assets/images/sun.png';
  static const String metricNight = 'assets/images/moon.png';
  static const String metricPrecipitationProbability =
      'assets/images/precipitation_probability.png';

  // Astronomy / support
  static const String astroFogMoon = 'assets/images/fog_moon.png';
  static const String astroFullMoon = 'assets/images/full-moon.png';
  static const String astroSunrise = 'assets/images/sunrise.png';
  static const String astroSunset = 'assets/images/sunset.png';

  // Atmospheric / extended
  static const String envAtmospheric = 'assets/images/atmospheric.png';
  static const String envCold = 'assets/images/cold.png';
  static const String envDew = 'assets/images/dew.png';
  static const String envEvaporation = 'assets/images/evaporation.png';
  static const String envHot = 'assets/images/hot.png';
  static const String envRain = 'assets/images/rain.png';
  static const String envShortwaveRadiation =
      'assets/images/shortwave_radiation.png';
  static const String envTemperature = 'assets/images/temperature.png';
  static const String envUv = 'assets/images/uv.png';
  static const String envWater = 'assets/images/water.png';
  static const String envWindGusts = 'assets/images/windgusts.png';

  // Deprecated aliases (do not use in runtime mapping)
  // Deprecation cycle: 2026-Q1 asset-first weather migration.
  static const String deprecatedWeatherClassicRainAlias =
      'assets/images/rain-fall.png';
}
