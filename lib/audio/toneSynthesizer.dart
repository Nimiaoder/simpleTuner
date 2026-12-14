import 'dart:math';
import 'dart:typed_data';

/// 合成標準音 (16-bit 單聲道 WAV)。
/// 加入泛音，讓手機小喇叭也聽得到貝斯等低音。
class ToneSynthesizer {
  static const _sampleRate = 44100;
  static const _seconds = 2.5;
  static const _harmonics = [1.0, 0.6, 0.4, 0.25];

  Uint8List createWav(double hz) {
    final count = (_sampleRate * _seconds).round();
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

    final total = _harmonics.reduce((a, b) => a + b);
    for (var i = 0; i < count; i++) {
      final t = i / _sampleRate;
      var value = 0.0;
      for (var h = 0; h < _harmonics.length; h++) {
        value += _harmonics[h] * sin(2 * pi * hz * (h + 1) * t);
      }
      // 淡入淡出避免爆音
      final envelope = min(1.0, min(t / 0.02, (_seconds - t) / 0.3));
      final sample = (value / total * envelope * 0.9 * 32767).round();
      data.setInt16(44 + i * 2, sample, Endian.little);
    }
    return data.buffer.asUint8List();
  }
}
