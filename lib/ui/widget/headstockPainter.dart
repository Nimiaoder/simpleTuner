import 'package:flutter/material.dart';
import '../../app/appColors.dart';
import 'headstockLayout.dart';
import 'headstockShape.dart';

class HeadstockPainter extends CustomPainter {
  final HeadstockLayout layout;
  final int activeString;
  final Color activeColor;
  HeadstockPainter(this.layout, this.activeString, this.activeColor);

  static const _chrome = [Color(0xFFF4F6F8), Color(0xFF8D969E), Color(0xFFD5DADF)];

  Paint _metal(Rect rect) => Paint()
    ..shader = const LinearGradient(
            begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: _chrome)
        .createShader(rect);

  @override
  void paint(Canvas canvas, Size size) {
    _paintNeck(canvas, size);
    _paintShafts(canvas);
    _paintHead(canvas);
    _paintStrings(canvas, size);
  }

  void _paintNeck(Canvas canvas, Size size) {
    final c = layout.centerX, half = layout.neckHalf, nut = layout.nutY;
    canvas.drawRect(Rect.fromLTRB(c - half, nut, c + half, size.height),
        Paint()..color = AppColors.rosewood);
    final fret = Paint()
      ..color = const Color(0xFFB8BEC4)
      ..strokeWidth = 2.5;
    for (var y = nut + 30; y < size.height; y += 30) {
      canvas.drawLine(Offset(c - half, y), Offset(c + half, y), fret);
    }
  }

  /// 弦鈕與轉軸 (畫在琴頭下層)
  void _paintShafts(Canvas canvas) {
    for (var i = 0; i < layout.stringCount; i++) {
      final post = layout.post(i), button = layout.button(i);
      canvas.drawLine(
          post,
          button,
          Paint()
            ..color = const Color(0xFFAAB2BA)
            ..strokeWidth = 5);
      final rect = Rect.fromCenter(
          center: button, width: 15, height: (layout.step * 0.6).clamp(14, 28).toDouble());
      canvas.drawOval(rect, _metal(rect));
      if (i == activeString) {
        canvas.drawOval(
            rect.inflate(2),
            Paint()
              ..color = activeColor
              ..style = PaintingStyle.stroke
              ..strokeWidth = 3);
      }
    }
  }

  void _paintHead(Canvas canvas) {
    final path = HeadstockShape().create(layout);
    canvas.drawShadow(path, Colors.black, 6, false);
    canvas.drawPath(
        path,
        Paint()
          ..shader = const LinearGradient(
                  colors: [Color(0xFFC39A5F), AppColors.maple, Color(0xFFB98D52)])
              .createShader(path.getBounds()));
    canvas.drawPath(
        path,
        Paint()
          ..color = const Color(0xFF6B4A2B)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2);
  }

  void _paintStrings(Canvas canvas, Size size) {
    final c = layout.centerX, half = layout.neckHalf, nut = layout.nutY;
    canvas.drawRect(Rect.fromLTRB(c - half, nut - 3, c + half, nut + 3),
        Paint()..color = const Color(0xFFF3EEDF));
    for (var i = 0; i < layout.stringCount; i++) {
      final post = layout.post(i), x = layout.stringX(i);
      final active = i == activeString;
      final washer = Rect.fromCircle(center: post, radius: 8);
      canvas.drawCircle(post, 8, _metal(washer));
      final path = Path()
        ..moveTo(x, size.height)
        ..lineTo(x, nut)
        ..lineTo(post.dx, post.dy);
      final width = 1 + (layout.stringCount - i) * 0.4;
      final line = Paint()..style = PaintingStyle.stroke;
      if (active) {
        canvas.drawPath(
            path,
            line
              ..color = activeColor.withAlpha(90)
              ..strokeWidth = width + 7);
      }
      canvas.drawPath(
          path,
          line
            ..color = active ? activeColor : const Color(0xFF55585C)
            ..strokeWidth = width);
      canvas.drawCircle(post, 3, Paint()..color = active ? activeColor : const Color(0xFF4B5055));
    }
  }

  @override
  bool shouldRepaint(HeadstockPainter old) => true;
}
