import 'dart:math';

/// 以 MIDI 編號表示音符 (A4 = 69)
class MusicNote {
  final int midi;
  const MusicNote(this.midi);

  static const _sharps = ['C', 'C#', 'D', 'D#', 'E', 'F', 'F#', 'G', 'G#', 'A', 'A#', 'B'];
  static const _flats = ['C', 'Db', 'D', 'Eb', 'E', 'F', 'Gb', 'G', 'Ab', 'A', 'Bb', 'B'];

  String name({bool useFlats = false}) => (useFlats ? _flats : _sharps)[midi % 12];

  double frequency(double a4) => a4 * pow(2, (midi - 69) / 12);

  /// 實際頻率與目標的差距 (音分)，正值代表偏高
  double centsFrom(double hz, double a4) => 1200 * log(hz / frequency(a4)) / ln2;
}
