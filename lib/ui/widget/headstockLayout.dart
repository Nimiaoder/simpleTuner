import 'dart:math';
import 'dart:ui';

/// 計算琴頭、弦鈕、琴弦的座標。
/// 單側 (in-line) 琴頭的弦柱呈斜線排列；雙側琴頭分列左右。
class HeadstockLayout {
  final Size size;
  final int stringCount;
  final int leftCount;
  HeadstockLayout(this.size, this.stringCount, this.leftCount);

  static const top = 6.0;

  bool get isInLine => leftCount == 0 || leftCount == stringCount;

  /// 單側琴頭的方向：1 = 弦鈕在左，-1 = 弦鈕在右 (鏡像)
  double get side => leftCount == 0 ? -1 : 1;

  double get centerX => size.width * (isInLine ? 0.5 + 0.12 * side : 0.5);
  double get neckHalf => min(size.width * 0.1, 42);
  double get nutY => size.height * 0.84;
  double get step => (nutY - top - 30) / max(leftCount, stringCount - leftCount);
  double get chipHeight => min(step - 2, 44);

  bool isLeft(int index) => index < leftCount;

  /// 靠近弦枕的弦鈕接外側的弦，避免琴弦交叉
  int _order(int index) => isLeft(index) ? index : stringCount - 1 - index;

  /// 弦柱 (繞弦的位置)
  Offset post(int index) {
    final order = _order(index);
    final y = nutY - step * (order + 0.7);
    if (isInLine) {
      final x = -1.0 + 1.2 * order / (stringCount - 1);
      return Offset(centerX + side * neckHalf * x, y);
    }
    return Offset(centerX + (isLeft(index) ? -1 : 1) * neckHalf * 1.15, y);
  }

  /// 伸出琴頭外的弦鈕
  Offset button(int index) {
    final p = post(index);
    final direction = isLeft(index) ? -1 : 1;
    if (isInLine) return Offset(p.dx + direction * neckHalf, p.dy);
    return Offset(centerX + direction * (neckHalf * 1.7 + 14), p.dy);
  }

  double stringX(int index) =>
      centerX - neckHalf * 0.8 + neckHalf * 1.6 * index / (stringCount - 1);
}
