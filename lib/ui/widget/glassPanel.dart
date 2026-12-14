import 'dart:ui';
import 'package:flutter/material.dart';

/// 液態玻璃風格面板：背景模糊 + 半透明 + 反光邊框
class GlassPanel extends StatelessWidget {
  final Widget child;
  const GlassPanel({super.key, required this.child});

  @override
  Widget build(BuildContext context) => ClipRRect(
        borderRadius: BorderRadius.circular(28),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 8, sigmaY: 8),
          child: CustomPaint(
            foregroundPainter: _RimPainter(),
            child: DecoratedBox(
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [Color(0x47FFFFFF), Color(0x1AFFFFFF), Color(0x2EFFFFFF)],
                ),
              ),
              child: Material(
                type: MaterialType.transparency,
                child: Padding(padding: const EdgeInsets.all(8), child: child),
              ),
            ),
          ),
        ),
      );
}

class _RimPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    canvas.drawRRect(
        RRect.fromRectAndRadius(rect.deflate(0.7), const Radius.circular(27.3)),
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.4
          ..shader = const LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0x80FFFFFF), Color(0x1A8A5A2B), Color(0x59FFFFFF)],
          ).createShader(rect));
  }

  @override
  bool shouldRepaint(_RimPainter old) => false;
}
