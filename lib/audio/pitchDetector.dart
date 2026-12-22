import 'dart:math';
import 'dart:typed_data';
import '../model/inputStats.dart';

/// YIN 音高偵測。先降取樣一半以節省運算。
class PitchDetector {
  final int sampleRate;
  static const _minHz = 27.0, _maxHz = 500.0;
  /// 週期清晰度門檻 (越小越嚴格)：起音要求嚴格以排除雜音，持續中放寬以保留尾音
  static const _startClarity = 0.12, _sustainClarity = 0.25;

  /// 音量下限，實際門檻會依環境底噪自動調整
  static const _startGate = 0.0006, _holdGate = 0.0003;

  /// 門檻上限：環境再吵，近距離撥弦也一定能通過
  static const _maxGate = 0.007;
  double _floor = double.infinity;

  /// 最近一個區塊的收音狀態
  InputStats stats = InputStats.empty;

  void resetNoiseFloor() => _floor = double.infinity;
  PitchDetector(this.sampleRate);

  /// 回傳頻率 (Hz)；太小聲或無法判斷時回傳 null
  /// [sustaining] 為 true 代表正在追蹤一個音，用較低門檻保留尾音
  double? detect(Float64List input, {bool sustaining = false}) {
    final n = input.length ~/ 2;
    final x = Float64List(n);
    var mean = 0.0;
    for (var i = 0; i < n; i++) {
      x[i] = (input[2 * i] + input[2 * i + 1]) / 2;
      mean += x[i];
    }
    mean /= n;
    var energy = 0.0;
    for (var i = 0; i < n; i++) {
      x[i] -= mean;
      energy += x[i] * x[i];
    }
    final rms = sqrt(energy / n);
    if (rms < _floor) _floor = rms;
    final gate = min(
        sustaining ? max(_floor * 1.6, _holdGate) : max(_floor * 3, _startGate), _maxGate);
    stats = InputStats(rms, _floor, gate);
    if (rms < gate) return _reject(rms);

    final rate = sampleRate / 2;
    final tauMin = (rate / _maxHz).floor();
    final tauMax = min((rate / _minHz).ceil(), n ~/ 2);
    final window = n - tauMax;

    // 累積平均正規化差分函數
    final d = Float64List(tauMax)..[0] = 1;
    var sum = 0.0;
    for (var tau = 1; tau < tauMax; tau++) {
      var diff = 0.0;
      for (var i = 0; i < window; i++) {
        final delta = x[i] - x[i + tau];
        diff += delta * delta;
      }
      sum += diff;
      d[tau] = sum == 0 ? 1 : diff * tau / sum;
    }

    final limit = sustaining ? _sustainClarity : _startClarity;

    for (var tau = tauMin; tau < tauMax - 1; tau++) {
      if (d[tau] >= limit) continue;
      while (tau + 1 < tauMax - 1 && d[tau + 1] < d[tau]) {
        tau++;
      }
      // 拋物線內插提高精度
      final a = d[tau - 1], b = d[tau], c = d[tau + 1];
      final denom = a - 2 * b + c;
      final shift = denom == 0 ? 0.0 : (a - c) / (2 * denom);
      return rate / (tau + shift);
    }
    return _reject(rms);
  }

  /// 判定為非琴弦聲時，讓底噪估計緩慢跟上目前音量
  double? _reject(double rms) {
    _floor += (rms - _floor) * 0.01;
    return null;
  }
}
