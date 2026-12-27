import 'package:flutter_test/flutter_test.dart';
import 'package:meteoworld/models.dart';
import 'package:meteoworld/widgets.dart';

void main() {
  test('Place label joins name, admin and country', () {
    const p = Place(
      name: 'Dhaka',
      admin1: 'Dhaka Division',
      country: 'Bangladesh',
      latitude: 23.71,
      longitude: 90.41,
    );
    expect(p.label, 'Dhaka, Dhaka Division, Bangladesh');
  });

  test('AQI categories', () {
    expect(aqiInfo(30).label, 'Good');
    expect(aqiInfo(180).label, 'Unhealthy');
    expect(aqiInfo(400).label, 'Hazardous');
  });

  test('compass directions', () {
    expect(compass(0), 'N');
    expect(compass(90), 'E');
    expect(compass(225), 'SW');
  });
}
