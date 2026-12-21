import 'dart:math';

/// 目前的收音狀態 (供診斷畫面顯示)
class InputStats {
  final double rms, floor, gate;
  const InputStats(this.rms, this.floor, this.gate);
  static const empty = InputStats(0, 0, 0);

  static double _db(double value) => 20 * log(max(value, 1e-5)) / ln10;

  double get levelDb => _db(rms);
  double get floorDb => _db(floor);
  double get gateDb => _db(gate);
  bool get passesGate => gate > 0 && rms >= gate;
}
