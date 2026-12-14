import 'headStyle.dart';
import 'tuning.dart';

class Instrument {
  final String id;
  final String label;
  final List<Tuning> tunings;
  final List<HeadStyle> headStyles;
  const Instrument(this.id, this.label, this.tunings, this.headStyles);
}
