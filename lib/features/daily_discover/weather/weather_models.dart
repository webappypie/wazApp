// lib/features/daily_discover/weather/weather_models.dart

import 'package:equatable/equatable.dart';

class WeatherPlace extends Equatable {
  const WeatherPlace({required this.name, this.region = '', this.country = '', required this.lat, required this.lon});

  final String name;
  final String region;
  final String country;
  final double lat;
  final double lon;

  /// Query understood by the provider ("lat,lon" is unambiguous).
  String get query => '${lat.toStringAsFixed(3)},${lon.toStringAsFixed(3)}';

  String get label => region.isEmpty || region == name ? name : '$name, $region';

  /// Cache key: ~1 km grid, so tiny GPS jitter reuses the same entry.
  String get cacheKey => 'weather.${lat.toStringAsFixed(2)},${lon.toStringAsFixed(2)}';

  Map<String, Object> toJson() => {'name': name, 'region': region, 'country': country, 'lat': lat, 'lon': lon};

  factory WeatherPlace.fromJson(Map<String, dynamic> j) => WeatherPlace(
        name: j['name'] as String,
        region: j['region'] as String? ?? '',
        country: j['country'] as String? ?? '',
        lat: (j['lat'] as num).toDouble(),
        lon: (j['lon'] as num).toDouble(),
      );

  @override
  List<Object?> get props => [name, region, lat, lon];
}

/// Broad condition used to pick a status design. Derived only from real provider data.
enum WeatherKind { sunny, clearNight, cloudy, rainy, cold, hot }

class DailyForecast extends Equatable {
  const DailyForecast({
    required this.date,
    required this.maxC,
    required this.minC,
    required this.conditionText,
    required this.conditionCode,
    this.chanceOfRain,
  });

  final DateTime date;
  final double maxC;
  final double minC;
  final String conditionText;
  final int conditionCode;
  final int? chanceOfRain;

  Map<String, Object?> toJson() => {
        'date': date.toIso8601String(),
        'maxC': maxC,
        'minC': minC,
        'text': conditionText,
        'code': conditionCode,
        'rain': chanceOfRain,
      };

  factory DailyForecast.fromJson(Map<String, dynamic> j) => DailyForecast(
        date: DateTime.parse(j['date'] as String),
        maxC: (j['maxC'] as num).toDouble(),
        minC: (j['minC'] as num).toDouble(),
        conditionText: j['text'] as String,
        conditionCode: j['code'] as int,
        chanceOfRain: j['rain'] as int?,
      );

  @override
  List<Object?> get props => [date, maxC, minC, conditionCode, chanceOfRain];
}

class WeatherSnapshot extends Equatable {
  const WeatherSnapshot({
    required this.place,
    required this.tempC,
    required this.feelsLikeC,
    required this.humidity,
    required this.conditionText,
    required this.conditionCode,
    required this.isDay,
    required this.lastUpdated,
    required this.forecast,
  });

  final WeatherPlace place;
  final double tempC;
  final double feelsLikeC;
  final int humidity;
  final String conditionText;
  final int conditionCode;
  final bool isDay;

  /// When the provider last updated the observation (not when we fetched it).
  final DateTime lastUpdated;
  final List<DailyForecast> forecast;

  int? get chanceOfRainToday => forecast.isEmpty ? null : forecast.first.chanceOfRain;

  WeatherKind get kind => classifyWeather(conditionCode, tempC, isDay);

  Map<String, Object?> toJson() => {
        'place': place.toJson(),
        'tempC': tempC,
        'feelsLikeC': feelsLikeC,
        'humidity': humidity,
        'text': conditionText,
        'code': conditionCode,
        'isDay': isDay,
        'lastUpdated': lastUpdated.millisecondsSinceEpoch,
        'forecast': [for (final f in forecast) f.toJson()],
      };

  factory WeatherSnapshot.fromJson(Map<String, dynamic> j) => WeatherSnapshot(
        place: WeatherPlace.fromJson(j['place'] as Map<String, dynamic>),
        tempC: (j['tempC'] as num).toDouble(),
        feelsLikeC: (j['feelsLikeC'] as num).toDouble(),
        humidity: j['humidity'] as int,
        conditionText: j['text'] as String,
        conditionCode: j['code'] as int,
        isDay: j['isDay'] as bool,
        lastUpdated: DateTime.fromMillisecondsSinceEpoch(j['lastUpdated'] as int),
        forecast: [for (final f in j['forecast'] as List) DailyForecast.fromJson(f as Map<String, dynamic>)],
      );

  @override
  List<Object?> get props => [place, lastUpdated, tempC, conditionCode];
}

/// WeatherAPI.com condition codes (https://www.weatherapi.com/docs/weather_conditions.json).
/// Temperature thresholds suit Indian conditions: >= 35 °C "hot", <= 12 °C "cold".
WeatherKind classifyWeather(int code, double tempC, bool isDay) {
  const rainy = {
    1063, 1072, 1087, 1150, 1153, 1168, 1171, 1180, 1183, 1186, 1189, 1192, 1195, 1198, 1201, 1240, 1243, 1246, //
    1273, 1276,
  };
  const snowy = {1066, 1069, 1114, 1117, 1204, 1207, 1210, 1213, 1216, 1219, 1222, 1225, 1237, 1249, 1252, 1255, 1258, 1261, 1264, 1279, 1282};
  const cloudy = {1006, 1009, 1030, 1135, 1147};
  if (rainy.contains(code)) return WeatherKind.rainy;
  if (snowy.contains(code) || tempC <= 12) return WeatherKind.cold;
  if (tempC >= 35) return WeatherKind.hot;
  if (cloudy.contains(code)) return WeatherKind.cloudy;
  if (!isDay) return WeatherKind.clearNight;
  return code == 1003 ? WeatherKind.cloudy : WeatherKind.sunny;
}
