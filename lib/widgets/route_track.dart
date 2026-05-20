import 'dart:math';

import 'package:flutter/material.dart';

import '../models/travel_models.dart';

class RouteTrack extends StatelessWidget {
  const RouteTrack({
    required this.route,
    required this.accent,
    super.key,
  });

  final CityRoute route;
  final Color accent;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: const Color(0xD6080D12),
        border: Border.all(color: accent.withOpacity(0.42)),
        borderRadius: BorderRadius.circular(8),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(8),
        child: CustomPaint(
          painter: _RouteTrackPainter(route: route, accent: accent),
          child: Stack(
            children: [
              Positioned(
                left: 18,
                top: 16,
                child: _TelemetryPill(icon: Icons.ssid_chart_rounded, label: 'TRACK ${route.seed}'),
              ),
              Positioned(
                right: 18,
                top: 16,
                child: _TelemetryPill(icon: Icons.navigation_rounded, label: '${route.stops.length} DURAK'),
              ),
              Positioned(
                left: 18,
                right: 18,
                bottom: 16,
                child: Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: route.tags.map((tag) => _Tag(label: tag)).toList(),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _RouteTrackPainter extends CustomPainter {
  _RouteTrackPainter({required this.route, required this.accent});

  final CityRoute route;
  final Color accent;

  @override
  void paint(Canvas canvas, Size size) {
    final random = Random(route.seed);
    final gridPaint = Paint()
      ..color = const Color(0xFF1C2733).withOpacity(0.65)
      ..strokeWidth = 1;

    for (var x = 0.0; x < size.width; x += 38) {
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), gridPaint);
    }
    for (var y = 0.0; y < size.height; y += 34) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), gridPaint);
    }

    final points = <Offset>[];
    final stopCount = max(route.stops.length, 4);
    for (var i = 0; i < stopCount; i++) {
      final progress = i / (stopCount - 1);
      final wave = sin(progress * pi * 2 + route.seed) * 0.2;
      final x = 52 + progress * (size.width - 104);
      final y = size.height * (0.5 + wave) + (random.nextDouble() - 0.5) * size.height * 0.24;
      points.add(Offset(x, y.clamp(72, size.height - 72).toDouble()));
    }

    final path = Path()..moveTo(points.first.dx, points.first.dy);
    for (var i = 1; i < points.length; i++) {
      final previous = points[i - 1];
      final current = points[i];
      final control = Offset(
        (previous.dx + current.dx) / 2,
        previous.dy + (i.isEven ? -72 : 72),
      );
      path.quadraticBezierTo(control.dx, control.dy, current.dx, current.dy);
    }

    final glowPaint = Paint()
      ..color = accent.withOpacity(0.28)
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..strokeWidth = 18
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 12);
    canvas.drawPath(path, glowPaint);

    final roadPaint = Paint()
      ..shader = LinearGradient(colors: [accent, Colors.white, accent]).createShader(Offset.zero & size)
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..strokeWidth = 7;
    canvas.drawPath(path, roadPaint);

    final innerPaint = Paint()
      ..color = const Color(0xFF06090D)
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..strokeWidth = 2;
    canvas.drawPath(path, innerPaint);

    for (var i = 0; i < points.length; i++) {
      final point = points[i];
      final isFinish = i == points.length - 1;
      canvas.drawCircle(point, isFinish ? 15 : 12, Paint()..color = const Color(0xFF05070A));
      canvas.drawCircle(
        point,
        isFinish ? 13 : 10,
        Paint()
          ..color = isFinish ? Colors.white : accent
          ..style = PaintingStyle.stroke
          ..strokeWidth = 3,
      );

      final textPainter = TextPainter(
        text: TextSpan(
          text: isFinish ? 'F' : '${i + 1}',
          style: TextStyle(color: isFinish ? Colors.white : accent, fontWeight: FontWeight.w900, fontSize: 12),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      textPainter.paint(canvas, point - Offset(textPainter.width / 2, textPainter.height / 2));
    }
  }

  @override
  bool shouldRepaint(covariant _RouteTrackPainter oldDelegate) {
    return oldDelegate.route.id != route.id || oldDelegate.accent != accent;
  }
}

class _TelemetryPill extends StatelessWidget {
  const _TelemetryPill({required this.icon, required this.label});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: const Color(0xCC05070A),
        border: Border.all(color: const Color(0xFF263241)),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 15, color: const Color(0xFFC9D3DE)),
            const SizedBox(width: 6),
            Text(label, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w900)),
          ],
        ),
      ),
    );
  }
}

class _Tag extends StatelessWidget {
  const _Tag({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: const Color(0xCC101720),
        border: Border.all(color: const Color(0xFF263241)),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 6),
        child: Text(label, style: const TextStyle(fontSize: 12, color: Color(0xFFC9D3DE))),
      ),
    );
  }
}
