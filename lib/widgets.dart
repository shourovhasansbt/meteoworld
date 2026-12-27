import 'dart:math' as math;

import 'package:flutter/material.dart';

/// WMO weather code -> icon + label.
({IconData icon, String label, Color color}) weatherInfo(int? code, bool isDay) {
  switch (code) {
    case 0:
      return (
        icon: isDay ? Icons.wb_sunny : Icons.nightlight_round,
        label: 'Clear sky',
        color: const Color(0xFFFFD54F)
      );
    case 1:
      return (
        icon: isDay ? Icons.wb_sunny_outlined : Icons.nights_stay_outlined,
        label: 'Mainly clear',
        color: const Color(0xFFFFE082)
      );
    case 2:
      return (
        icon: Icons.cloud_queue,
        label: 'Partly cloudy',
        color: const Color(0xFFB0BEC5)
      );
    case 3:
      return (icon: Icons.cloud, label: 'Overcast', color: const Color(0xFF90A4AE));
    case 45:
    case 48:
      return (icon: Icons.foggy, label: 'Fog', color: const Color(0xFFB0BEC5));
    case 51:
    case 53:
    case 55:
      return (
        icon: Icons.grain,
        label: 'Drizzle',
        color: const Color(0xFF81D4FA)
      );
    case 56:
    case 57:
      return (
        icon: Icons.ac_unit,
        label: 'Freezing drizzle',
        color: const Color(0xFFB3E5FC)
      );
    case 61:
      return (
        icon: Icons.water_drop_outlined,
        label: 'Light rain',
        color: const Color(0xFF4FC3F7)
      );
    case 63:
      return (icon: Icons.water_drop, label: 'Rain', color: const Color(0xFF29B6F6));
    case 65:
      return (
        icon: Icons.umbrella,
        label: 'Heavy rain',
        color: const Color(0xFF0288D1)
      );
    case 66:
    case 67:
      return (
        icon: Icons.ac_unit,
        label: 'Freezing rain',
        color: const Color(0xFF81D4FA)
      );
    case 71:
    case 73:
    case 75:
    case 77:
      return (icon: Icons.snowing, label: 'Snow', color: const Color(0xFFE1F5FE));
    case 80:
    case 81:
    case 82:
      return (
        icon: Icons.shower,
        label: 'Rain showers',
        color: const Color(0xFF29B6F6)
      );
    case 85:
    case 86:
      return (
        icon: Icons.snowing,
        label: 'Snow showers',
        color: const Color(0xFFE1F5FE)
      );
    case 95:
      return (
        icon: Icons.thunderstorm,
        label: 'Thunderstorm',
        color: const Color(0xFFFFB74D)
      );
    case 96:
    case 99:
      return (
        icon: Icons.thunderstorm,
        label: 'Thunderstorm + hail',
        color: const Color(0xFFFF8A65)
      );
    default:
      return (
        icon: Icons.cloud_outlined,
        label: 'Weather',
        color: const Color(0xFFB0BEC5)
      );
  }
}

String compass(double? deg) {
  if (deg == null) return '--';
  const dirs = ['N', 'NE', 'E', 'SE', 'S', 'SW', 'W', 'NW'];
  return dirs[((deg % 360) / 45).round() % 8];
}

String fmt(double? v, {int digits = 0, String unit = ''}) {
  if (v == null) return '--';
  return '${v.toStringAsFixed(digits)}$unit';
}

/// US AQI category.
({String label, Color color}) aqiInfo(double? aqi) {
  if (aqi == null) return (label: 'No data', color: Colors.grey);
  if (aqi <= 50) return (label: 'Good', color: const Color(0xFF00E676));
  if (aqi <= 100) return (label: 'Moderate', color: const Color(0xFFFFEB3B));
  if (aqi <= 150) {
    return (label: 'Unhealthy for sensitive groups', color: const Color(0xFFFF9800));
  }
  if (aqi <= 200) return (label: 'Unhealthy', color: const Color(0xFFF44336));
  if (aqi <= 300) return (label: 'Very unhealthy', color: const Color(0xFF9C27B0));
  return (label: 'Hazardous', color: const Color(0xFF880E4F));
}

class SectionCard extends StatelessWidget {
  final String title;
  final IconData icon;
  final Widget child;
  const SectionCard(
      {super.key, required this.title, required this.icon, required this.child});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.fromLTRB(16, 10, 16, 0),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.10),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.white.withValues(alpha: 0.14)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(children: [
            Icon(icon, color: Colors.white70, size: 18),
            const SizedBox(width: 8),
            Text(title.toUpperCase(),
                style: const TextStyle(
                    color: Colors.white70,
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 1.2)),
          ]),
          const SizedBox(height: 12),
          child,
        ],
      ),
    );
  }
}

class StatTile extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final String? sub;
  const StatTile(
      {super.key,
      required this.icon,
      required this.label,
      required this.value,
      this.sub});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.07),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Row(children: [
            Icon(icon, size: 15, color: Colors.white60),
            const SizedBox(width: 5),
            Expanded(
              child: Text(label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(color: Colors.white60, fontSize: 11.5)),
            ),
          ]),
          const SizedBox(height: 6),
          Text(value,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                  color: Colors.white,
                  fontSize: 19,
                  fontWeight: FontWeight.w700)),
          if (sub != null)
            Text(sub!,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(color: Colors.white54, fontSize: 11)),
        ],
      ),
    );
  }
}

/// Simple smooth line chart (custom painter, no extra dependency).
class LineChart extends StatelessWidget {
  final List<double?> values;
  final List<String> labels;
  final Color color;
  final String unit;
  const LineChart({
    super.key,
    required this.values,
    required this.labels,
    this.color = const Color(0xFFFFD54F),
    this.unit = '°',
  });

