import 'dart:math';
import 'package:flutter/material.dart';
import '../../app/appColors.dart';
import '../../controller/tunerController.dart';

/// 半圓指針盤：最左 0 度 (-50 音分)、正上方 90 度 (準)、最右 180 度 (+50)
class NeedlePainter extends CustomPainter {
  final double cents;
  final Color color;
  final bool hasSignal;
  NeedlePainter(this.cents, this.color, this.hasSignal);

  static double _angle(double value) => (value + 50) / 100 * pi;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height - 8);
    final radius = min(size.width / 2 - 16, size.height - 16);
    Offset point(double value, double r) =>
        center + Offset(-cos(_angle(value)) * r, -sin(_angle(value)) * r);
    void sector(double from, double to, Color fill) => canvas.drawArc(
        Rect.fromCircle(center: center, radius: radius),
        pi + _angle(from),
        _angle(to) - _angle(from),
        true,
        Paint()..color = fill);

    const zone = TunerController.inTuneCents;
    final inZone = hasSignal && cents.abs() <= zone;
    sector(-zone, zone, AppColors.inTune.withAlpha(inZone ? 190 : 45));
    if (hasSignal && !inZone) sector(cents, 0, AppColors.offTune.withAlpha(95));

    for (var v = -50; v <= 50; v += 5) {
      canvas.drawLine(
          point(v.toDouble(), radius * (v % 25 == 0 ? 0.84 : 0.91)),
          point(v.toDouble(), radius),
          Paint()
            ..color = v.abs() <= zone ? AppColors.inTune : AppColors.ink.withAlpha(100)
            ..strokeWidth = v == 0 ? 4 : 2);
    }
    canvas.drawLine(
        center,
        point(cents, radius * 0.97),
        Paint()
          ..color = color
          ..strokeWidth = 4
          ..strokeCap = StrokeCap.round);
    canvas.drawCircle(center, 7, Paint()..color = color);
  }

  @override
  bool shouldRepaint(NeedlePainter old) =>
      old.cents != cents || old.color != color || old.hasSignal != hasSignal;
}
