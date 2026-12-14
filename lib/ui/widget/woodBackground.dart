import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// 淺色木紋背景
class WoodBackground extends StatelessWidget {
  final Widget child;
  const WoodBackground({super.key, required this.child});

  @override
  Widget build(BuildContext context) => AnnotatedRegion<SystemUiOverlayStyle>(
        value: SystemUiOverlayStyle.dark, // 淺色背景用深色狀態列圖示
        child: Stack(children: [
          Positioned.fill(child: RepaintBoundary(child: CustomPaint(painter: _WoodPainter()))),
          Positioned.fill(child: child),
        ]),
      );
}

class _WoodPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    canvas.drawRect(
        rect,
        Paint()
          ..shader = const LinearGradient(
            colors: [Color(0xFFEBD3AE), Color(0xFFF3E0C0), Color(0xFFE6CBA2)],
          ).createShader(rect));

    // 兩道木板接縫
    final seam = Paint()
      ..color = const Color(0x2E8A5A2B)
      ..strokeWidth = 1.5;
    for (final x in [size.width / 3, size.width * 2 / 3]) {
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), seam);
    }

    // 少量、淡淡的直向木紋
    final grain = Paint()
      ..color = const Color(0x1F8A5A2B)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.2;
    for (var i = 0; i < 9; i++) {
      final x = size.width * (i + 0.5) / 9;
      final path = Path()..moveTo(x, 0);
      for (var y = 0.0; y <= size.height + 20; y += 20) {
        path.lineTo(x + sin(y / 110 + i * 1.7) * 6, y);
      }
      canvas.drawPath(path, grain);
    }
  }

  @override
  bool shouldRepaint(_WoodPainter old) => false;
}
