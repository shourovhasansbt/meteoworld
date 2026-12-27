import 'dart:async';

import 'package:flutter/material.dart';

import 'api_service.dart';
import 'models.dart';

/// Worldwide manual city search (Open-Meteo geocoding).
class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key});
  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  final _controller = TextEditingController();
  Timer? _debounce;
  List<Place> _results = [];
  bool _searching = false;
  String _query = '';

  static const _popular = <Place>[
    Place(name: 'Dhaka', country: 'Bangladesh', latitude: 23.7104, longitude: 90.40744),
    Place(name: 'Chattogram', country: 'Bangladesh', latitude: 22.3569, longitude: 91.7832),
    Place(name: 'Khulna', country: 'Bangladesh', latitude: 22.8456, longitude: 89.5403),
    Place(name: 'Rajshahi', country: 'Bangladesh', latitude: 24.3745, longitude: 88.6042),
    Place(name: 'Sylhet', country: 'Bangladesh', latitude: 24.9045, longitude: 91.8611),
    Place(name: 'Barishal', country: 'Bangladesh', latitude: 22.7010, longitude: 90.3535),
    Place(name: 'Rangpur', country: 'Bangladesh', latitude: 25.7439, longitude: 89.2752),
    Place(name: 'Mymensingh', country: 'Bangladesh', latitude: 24.7471, longitude: 90.4203),
    Place(name: "Cox's Bazar", country: 'Bangladesh', latitude: 21.4272, longitude: 92.0058),
    Place(name: 'Kolkata', country: 'India', latitude: 22.5726, longitude: 88.3639),
    Place(name: 'Delhi', country: 'India', latitude: 28.6139, longitude: 77.2090),
    Place(name: 'London', country: 'United Kingdom', latitude: 51.5074, longitude: -0.1278),
    Place(name: 'New York', country: 'United States', latitude: 40.7128, longitude: -74.0060),
    Place(name: 'Dubai', country: 'UAE', latitude: 25.2048, longitude: 55.2708),
    Place(name: 'Makkah', country: 'Saudi Arabia', latitude: 21.4225, longitude: 39.8262),
    Place(name: 'Tokyo', country: 'Japan', latitude: 35.6762, longitude: 139.6503),
  ];

  @override
  void dispose() {
    _debounce?.cancel();
    _controller.dispose();
    super.dispose();
  }

  void _onChanged(String value) {
    _query = value.trim();
    _debounce?.cancel();
    if (_query.length < 2) {
      setState(() {
        _results = [];
        _searching = false;
      });
      return;
    }
    setState(() => _searching = true);
    _debounce = Timer(const Duration(milliseconds: 350), () async {
      final q = _query;
      final results = await ApiService.searchPlaces(q);
      if (!mounted || q != _query) return;
      setState(() {
        _results = results;
        _searching = false;
      });
    });
  }

  @override
  Widget build(BuildContext context) {
    final showPopular = _query.length < 2;
    final items = showPopular ? _popular : _results;
    return Scaffold(
      backgroundColor: const Color(0xFF0D2A52),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        foregroundColor: Colors.white,
        title: const Text('Search city • Worldwide'),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 6, 16, 10),
            child: TextField(
              controller: _controller,
              autofocus: true,
              onChanged: _onChanged,
              style: const TextStyle(color: Colors.white, fontSize: 17),
              decoration: InputDecoration(
                hintText: 'City name likho… (e.g. Jamalpur, Paris)',
                hintStyle: const TextStyle(color: Colors.white38),
                prefixIcon: const Icon(Icons.search, color: Colors.white60),
                suffixIcon: _searching
                    ? const Padding(
                        padding: EdgeInsets.all(14),
                        child: SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(
                              strokeWidth: 2, color: Colors.white),
                        ),
                      )
                    : null,
                filled: true,
                fillColor: Colors.white.withValues(alpha: 0.10),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(16),
                  borderSide: BorderSide.none,
                ),
              ),
            ),
          ),
          if (showPopular)
            const Padding(
              padding: EdgeInsets.fromLTRB(20, 4, 20, 4),
              child: Align(
                alignment: Alignment.centerLeft,
                child: Text('POPULAR CITIES',
                    style: TextStyle(
                        color: Colors.white54,
                        fontSize: 11.5,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 1.2)),
              ),
            ),
          Expanded(
            child: items.isEmpty && !_searching
                ? const Center(
                    child: Text('Kono city paowa gelo na',
                        style: TextStyle(color: Colors.white54)),
                  )
                : ListView.builder(
                    itemCount: items.length,
                    itemBuilder: (context, i) {
                      final p = items[i];
                      return ListTile(
                        leading: const Icon(Icons.place, color: Colors.white60),
                        title: Text(p.name,
                            style: const TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.w600)),
                        subtitle: Text(
                          [
                            if (p.admin1 != null && p.admin1 != p.name)
                              p.admin1!,
                            if (p.country != null) p.country!,
                            '${p.latitude.toStringAsFixed(2)}, ${p.longitude.toStringAsFixed(2)}',
                          ].join(' • '),
                          style: const TextStyle(color: Colors.white54),
                        ),
                        onTap: () => Navigator.of(context).pop(p),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}
