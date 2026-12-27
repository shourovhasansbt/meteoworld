import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:intl/intl.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'api_service.dart';
import 'models.dart';
import 'search_screen.dart';
import 'widgets.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});
  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  static const _placeKey = 'last_place';
  static const _cacheKey = 'last_data';

  MeteoData? _data;
  bool _loading = true;
  bool _refreshing = false;
  String? _error;

  static const _dhaka = Place(
    name: 'Dhaka',
    admin1: 'Dhaka Division',
    country: 'Bangladesh',
    latitude: 23.7104,
    longitude: 90.40744,
    timezone: 'Asia/Dhaka',
  );

  @override
  void initState() {
    super.initState();
    _init();
  }

  Future<void> _init() async {
    final prefs = await SharedPreferences.getInstance();
    // Show cached data instantly, then refresh in background.
    final cached = prefs.getString(_cacheKey);
    if (cached != null) {
      try {
        final data = MeteoData.fromJson(
            (jsonDecode(cached) as Map).cast<String, dynamic>());
        if (mounted) {
          setState(() {
            _data = data;
            _loading = false;
          });
        }
        await _load(data.place, silent: true);
        return;
      } catch (_) {
        // fall through to fresh load
      }
    }
    Place place = _dhaka;
    final saved = prefs.getString(_placeKey);
    if (saved != null) {
      try {
        place =
            Place.fromJson((jsonDecode(saved) as Map).cast<String, dynamic>());
      } catch (_) {}
    }
    await _load(place);
  }

  Future<void> _load(Place place, {bool silent = false}) async {
    if (!silent && mounted) {
      setState(() {
        _refreshing = true;
        _error = null;
      });
    }
    try {
      final data = await ApiService.fetchAll(place);
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_placeKey, jsonEncode(place.toJson()));
      await prefs.setString(_cacheKey, jsonEncode(data.toJson()));
      if (mounted) {
        setState(() {
          _data = data;
          _loading = false;
          _refreshing = false;
          _error = null;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _loading = false;
          _refreshing = false;
          if (_data == null) _error = e.toString();
        });
        if (_data != null) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Reload fail — cached data dekhacche')),
          );
        }
      }
    }
  }

  Future<void> _useGps() async {
    try {
      var permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }
      if (permission == LocationPermission.denied ||
          permission == LocationPermission.deniedForever) {
        _snack('Location permission dao, na hole search kore city nao');
        return;
      }
      final serviceOn = await Geolocator.isLocationServiceEnabled();
      if (!serviceOn) {
        _snack('Phone-er GPS/location on koro');
        return;
      }
      if (mounted) setState(() => _refreshing = true);
      final pos = await Geolocator.getCurrentPosition(
        locationSettings:
            const LocationSettings(accuracy: LocationAccuracy.medium),
      );
      await _load(Place(
        name: 'My Location',
        latitude: pos.latitude,
        longitude: pos.longitude,
      ));
    } catch (_) {
      if (mounted) setState(() => _refreshing = false);
      _snack('GPS location paowa gelo na');
    }
  }

  void _snack(String msg) {
    if (mounted) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(msg)));
    }
  }

  Future<void> _openSearch() async {
    final place = await Navigator.of(context).push<Place>(
      MaterialPageRoute(builder: (_) => const SearchScreen()),
    );
    if (place != null) await _load(place);
  }

  @override
  Widget build(BuildContext context) {
    final isDay = (_data?.current['is_day'] as num?)?.toInt() != 0;
    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: isDay
                ? const [Color(0xFF1565C0), Color(0xFF0D47A1), Color(0xFF082A5E)]
                : const [Color(0xFF1A237E), Color(0xFF0D1442), Color(0xFF05081F)],
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              _appBar(),
              Expanded(child: _body()),
            ],
          ),
        ),
      ),
    );
  }

  Widget _appBar() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 10, 8, 4),
      child: Row(
        children: [
          const Icon(Icons.public, color: Colors.white, size: 26),
          const SizedBox(width: 8),
          const Expanded(
            child: Text('Weather Pro',
                style: TextStyle(
                    color: Colors.white,
                    fontSize: 21,
                    fontWeight: FontWeight.w800)),
          ),
          if (_refreshing)
            const Padding(
              padding: EdgeInsets.only(right: 8),
              child: SizedBox(
                width: 18,
                height: 18,
                child: CircularProgressIndicator(
                    strokeWidth: 2, color: Colors.white),
              ),
            ),
          IconButton(
            tooltip: 'GPS location',
            onPressed: _useGps,
            icon: const Icon(Icons.my_location, color: Colors.white),
          ),
          IconButton(
            tooltip: 'Search city',
            onPressed: _openSearch,
            icon: const Icon(Icons.search, color: Colors.white),
          ),
          IconButton(
            tooltip: 'Reload',
            onPressed: _data == null ? null : () => _load(_data!.place),
            icon: const Icon(Icons.refresh, color: Colors.white),
          ),
        ],
      ),
    );
  }

  Widget _body() {
    if (_loading && _data == null) return const Skeleton();
    if (_data == null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.cloud_off, color: Colors.white54, size: 56),
              const SizedBox(height: 14),
              Text(_error ?? 'Data load hoy ni',
                  textAlign: TextAlign.center,
                  style: const TextStyle(color: Colors.white70)),
              const SizedBox(height: 16),
              FilledButton.icon(
                onPressed: () => _load(_dhaka),
                icon: const Icon(Icons.refresh),
                label: const Text('Abar try koro'),
              ),
            ],
          ),
        ),
      );
    }
    final d = _data!;
    return RefreshIndicator(
      onRefresh: () => _load(d.place),
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.only(bottom: 28),
        children: [
          _hero(d),
          _hourlySection(d),
          _dailySection(d),
          _detailsSection(d),
          _sunSection(d),
          if (d.airQuality != null) _airSection(d),
          if (d.hasFlood) _floodSection(d),
          if (d.hasMarine) _marineSection(d),
          _footer(d),
        ],
      ),
    );
  }

  // ---------- hero ----------
  Widget _hero(MeteoData d) {
    final c = d.current;
    final isDay = (c['is_day'] as num?)?.toInt() != 0;
    final info = weatherInfo((c['weather_code'] as num?)?.toInt(), isDay);
    final updated = DateFormat('h:mm a').format(d.fetchedAt);
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 4),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.place, color: Colors.white70, size: 17),
              const SizedBox(width: 4),
              Flexible(
                child: Text(d.place.label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                        color: Colors.white,
                        fontSize: 18,
                        fontWeight: FontWeight.w700)),
              ),
            ],
          ),
          Text(
            '${d.place.latitude.toStringAsFixed(3)}, ${d.place.longitude.toStringAsFixed(3)}'
            '${d.elevation != null ? '  •  ${fmt(d.elevation)} m' : ''}'
            '${d.timezone.isNotEmpty ? '  •  ${d.timezone}' : ''}',
            style: const TextStyle(color: Colors.white54, fontSize: 12),
          ),
          const SizedBox(height: 8),
          Icon(info.icon, size: 84, color: info.color),
          Text('${fmt(numAt(c, 'temperature_2m'))}°',
              style: const TextStyle(
                  color: Colors.white,
                  fontSize: 76,
                  fontWeight: FontWeight.w200,
                  height: 1.05)),
          Text(info.label,
              style: const TextStyle(color: Colors.white, fontSize: 19)),
          const SizedBox(height: 4),
          Text(
            'Feels like ${fmt(numAt(c, 'apparent_temperature'))}°'
            '   •   H ${fmt(numAt(d.daily, 'temperature_2m_max', 0))}°'
            '  L ${fmt(numAt(d.daily, 'temperature_2m_min', 0))}°',
            style: const TextStyle(color: Colors.white70, fontSize: 14),
          ),
          const SizedBox(height: 4),
          Text('Updated $updated • pull down to reload',
              style: const TextStyle(color: Colors.white38, fontSize: 11.5)),
        ],
      ),
    );
  }

  // ---------- hourly ----------
  int _nowIndex(MeteoData d) {
    final times = d.hourly['time'] as List? ?? [];
    final nowStr = d.current['time']?.toString() ?? '';
    var idx = times.indexWhere((t) => t.toString().compareTo(nowStr) >= 0);
    if (idx < 0) idx = 0;
    return idx;
  }

  Widget _hourlySection(MeteoData d) {
    final start = _nowIndex(d);
    final count = listLen(d.hourly, 'time');
    final end = (start + 24).clamp(0, count);
    final temps = <double?>[];
    final labels = <String>[];
    for (var i = start; i < end; i++) {
      temps.add(numAt(d.hourly, 'temperature_2m', i));
      final t = DateTime.tryParse(strAt(d.hourly, 'time', i) ?? '');
      labels.add(t == null ? '' : DateFormat('ha').format(t));
    }
    return SectionCard(
      title: 'Hourly • Next 24 hours',
      icon: Icons.schedule,
      child: Column(
        children: [
          LineChart(values: temps, labels: labels),
          const SizedBox(height: 8),
          SizedBox(
            height: 104,
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              itemCount: end - start,
              itemBuilder: (context, j) {
                final i = start + j;
                final t = DateTime.tryParse(strAt(d.hourly, 'time', i) ?? '');
                final day = numAt(d.hourly, 'is_day', i)?.toInt() != 0;
                final info = weatherInfo(
                    numAt(d.hourly, 'weather_code', i)?.toInt(), day);
                final rainP =
                    numAt(d.hourly, 'precipitation_probability', i);
                return Container(
                  width: 62,
                  margin: const EdgeInsets.only(right: 8),
                  padding: const EdgeInsets.symmetric(vertical: 10),
                  decoration: BoxDecoration(
                    color: j == 0
                        ? Colors.white.withValues(alpha: 0.20)
                        : Colors.white.withValues(alpha: 0.06),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(j == 0 ? 'Now' : (t == null ? '' : DateFormat('ha').format(t)),
                          style: const TextStyle(
                              color: Colors.white70, fontSize: 12)),
                      Icon(info.icon, color: info.color, size: 24),
                      Text('${fmt(numAt(d.hourly, 'temperature_2m', i))}°',
                          style: const TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.w700,
                              fontSize: 15)),
                      Text(rainP == null ? '' : '💧${fmt(rainP)}%',
                          style: const TextStyle(
                              color: Color(0xFF81D4FA), fontSize: 10.5)),
                    ],
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  // ---------- daily ----------
  Widget _dailySection(MeteoData d) {
    final count = listLen(d.daily, 'time');
    var globalMin = double.infinity, globalMax = -double.infinity;
    for (var i = 0; i < count; i++) {
      final lo = numAt(d.daily, 'temperature_2m_min', i);
      final hi = numAt(d.daily, 'temperature_2m_max', i);
      if (lo != null && lo < globalMin) globalMin = lo;
      if (hi != null && hi > globalMax) globalMax = hi;
    }
    if (!globalMin.isFinite) {
      globalMin = 0;
      globalMax = 1;
    }
    final span = (globalMax - globalMin).clamp(1, 100).toDouble();

    return SectionCard(
      title: 'Daily • $count days forecast',
      icon: Icons.calendar_month,
      child: Column(
        children: List.generate(count, (i) {
          final date = DateTime.tryParse(strAt(d.daily, 'time', i) ?? '');
          final info =
              weatherInfo(numAt(d.daily, 'weather_code', i)?.toInt(), true);
          final lo = numAt(d.daily, 'temperature_2m_min', i);
          final hi = numAt(d.daily, 'temperature_2m_max', i);
          final rainP = numAt(d.daily, 'precipitation_probability_max', i);
          return Padding(
            padding: const EdgeInsets.symmetric(vertical: 6),
            child: Row(
              children: [
                SizedBox(
                  width: 74,
                  child: Text(
                    i == 0
                        ? 'Today'
                        : (date == null ? '' : DateFormat('EEE d').format(date)),
                    style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w600,
                        fontSize: 13.5),
                  ),
                ),
                Icon(info.icon, color: info.color, size: 21),
                SizedBox(
                  width: 44,
                  child: Text(rainP == null ? '' : '💧${fmt(rainP)}%',
                      style: const TextStyle(
                          color: Color(0xFF81D4FA), fontSize: 11)),
                ),
                Text('${fmt(lo)}°',
                    style: const TextStyle(color: Colors.white60)),
                const SizedBox(width: 6),
                Expanded(
                  child: LayoutBuilder(builder: (context, c) {
                    final left = lo == null
                        ? 0.0
                        : c.maxWidth * ((lo - globalMin) / span);
                    final width = (lo == null || hi == null)
                        ? c.maxWidth
                        : (c.maxWidth * ((hi - lo) / span))
                            .clamp(8, c.maxWidth)
                            .toDouble();
                    return Stack(
                      children: [
                        Container(
                          height: 6,
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.14),
                            borderRadius: BorderRadius.circular(3),
                          ),
                        ),
                        Positioned(
                          left: left.clamp(0, c.maxWidth - 8).toDouble(),
                          child: Container(
                            height: 6,
                            width: width,
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(3),
                              gradient: const LinearGradient(colors: [
                                Color(0xFF4FC3F7),
                                Color(0xFFFFD54F),
                                Color(0xFFFF8A65),
                              ]),
                            ),
                          ),
                        ),
                      ],
                    );
                  }),
                ),
                const SizedBox(width: 6),
                Text('${fmt(hi)}°',
                    style: const TextStyle(
                        color: Colors.white, fontWeight: FontWeight.w700)),
              ],
            ),
          );
        }),
      ),
    );
  }

  // ---------- details grid ----------
  Widget _detailsSection(MeteoData d) {
    final c = d.current;
    final i = _nowIndex(d);
    final vis = numAt(d.hourly, 'visibility', i);
    final tiles = <Widget>[
      StatTile(
          icon: Icons.air,
          label: 'Wind',
          value: '${fmt(numAt(c, 'wind_speed_10m'))} km/h',
          sub:
              '${compass(numAt(c, 'wind_direction_10m'))} • gust ${fmt(numAt(c, 'wind_gusts_10m'))} km/h'),
      StatTile(
          icon: Icons.water_drop,
          label: 'Humidity',
          value: '${fmt(numAt(c, 'relative_humidity_2m'))}%',
          sub: 'Dew point ${fmt(numAt(d.hourly, 'dew_point_2m', i))}°'),
      StatTile(
          icon: Icons.speed,
          label: 'Pressure',
          value: '${fmt(numAt(c, 'pressure_msl'))} hPa',
          sub: 'Surface ${fmt(numAt(c, 'surface_pressure'))} hPa'),
      StatTile(
          icon: Icons.cloud,
          label: 'Cloud cover',
          value: '${fmt(numAt(c, 'cloud_cover'))}%'),
      StatTile(
          icon: Icons.visibility,
          label: 'Visibility',
          value: vis == null ? '--' : '${(vis / 1000).toStringAsFixed(1)} km'),
      StatTile(
          icon: Icons.umbrella,
          label: 'Precipitation',
          value: '${fmt(numAt(c, 'precipitation'), digits: 1)} mm',
          sub:
              'Rain ${fmt(numAt(c, 'rain'), digits: 1)} • Snow ${fmt(numAt(c, 'snowfall'), digits: 1)} cm'),
      StatTile(
          icon: Icons.wb_sunny,
          label: 'UV index',
          value: fmt(numAt(d.hourly, 'uv_index', i), digits: 1),
          sub: 'Max today ${fmt(numAt(d.daily, 'uv_index_max', 0), digits: 1)}'),
      StatTile(
          icon: Icons.solar_power,
          label: 'Solar radiation',
          value: '${fmt(numAt(d.hourly, 'shortwave_radiation', i))} W/m²',
          sub:
              'Direct ${fmt(numAt(d.hourly, 'direct_radiation', i))} • Diffuse ${fmt(numAt(d.hourly, 'diffuse_radiation', i))}'),
      StatTile(
          icon: Icons.grass,
          label: 'Soil temp',
          value: '${fmt(numAt(d.hourly, 'soil_temperature_0cm', i), digits: 1)}°',
          sub:
              'Moisture ${fmt((numAt(d.hourly, 'soil_moisture_0_to_1cm', i) ?? 0) * 100)}%'),
      StatTile(
          icon: Icons.terrain,
          label: 'Elevation',
          value: '${fmt(d.elevation)} m'),
    ];
    return SectionCard(
      title: 'Details',
      icon: Icons.dashboard,
      child: GridView.count(
        crossAxisCount: 2,
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        mainAxisSpacing: 10,
        crossAxisSpacing: 10,
        childAspectRatio: 1.75,
        children: tiles,
      ),
    );
  }

  // ---------- sun ----------
  Widget _sunSection(MeteoData d) {
    String timeOf(String? iso) {
      final t = DateTime.tryParse(iso ?? '');
      return t == null ? '--' : DateFormat('h:mm a').format(t);
    }

    final daylight = numAt(d.daily, 'daylight_duration', 0);
    final sunshine = numAt(d.daily, 'sunshine_duration', 0);
    String hours(double? sec) =>
        sec == null ? '--' : '${(sec / 3600).toStringAsFixed(1)} h';
    return SectionCard(
      title: 'Sun',
      icon: Icons.wb_twilight,
      child: Row(
        children: [
          Expanded(
              child: StatTile(
                  icon: Icons.wb_sunny_outlined,
                  label: 'Sunrise',
                  value: timeOf(strAt(d.daily, 'sunrise', 0)))),
          const SizedBox(width: 10),
          Expanded(
              child: StatTile(
                  icon: Icons.nights_stay_outlined,
                  label: 'Sunset',
                  value: timeOf(strAt(d.daily, 'sunset', 0)))),
          const SizedBox(width: 10),
          Expanded(
              child: StatTile(
                  icon: Icons.light_mode,
                  label: 'Daylight',
                  value: hours(daylight),
                  sub: 'Sunshine ${hours(sunshine)}')),
        ],
      ),
    );
  }

  // ---------- air quality ----------
  Widget _airSection(MeteoData d) {
    final a = d.airCurrent;
    final usAqi = numAt(a, 'us_aqi');
    final info = aqiInfo(usAqi);
    Widget pollutant(String label, String key, {int digits = 0}) {
      return Expanded(
        child: StatTile(
          icon: Icons.bubble_chart,
          label: label,
          value: fmt(numAt(a, key), digits: digits),
          sub: 'µg/m³',
        ),
      );
    }

    return SectionCard(
      title: 'Air Quality • Batasher man',
      icon: Icons.air,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(fmt(usAqi),
                  style: TextStyle(
                      color: info.color,
                      fontSize: 52,
                      fontWeight: FontWeight.w800,
                      height: 1)),
              const SizedBox(width: 10),
              Padding(
                padding: const EdgeInsets.only(bottom: 6),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('US AQI • ${info.label}',
                        style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.w700,
                            fontSize: 15)),
                    Text('European AQI ${fmt(numAt(a, 'european_aqi'))}',
                        style: const TextStyle(
                            color: Colors.white60, fontSize: 12.5)),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          AqiGauge(aqi: usAqi),
          const SizedBox(height: 14),
          Row(children: [
            pollutant('PM2.5', 'pm2_5', digits: 1),
            const SizedBox(width: 10),
            pollutant('PM10', 'pm10', digits: 1),
            const SizedBox(width: 10),
            pollutant('O₃ Ozone', 'ozone'),
          ]),
          const SizedBox(height: 10),
          Row(children: [
            pollutant('NO₂', 'nitrogen_dioxide'),
            const SizedBox(width: 10),
            pollutant('SO₂', 'sulphur_dioxide'),
            const SizedBox(width: 10),
            pollutant('CO', 'carbon_monoxide'),
          ]),
          const SizedBox(height: 10),
          Row(children: [
            pollutant('Dust', 'dust'),
            const SizedBox(width: 10),
            Expanded(
              child: StatTile(
                icon: Icons.wb_sunny,
                label: 'UV index',
                value: fmt(numAt(a, 'uv_index'), digits: 1),
              ),
            ),
            const SizedBox(width: 10),
            const Expanded(child: SizedBox()),
          ]),
        ],
      ),
    );
  }

  // ---------- flood ----------
  Widget _floodSection(MeteoData d) {
    final daily =
        (d.flood?['daily'] as Map?)?.cast<String, dynamic>() ?? {};
    final count = listLen(daily, 'time');
    final values = <double?>[
      for (var i = 0; i < count; i++) numAt(daily, 'river_discharge', i)
    ];
    final labels = <String>[
      for (var i = 0; i < count; i++)
        () {
          final t = DateTime.tryParse(strAt(daily, 'time', i) ?? '');
          return t == null ? '' : DateFormat('d MMM').format(t);
        }()
    ];
    return SectionCard(
      title: 'Flood • River discharge',
      icon: Icons.waves,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(children: [
            Expanded(
                child: StatTile(
                    icon: Icons.water,
                    label: 'Today',
                    value:
                        '${fmt(numAt(daily, 'river_discharge', 0), digits: 1)} m³/s')),
            const SizedBox(width: 10),
            Expanded(
                child: StatTile(
                    icon: Icons.trending_up,
                    label: 'Max (30 days)',
                    value:
                        '${fmt(values.whereType<double>().fold<double>(0, (a, b) => a > b ? a : b), digits: 1)} m³/s')),
          ]),
          const SizedBox(height: 12),
          LineChart(
              values: values,
              labels: labels,
              color: const Color(0xFF4FC3F7),
              unit: ''),
          const Text('GloFAS river discharge forecast, next 30 days',
              style: TextStyle(color: Colors.white38, fontSize: 11)),
        ],
      ),
    );
  }

  // ---------- marine ----------
  Widget _marineSection(MeteoData d) {
    final m = d.marineCurrent;
    return SectionCard(
      title: 'Marine • Somudro',
      icon: Icons.sailing,
      child: GridView.count(
        crossAxisCount: 2,
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        mainAxisSpacing: 10,
        crossAxisSpacing: 10,
        childAspectRatio: 1.75,
        children: [
          StatTile(
              icon: Icons.waves,
              label: 'Wave height',
              value: '${fmt(numAt(m, 'wave_height'), digits: 2)} m',
              sub:
                  '${compass(numAt(m, 'wave_direction'))} • period ${fmt(numAt(m, 'wave_period'), digits: 1)} s'),
          StatTile(
              icon: Icons.thermostat,
              label: 'Sea temperature',
              value: '${fmt(numAt(m, 'sea_surface_temperature'), digits: 1)}°'),
          StatTile(
              icon: Icons.air,
              label: 'Wind wave',
              value: '${fmt(numAt(m, 'wind_wave_height'), digits: 2)} m',
              sub: compass(numAt(m, 'wind_wave_direction'))),
          StatTile(
              icon: Icons.water,
              label: 'Swell wave',
              value: '${fmt(numAt(m, 'swell_wave_height'), digits: 2)} m',
              sub:
                  '${compass(numAt(m, 'swell_wave_direction'))} • ${fmt(numAt(m, 'swell_wave_period'), digits: 1)} s'),
          StatTile(
              icon: Icons.explore,
              label: 'Ocean current',
              value:
                  '${fmt(numAt(m, 'ocean_current_velocity'), digits: 2)} km/h',
              sub: compass(numAt(m, 'ocean_current_direction'))),
        ],
      ),
    );
  }

  Widget _footer(MeteoData d) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 18, 16, 0),
      child: Text(
        'Data: Open-Meteo (forecast, air quality, flood, marine, elevation)\n'
        'Model data — station measurement na. Updated ${DateFormat('d MMM, h:mm a').format(d.fetchedAt)}',
        textAlign: TextAlign.center,
        style: const TextStyle(color: Colors.white38, fontSize: 11.5),
      ),
    );
  }
}
