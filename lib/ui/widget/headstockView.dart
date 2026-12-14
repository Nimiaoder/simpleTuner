import 'dart:math';
import 'package:flutter/material.dart';
import '../../app/appColors.dart';
import '../../controller/tunerController.dart';
import 'headstockPainter.dart';
import 'noteChip.dart';
import 'headstockLayout.dart';

/// 琴頭圖示 + 旋鈕旁的音名標籤
class HeadstockView extends StatelessWidget {
  final TunerController controller;
  const HeadstockView({super.key, required this.controller});

  @override
  Widget build(BuildContext context) => LayoutBuilder(builder: (context, box) {
        final c = controller;
        final layout = HeadstockLayout(box.biggest, c.notes.length, c.headStyle.leftCount);
        final chipWidth = min(layout.pegLeftX - 14, 120.0);
        return Stack(children: [
          Positioned.fill(
            child: CustomPaint(
              painter: HeadstockPainter(layout, c.selectedString,
                  c.isInTune ? AppColors.inTune : AppColors.brass),
            ),
          ),
          for (var i = 0; i < c.notes.length; i++)
            Positioned(
              top: layout.peg(i).dy - layout.chipHeight / 2,
              left: layout.isLeft(i) ? layout.pegLeftX - 14 - chipWidth : layout.pegRightX + 14,
              width: chipWidth,
              height: layout.chipHeight,
              child: NoteChip(controller: c, index: i),
            ),
        ]);
      });
}