  @override
  Widget build(BuildContext context) {
    final clean = values.whereType<double>().toList();
    if (clean.length < 2) {
      return const Text('No chart data',
          style: TextStyle(color: Colors.white54));
    }
    return SizedBox(
      height: 150,
      child: CustomPaint(
        size: Size.infinite,
        painter: _LinePainter(values, labels, color, unit),
      ),
    );
  }
}

class _LinePainter extends CustomPainter {
  final List<double?> values;
  final List<String> labels;
  final Color color;
  final String unit;
  _LinePainter(this.values, this.labels, this.color, this.unit);

  @override
  void paint(Canvas canvas, Size size) {
    final clean = values.whereType<double>().toList();
    var minV = clean.reduce(math.min);
    var maxV = clean.reduce(math.max);
    if (maxV - minV < 1) {
      maxV += 0.5;
      minV -= 0.5;
    }
    const padTop = 22.0, padBottom = 24.0, padX = 8.0;
    final w = size.width - padX * 2;
    final h = size.height - padTop - padBottom;
    Offset point(int i, double v) => Offset(
          padX + w * i / (values.length - 1),
          padTop + h * (1 - (v - minV) / (maxV - minV)),
        );

    final path = Path();
    var started = false;
    for (var i = 0; i < values.length; i++) {
      final v = values[i];
      if (v == null) continue;
      final p = point(i, v);
      if (!started) {
        path.moveTo(p.dx, p.dy);
        started = true;
      } else {
        path.lineTo(p.dx, p.dy);
      }
    }
    // Area fill
    final area = Path.from(path)
      ..lineTo(padX + w, padTop + h)
      ..lineTo(padX, padTop + h)
      ..close();
    canvas.drawPath(
        area,
        Paint()
          ..shader = LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              color.withValues(alpha: 0.35),
              color.withValues(alpha: 0.02)
            ],
          ).createShader(Rect.fromLTWH(0, padTop, size.width, h)));
    canvas.drawPath(
        path,
        Paint()
          ..color = color
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2.5
          ..strokeJoin = StrokeJoin.round);

    final step = math.max(1, values.length ~/ 6);
    for (var i = 0; i < values.length; i += step) {
      final v = values[i];
      if (v == null) continue;
      final p = point(i, v);
      canvas.drawCircle(p, 3, Paint()..color = color);
      _text(canvas, '${v.toStringAsFixed(0)}$unit', Offset(p.dx, p.dy - 16),
          11, Colors.white, FontWeight.w700);
      if (i < labels.length) {
        _text(canvas, labels[i], Offset(p.dx, padTop + h + 12), 10,
            Colors.white54, FontWeight.normal);
      }
    }
  }

  void _text(Canvas canvas, String s, Offset center, double fontSize,
      Color color, FontWeight weight) {
    final tp = TextPainter(
      text: TextSpan(
          text: s,
          style: TextStyle(color: color, fontSize: fontSize, fontWeight: weight)),
      textDirection: TextDirection.ltr,
    )..layout();
    tp.paint(canvas, Offset(center.dx - tp.width / 2, center.dy - tp.height / 2));
  }

  @override
  bool shouldRepaint(covariant _LinePainter old) =>
      old.values != values || old.color != color;
}

/// AQI gauge: gradient bar with marker.
class AqiGauge extends StatelessWidget {
  final double? aqi;
  const AqiGauge({super.key, required this.aqi});

  @override
  Widget build(BuildContext context) {
    final v = (aqi ?? 0).clamp(0, 500).toDouble();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        LayoutBuilder(builder: (context, c) {
          final x = c.maxWidth * (v / 500);
          return Stack(
            clipBehavior: Clip.none,
            children: [
              Container(
                height: 12,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(6),
                  gradient: const LinearGradient(colors: [
                    Color(0xFF00E676),
                    Color(0xFFFFEB3B),
                    Color(0xFFFF9800),
                    Color(0xFFF44336),
                    Color(0xFF9C27B0),
                    Color(0xFF880E4F),
                  ]),
                ),
              ),
              Positioned(
                left: (x - 9).clamp(0, c.maxWidth - 18).toDouble(),
                top: -3,
                child: Container(
                  width: 18,
                  height: 18,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    shape: BoxShape.circle,
                    border: Border.all(color: Colors.black38, width: 2),
                  ),
                ),
              ),
            ],
          );
        }),
        const SizedBox(height: 6),
        const Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text('0', style: TextStyle(color: Colors.white54, fontSize: 10)),
            Text('100', style: TextStyle(color: Colors.white54, fontSize: 10)),
            Text('200', style: TextStyle(color: Colors.white54, fontSize: 10)),
            Text('300', style: TextStyle(color: Colors.white54, fontSize: 10)),
            Text('500', style: TextStyle(color: Colors.white54, fontSize: 10)),
          ],
        ),
      ],
    );
  }
}

/// Loading skeleton placeholder.
class Skeleton extends StatefulWidget {
  const Skeleton({super.key});
  @override
  State<Skeleton> createState() => _SkeletonState();
}

class _SkeletonState extends State<Skeleton>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
      vsync: this, duration: const Duration(milliseconds: 1100))
    ..repeat(reverse: true);

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _c,
      builder: (context, _) {
        final alpha = 0.06 + _c.value * 0.10;
        Widget box(double h) => Container(
              height: h,
              margin: const EdgeInsets.fromLTRB(16, 12, 16, 0),
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: alpha),
                borderRadius: BorderRadius.circular(20),
              ),
            );
        return ListView(
          physics: const NeverScrollableScrollPhysics(),
          children: [box(190), box(120), box(170), box(170), box(140)],
        );
      },
    );
  }
}
