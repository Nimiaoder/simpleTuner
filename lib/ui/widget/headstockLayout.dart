import 'dart:math';
import 'dart:ui';

/// 計算琴頭、弦鈕、琴弦的座標。
/// 單側 (in-line) 琴頭的弦柱呈斜線排列；雙側琴頭分列左右。
class HeadstockLayout {
  final Size size;
  final int stringCount;
  final int leftCount;
  HeadstockLayout(this.size, this.stringCount, this.leftCount);

  int get _rows => max(leftCount, stringCount - leftCount);

  double get _maxNutY => size.height * 0.84;

  bool get isInLine => leftCount == 0 || leftCount == stringCount;

  /// 單側琴頭的方向：1 = 弦鈕在左，-1 = 弦鈕在右 (鏡像)
  double get side => leftCount == 0 ? -1 : 1;

  double get centerX => size.width * (isInLine ? 0.5 + 0.12 * side : 0.5);
  double get neckHalf => min(size.width * 0.09, 36);
  /// 弦鈕間距設上限，避免琴頭過長
  double get step => min((_maxNutY - 36) * 0.85 / _rows, 46);

  /// 琴頭在可用空間內垂直置中
  double get top => 6 + (_maxNutY - 36 - step * _rows) / 2;
  double get nutY => top + step * _rows + 30;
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
