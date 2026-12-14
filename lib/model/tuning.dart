import 'musicNote.dart';

class Tuning {
  final String id;
  final String label;

  /// 由最低音弦排到最高音弦
  final List<int> midiNotes;
  final bool useFlats;
  const Tuning(this.id, this.label, this.midiNotes, {this.useFlats = false});

  List<MusicNote> get notes => midiNotes.map(MusicNote.new).toList();
}
