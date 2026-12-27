import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

import 'models.dart';

/// All Open-Meteo API calls. No API key needed.
class ApiService {
  static const _timeout = Duration(seconds: 20);

  static Future<Map<String, dynamic>?> _get(Uri uri) async {
    try {
      final res = await http.get(uri).timeout(_timeout);
      if (res.statusCode != 200) return null;
      final decoded = jsonDecode(res.body);
      if (decoded is Map<String, dynamic>) return decoded;
      return null;
    } catch (_) {
      return null;
    }
  }

  /// Worldwide city search (geocoding API).
  static Future<List<Place>> searchPlaces(String query) async {
    final uri = Uri.https('geocoding-api.open-meteo.com', '/v1/search', {
      'name': query,
      'count': '12',
      'language': 'en',
      'format': 'json',
    });
    final data = await _get(uri);
    final results = data?['results'] as List?;
    if (results == null) return [];
    return results
        .whereType<Map>()
        .map((e) => Place.fromGeocoding(e.cast<String, dynamic>()))
        .toList();
  }

  /// Fetch everything for a place in parallel (fast reload).
  static Future<MeteoData> fetchAll(Place place) async {
    final lat = place.latitude.toString();
    final lon = place.longitude.toString();

    final forecastUri = Uri.https('api.open-meteo.com', '/v1/forecast', {
      'latitude': lat,
      'longitude': lon,
      'current': 'temperature_2m,relative_humidity_2m,apparent_temperature,'
          'is_day,precipitation,rain,showers,snowfall,weather_code,'
          'cloud_cover,pressure_msl,surface_pressure,wind_speed_10m,'
          'wind_direction_10m,wind_gusts_10m',
      'hourly': 'temperature_2m,relative_humidity_2m,dew_point_2m,'
          'apparent_temperature,precipitation_probability,precipitation,'
          'weather_code,pressure_msl,cloud_cover,visibility,wind_speed_10m,'
          'wind_direction_10m,wind_gusts_10m,uv_index,is_day,'
          'soil_temperature_0cm,soil_moisture_0_to_1cm,shortwave_radiation,'
          'direct_radiation,diffuse_radiation',
      'daily': 'weather_code,temperature_2m_max,temperature_2m_min,'
          'apparent_temperature_max,apparent_temperature_min,sunrise,sunset,'
          'daylight_duration,sunshine_duration,uv_index_max,'
          'precipitation_sum,rain_sum,showers_sum,snowfall_sum,'
          'precipitation_hours,precipitation_probability_max,'
          'wind_speed_10m_max,wind_gusts_10m_max,'
          'wind_direction_10m_dominant,shortwave_radiation_sum,'
          'et0_fao_evapotranspiration',
      'forecast_days': '16',
      'timezone': 'auto',
    });

    final airUri =
        Uri.https('air-quality-api.open-meteo.com', '/v1/air-quality', {
      'latitude': lat,
      'longitude': lon,
      'current': 'us_aqi,european_aqi,pm2_5,pm10,nitrogen_dioxide,'
          'sulphur_dioxide,carbon_monoxide,ozone,dust,uv_index',
      'hourly': 'us_aqi,european_aqi,pm2_5,pm10,uv_index',
      'forecast_days': '3',
      'timezone': 'auto',
    });

    final floodUri = Uri.https('flood-api.open-meteo.com', '/v1/flood', {
      'latitude': lat,
      'longitude': lon,
      'daily': 'river_discharge,river_discharge_mean,river_discharge_max,'
          'river_discharge_min',
      'forecast_days': '30',
    });

    final marineUri = Uri.https('marine-api.open-meteo.com', '/v1/marine', {
      'latitude': lat,
      'longitude': lon,
      'current': 'wave_height,wave_direction,wave_period,wind_wave_height,'
          'wind_wave_direction,wind_wave_period,swell_wave_height,'
          'swell_wave_direction,swell_wave_period,sea_surface_temperature,'
          'ocean_current_velocity,ocean_current_direction',
      'daily': 'wave_height_max,wave_direction_dominant,wave_period_max,'
          'wind_wave_height_max,swell_wave_height_max',
      'forecast_days': '7',
      'timezone': 'auto',
    });

    final elevationUri = Uri.https('api.open-meteo.com', '/v1/elevation', {
      'latitude': lat,
      'longitude': lon,
    });

    // Parallel: all five APIs at once.
    final results = await Future.wait([
      _get(forecastUri),
      _get(airUri),
      _get(floodUri),
      _get(marineUri),
      _get(elevationUri),
    ]);

    final forecast = results[0];
    if (forecast == null) {
      throw Exception('Weather data load hoy ni. Internet check kore abar try koro.');
    }

    double? elevation;
    final elevList = results[4]?['elevation'] as List?;
    if (elevList != null && elevList.isNotEmpty) {
      elevation = (elevList.first as num?)?.toDouble();
    }
    elevation ??= (forecast['elevation'] as num?)?.toDouble();

    return MeteoData(
      place: place,
      forecast: forecast,
      airQuality: results[1],
      flood: results[2],
      marine: results[3],
      elevation: elevation,
      fetchedAt: DateTime.now(),
    );
  }
}
