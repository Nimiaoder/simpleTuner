import 'package:flutter/material.dart';
import '../../controller/tunerController.dart';
import 'needlePainter.dart';
import '../../app/appColors.dart';

/// 下方的指針與頻率顯示
class TunerGauge extends StatelessWidget {
  final TunerController controller;
  const TunerGauge({super.key, required this.controller});

  @override
  Widget build(BuildContext context) {
    final c = controller;
    final note = c.notes[c.selectedString];
    final hz = c.frequency;
    final color = hz == null ? AppColors.ink.withAlpha(140) : (c.isInTune ? AppColors.inTune : AppColors.offTune);
    return Column(children: [
      Expanded(
        child: TweenAnimationBuilder<double>(
          // 沒有訊號時歸位到最左側 (0 度)
          tween: Tween(begin: -50, end: hz == null ? -50 : c.cents.clamp(-50, 50).toDouble()),
          duration: Duration(milliseconds: hz == null ? 350 : 60),
          curve: Curves.easeOut,
          builder: (_, value, __) => CustomPaint(
              size: Size.infinite, painter: NeedlePainter(value, color, hz != null)),
        ),
      ),
      Text(hz == null ? (c.isPlaying ? '播放中' : '請撥弦') : '${hz.toStringAsFixed(1)} Hz',
          style: TextStyle(fontSize: 32, fontWeight: FontWeight.bold, color: color)),
      Text('目標 ${note.name(useFlats: c.tuning.useFlats)} '
          '${note.frequency(c.a4).toStringAsFixed(1)} Hz'
          '${hz == null ? '' : '，偏差 ${c.cents.round()} 音分'}'),
      const SizedBox(height: 8),
      FilledButton.tonalIcon(
        onPressed: c.isPlaying ? c.stopTone : c.playTone,
        icon: Icon(c.isPlaying ? Icons.stop : Icons.volume_up),
        label: Text(c.isPlaying ? '停止播放' : '播放標準音'),
      ),
    ]);
  }
}
