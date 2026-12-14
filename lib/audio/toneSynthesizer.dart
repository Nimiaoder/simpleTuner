import 'dart:math';
import 'dart:typed_data';

/// 以 Karplus-Strong 演算法模擬撥弦聲 (16-bit 單聲道 WAV)
class ToneSynthesizer {
  static const _sampleRate = 44100;
  static const _seconds = 3.0;

  Uint8List createWav(double hz) => _toWav(_pluck(hz));

  Float64List _pluck(double hz) {
    final out = Float64List((_sampleRate * _seconds).round());

    // 回授濾波本身延遲 0.5 個取樣，先扣掉才不會走音
    final delay = _sampleRate / hz - 0.5;
    final whole = delay.floor();
    final fraction = delay - whole;

    // 激發訊號：柔化的雜訊，再以撥弦位置 (約 1/5 弦長) 做梳狀濾波
    final random = Random(7);
    final noise = Float64List(whole + 2);
    var low = 0.0;
    for (var i = 0; i < noise.length; i++) {
      low += 0.5 * (random.nextDouble() * 2 - 1 - low);
      noise[i] = low;
    }
    final pick = noise.length ~/ 5;
    for (var i = 0; i < noise.length; i++) {
      out[i] = noise[i] - noise[(i - pick) % noise.length];
    }

    // 每週期衰減，約 3.5 秒衰減 60 dB
    final decay = pow(0.001, 1 / (3.5 * hz)).toDouble();
    double delayed(int i) => out[i - whole] * (1 - fraction) + out[i - whole - 1] * fraction;
    for (var i = noise.length; i < out.length; i++) {
      final previous = i - whole - 2 >= 0 ? delayed(i - 1) : out[i - whole];
      out[i] = decay * 0.5 * (delayed(i) + previous);
    }
    return out;
  }

  Uint8List _toWav(Float64List samples) {
    final count = samples.length;
    final data = ByteData(44 + count * 2);
    void text(int offset, String value) {
      for (var i = 0; i < value.length; i++) {
        data.setUint8(offset + i, value.codeUnitAt(i));
      }
    }

    text(0, 'RIFF');
    data.setUint32(4, 36 + count * 2, Endian.little);
    text(8, 'WAVEfmt ');
    data.setUint32(16, 16, Endian.little);
    data.setUint16(20, 1, Endian.little); // PCM
    data.setUint16(22, 1, Endian.little); // 單聲道
    data.setUint32(24, _sampleRate, Endian.little);
    data.setUint32(28, _sampleRate * 2, Endian.little);
    data.setUint16(32, 2, Endian.little);
    data.setUint16(34, 16, Endian.little);
    text(36, 'data');
    data.setUint32(40, count * 2, Endian.little);

    var peak = 1e-9;
    for (final s in samples) {
      peak = max(peak, s.abs());
    }
    for (var i = 0; i < count; i++) {
      final fade = min(1.0, (count - i) / (_sampleRate * 0.2)); // 結尾淡出
      data.setInt16(44 + i * 2, (samples[i] / peak * fade * 0.95 * 32767).round(), Endian.little);
    }
    return data.buffer.asUint8List();
  }
}
