import 'dart:math';
import 'dart:typed_data';

/// YIN 音高偵測。先降取樣一半以節省運算。
class PitchDetector {
  final int sampleRate;
  static const _minHz = 27.0, _maxHz = 500.0;
  static const _threshold = 0.15, _startGate = 0.005, _holdGate = 0.0025;
  static const _fallback = 0.25;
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
    if (sqrt(energy / n) < (sustaining ? _holdGate : _startGate)) return null;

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

    // 沒有低於門檻的週期時 (撥弦瞬間、尾音)，退而取最小值
    var best = tauMin;
    for (var tau = tauMin + 1; tau < tauMax - 1; tau++) {
      if (d[tau] < d[best]) best = tau;
    }
    final limit = d[best] < _threshold ? _threshold : _fallback;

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
    return null;
  }
}
