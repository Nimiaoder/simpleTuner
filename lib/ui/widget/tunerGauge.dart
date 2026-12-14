import 'dart:math';
import 'package:flutter/material.dart';
import '../../app/appColors.dart';
import '../../controller/tunerController.dart';

/// 下方的指針與頻率顯示
class TunerGauge extends StatelessWidget {
  final TunerController controller;
  const TunerGauge({super.key, required this.controller});

  @override
  Widget build(BuildContext context) {
    final c = controller;
    final note = c.notes[c.selectedString];
    final hz = c.frequency;
    final color = hz == null ? Colors.white38 : (c.isInTune ? AppColors.inTune : AppColors.offTune);
    return Column(children: [
      Expanded(
        child: TweenAnimationBuilder<double>(
          tween: Tween(end: c.cents.clamp(-50, 50).toDouble()),
          duration: const Duration(milliseconds: 120),
          builder: (_, value, __) =>
              CustomPaint(size: Size.infinite, painter: _NeedlePainter(value, color)),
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

class _NeedlePainter extends CustomPainter {
  final double cents;
  final Color color;
  _NeedlePainter(this.cents, this.color);

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height - 6);
    final radius = min(size.width / 2 - 16, size.height - 16);
    Offset point(double value, double r) {
      final angle = value / 50 * pi / 3;
      return center + Offset(sin(angle) * r, -cos(angle) * r);
    }

    for (var v = -50; v <= 50; v += 5) {
      canvas.drawLine(
          point(v.toDouble(), radius * (v % 25 == 0 ? 0.84 : 0.91)),
          point(v.toDouble(), radius),
          Paint()
            ..color = v.abs() <= TunerController.inTuneCents ? AppColors.inTune : Colors.white38
            ..strokeWidth = v == 0 ? 4 : 2);
    }
    canvas.drawLine(
        center,
        point(cents, radius * 0.95),
        Paint()
          ..color = color
          ..strokeWidth = 4
          ..strokeCap = StrokeCap.round);
    canvas.drawCircle(center, 6, Paint()..color = color);
  }

  @override
  bool shouldRepaint(_NeedlePainter old) => old.cents != cents || old.color != color;
}
