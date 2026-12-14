import 'package:flutter/material.dart';
import '../../app/appColors.dart';
import '../../controller/tunerController.dart';

/// 旋鈕旁的音名標籤，調音中會顯示調高/調低
class NoteChip extends StatelessWidget {
  final TunerController controller;
  final int index;
  const NoteChip({super.key, required this.controller, required this.index});

  @override
  Widget build(BuildContext context) {
    final c = controller;
    final active = c.selectedString == index;
    final note = c.notes[index].name(useFlats: c.tuning.useFlats);

    var hint = '第${c.stringNumber(index)}弦';
    var color = active ? AppColors.brass : AppColors.panel;
    if (active && c.frequency != null) {
      color = c.isInTune ? AppColors.inTune : AppColors.offTune;
      hint = c.isInTune ? '✓ 準了' : (c.cents < 0 ? '▲ 調高' : '▼ 調低');
    } else if (c.tunedStrings.contains(index)) {
      hint = '✓ 已調好';
    }
    final textColor = active ? AppColors.background : Colors.white;

    return Material(
      color: color,
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: () => c.selectString(index),
        child: FittedBox(
          fit: BoxFit.scaleDown,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8),
            child: Row(children: [
              Text(note, style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: textColor)),
              const SizedBox(width: 8),
              Text(hint, style: TextStyle(fontSize: 14, color: textColor)),
            ]),
          ),
        ),
      ),
    );
  }
}
