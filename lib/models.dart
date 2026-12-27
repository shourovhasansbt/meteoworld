/// Data models for Weather Pro (Open-Meteo responses kept as typed maps).

class Place {
  final String name;
  final String? admin1;
  final String? country;
  final double latitude;
  final double longitude;
  final String? timezone;

  const Place({
    required this.name,
    this.admin1,
    this.country,
    required this.latitude,
    required this.longitude,
    this.timezone,
  });

  String get label {
    final parts = <String>[name];
    if (admin1 != null && admin1!.isNotEmpty && admin1 != name) {
      parts.add(admin1!);
    }
    if (country != null && country!.isNotEmpty) parts.add(country!);
    return parts.join(', ');
  }

  Map<String, dynamic> toJson() => {
        'name': name,
        'admin1': admin1,
        'country': country,
        'latitude': latitude,
        'longitude': longitude,
        'timezone': timezone,
      };

  factory Place.fromJson(Map<String, dynamic> j) => Place(
        name: (j['name'] ?? 'Unknown').toString(),
        admin1: j['admin1']?.toString(),
        country: j['country']?.toString(),
        latitude: (j['latitude'] as num).toDouble(),
        longitude: (j['longitude'] as num).toDouble(),
        timezone: j['timezone']?.toString(),
      );

  factory Place.fromGeocoding(Map<String, dynamic> j) => Place(
        name: (j['name'] ?? 'Unknown').toString(),
        admin1: j['admin1']?.toString(),
        country: j['country']?.toString(),
        latitude: (j['latitude'] as num).toDouble(),
        longitude: (j['longitude'] as num).toDouble(),
        timezone: j['timezone']?.toString(),
      );
}

/// Everything fetched for one location, from all Open-Meteo APIs.
class MeteoData {
  final Place place;
  final Map<String, dynamic> forecast; // weather forecast API
  final Map<String, dynamic>? airQuality; // air-quality API
  final Map<String, dynamic>? flood; // flood API
  final Map<String, dynamic>? marine; // marine API (null inland)
  final double? elevation; // elevation API (fallback: forecast elevation)
  final DateTime fetchedAt;

  const MeteoData({
    required this.place,
    required this.forecast,
    this.airQuality,
    this.flood,
    this.marine,
    this.elevation,
    required this.fetchedAt,
  });

  Map<String, dynamic> get current =>
      (forecast['current'] as Map?)?.cast<String, dynamic>() ?? {};
  Map<String, dynamic> get hourly =>
      (forecast['hourly'] as Map?)?.cast<String, dynamic>() ?? {};
  Map<String, dynamic> get daily =>
      (forecast['daily'] as Map?)?.cast<String, dynamic>() ?? {};
  String get timezone => (forecast['timezone'] ?? '').toString();

  Map<String, dynamic> get airCurrent =>
      (airQuality?['current'] as Map?)?.cast<String, dynamic>() ?? {};
  Map<String, dynamic> get marineCurrent =>
      (marine?['current'] as Map?)?.cast<String, dynamic>() ?? {};

  bool get hasMarine => marineCurrent['wave_height'] != null;
  bool get hasFlood {
    final d = (flood?['daily'] as Map?)?['river_discharge'] as List?;
    return d != null && d.any((e) => e != null);
  }

  Map<String, dynamic> toJson() => {
        'place': place.toJson(),
        'forecast': forecast,
        'airQuality': airQuality,
        'flood': flood,
        'marine': marine,
        'elevation': elevation,
        'fetchedAt': fetchedAt.toIso8601String(),
      };

  factory MeteoData.fromJson(Map<String, dynamic> j) => MeteoData(
        place: Place.fromJson((j['place'] as Map).cast<String, dynamic>()),
        forecast: (j['forecast'] as Map).cast<String, dynamic>(),
        airQuality: (j['airQuality'] as Map?)?.cast<String, dynamic>(),
        flood: (j['flood'] as Map?)?.cast<String, dynamic>(),
        marine: (j['marine'] as Map?)?.cast<String, dynamic>(),
        elevation: (j['elevation'] as num?)?.toDouble(),
        fetchedAt:
            DateTime.tryParse(j['fetchedAt']?.toString() ?? '') ?? DateTime.now(),
      );
}

/// Safe helpers for reading Open-Meteo parallel arrays.
double? numAt(Map<String, dynamic> m, String key, [int? index]) {
  final v = m[key];
  if (index == null) return (v as num?)?.toDouble();
  if (v is List && index >= 0 && index < v.length) {
    return (v[index] as num?)?.toDouble();
  }
  return null;
}

String? strAt(Map<String, dynamic> m, String key, int index) {
  final v = m[key];
  if (v is List && index >= 0 && index < v.length) return v[index]?.toString();
  return null;
}

int listLen(Map<String, dynamic> m, String key) {
  final v = m[key];
  return v is List ? v.length : 0;
}
