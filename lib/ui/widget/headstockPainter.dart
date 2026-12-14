import 'package:flutter/material.dart';
import '../../app/appColors.dart';
import 'headstockLayout.dart';

class HeadstockPainter extends CustomPainter {
  final HeadstockLayout layout;
  final int activeString;
  final Color activeColor;
  HeadstockPainter(this.layout, this.activeString, this.activeColor);

  @override
  void paint(Canvas canvas, Size size) {
    final cx = size.width / 2, half = layout.headHalf, nut = layout.nutY;
    final wood = Paint()..color = AppColors.maple;
    canvas.drawRRect(
        RRect.fromLTRBAndCorners(cx - half, 4, cx + half, nut,
            topLeft: const Radius.circular(40), topRight: const Radius.circular(40)),
        wood);
    // 指板與琴衍
    canvas.drawRect(Rect.fromLTRB(cx - half * 0.75, nut, cx + half * 0.75, size.height),
        Paint()..color = AppColors.rosewood);
    final fret = Paint()
      ..color = Colors.white54
      ..strokeWidth = 2;
    for (var y = nut + 32; y < size.height; y += 32) {
      canvas.drawLine(Offset(cx - half * 0.75, y), Offset(cx + half * 0.75, y), fret);
    }
    canvas.drawRect(Rect.fromLTRB(cx - half * 0.75, nut - 3, cx + half * 0.75, nut + 3),
        Paint()..color = Colors.white);

    for (var i = 0; i < layout.stringCount; i++) {
      final peg = layout.peg(i), x = layout.stringX(i);
      final active = i == activeString;
      final line = Paint()
        ..color = active ? activeColor : const Color(0xFF6E747A)
        ..strokeWidth = (active ? 2.0 : 0) + 1 + (layout.stringCount - i) * 0.45
        ..style = PaintingStyle.stroke;
      if (active) {
        canvas.drawLine(Offset(x, nut), Offset(x, size.height),
            Paint()
              ..color = activeColor.withAlpha(90)
              ..strokeWidth = 10);
      }
      canvas.drawPath(
          Path()
            ..moveTo(x, size.height)
            ..lineTo(x, nut)
            ..lineTo(peg.dx, peg.dy),
          line);
      canvas.drawCircle(peg, 9, Paint()..color = active ? activeColor : Colors.blueGrey.shade200);
    }
  }

  @override
  bool shouldRepaint(HeadstockPainter old) => true;
}
