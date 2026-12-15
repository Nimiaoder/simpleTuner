/// 過濾飄動的音高：琴弦的音高很穩定，人聲與雜音則會漂移。
/// 連續幾次相近才採用，並以中位數平滑。
class PitchStabilizer {
  static const _requiredFrames = 4, _smoothFrames = 3;
  static const _stableRatio = 0.025;

  final List<double> _recent = [];
  double _last = 0;
  int _stableHits = 0;

  /// 回傳平滑後的音高；尚未穩定時回傳 null
  double? add(double hz) {
    final close = _last > 0 && (hz / _last - 1).abs() < _stableRatio;
    _last = hz;
    _stableHits = close ? _stableHits + 1 : 1;
    if (!close) _recent.clear(); // 換音時丟掉舊資料
    _recent.add(hz);
    if (_recent.length > _smoothFrames) _recent.removeAt(0);
    if (_stableHits < _requiredFrames) return null;
    return (List.of(_recent)..sort())[_recent.length ~/ 2];
  }

  void reset() {
    _recent.clear();
    _last = 0;
    _stableHits = 0;
  }
}
