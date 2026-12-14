import 'dart:ui';
import 'headstockLayout.dart';

/// 琴頭外型輪廓
class HeadstockShape {
  Path create(HeadstockLayout layout) =>
      layout.isInLine ? _inLine(layout) : _symmetric(layout);

  /// 單側琴頭：斜向弦鈕邊 + 頂端圓弧琴首
  Path _inLine(HeadstockLayout l) {
    final nut = l.nutY, step = l.step, top = HeadstockLayout.top;
    double x(double units) => l.centerX + l.side * l.neckHalf * units;
    final topPostY = nut - step * (l.stringCount - 0.3);
    return Path()
      ..moveTo(x(-1), nut)
      ..quadraticBezierTo(x(-1.05), nut - step * 0.3, x(-1.45), nut - step * 0.7)
      ..lineTo(x(-0.25), topPostY)
      ..cubicTo(x(-0.1), top - 4, x(1.8), top - 4, x(1.8), top + step * 0.9)
      ..cubicTo(x(1.8), top + step * 1.7, x(1.0), top + step * 1.5, x(0.95), top + step * 2.4)
      ..quadraticBezierTo(x(0.9), nut - step, x(1), nut)
      ..close();
  }

  /// 雙側琴頭：上寬下窄 + 頂端雙弧 (open book)
  Path _symmetric(HeadstockLayout l) {
    final c = l.centerX, n = l.neckHalf, nut = l.nutY;
    const top = HeadstockLayout.top;
    return Path()
      ..moveTo(c - n, nut)
      ..cubicTo(c - n, nut - 20, c - n * 1.5, nut - 16, c - n * 1.5, nut - 44)
      ..lineTo(c - n * 1.75, top + 16)
      ..quadraticBezierTo(c - n * 0.8, top - 6, c, top + 14)
      ..quadraticBezierTo(c + n * 0.8, top - 6, c + n * 1.75, top + 16)
      ..lineTo(c + n * 1.5, nut - 44)
      ..cubicTo(c + n * 1.5, nut - 16, c + n, nut - 20, c + n, nut)
      ..close();
  }
}
