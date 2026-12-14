import 'dart:math';
import 'dart:ui';

/// 計算琴頭、旋鈕、琴弦的座標
class HeadstockLayout {
  final Size size;
  final int stringCount;
  final int leftCount;
  HeadstockLayout(this.size, this.stringCount, this.leftCount);

  double get headHalf => min(size.width * 0.16, 70);
  double get pegLeftX => size.width / 2 - headHalf - 16;
  double get pegRightX => size.width / 2 + headHalf + 16;
  double get nutY => size.height * 0.80;
  double get _step => (nutY - 16) / max(leftCount, stringCount - leftCount);
  double get chipHeight => min(_step - 2, 44);

  bool isLeft(int index) => index < leftCount;

  /// 靠近弦枕的旋鈕接外側的弦，避免琴弦交叉
  Offset peg(int index) {
    final order = isLeft(index) ? index : stringCount - 1 - index;
    return Offset(isLeft(index) ? pegLeftX : pegRightX, nutY - _step * (order + 0.5));
  }

  double stringX(int index) {
    final neck = headHalf * 1.4;
    return size.width / 2 - neck / 2 + neck * (index + 0.5) / stringCount;
  }
}
