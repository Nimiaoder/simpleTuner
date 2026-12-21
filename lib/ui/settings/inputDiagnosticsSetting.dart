import 'package:flutter/material.dart';
import '../../app/appColors.dart';
import '../../controller/tunerController.dart';
import '../../model/inputStats.dart';

/// 收音診斷：即時顯示音量、環境底噪與觸發門檻
class InputDiagnosticsSetting extends StatelessWidget {
  final TunerController controller;
  const InputDiagnosticsSetting({super.key, required this.controller});

  static const _minDb = -80.0;
  static double _fraction(double db) => ((db - _minDb) / -_minDb).clamp(0.0, 1.0);

  @override
  Widget build(BuildContext context) => ValueListenableBuilder<InputStats>(
        valueListenable: controller.inputStats,
        builder: (context, stats, _) {
          final small = TextStyle(fontSize: 12, height: 1.4, color: AppColors.ink.withAlpha(160));
          return Padding(
            padding: const EdgeInsets.all(16),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              const Text('收音診斷', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
              const SizedBox(height: 4),
              Text('撥弦時，音量條應明顯超過黑色門檻線。若完全不動或一直很低，'
                  '代表手機收不到聲音 (麥克風被遮住、被其他程式佔用等)。', style: small),
              const SizedBox(height: 12),
              SizedBox(
                height: 10,
                child: LayoutBuilder(
                  builder: (context, box) => Stack(children: [
                    Positioned.fill(
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(5),
                        child: LinearProgressIndicator(
                          value: _fraction(stats.levelDb),
                          color: stats.passesGate ? AppColors.inTune : AppColors.offTune,
                        ),
                      ),
                    ),
                    Positioned(
                      left: _fraction(stats.gateDb) * box.maxWidth,
                      top: 0,
                      bottom: 0,
                      child: Container(width: 2, color: AppColors.ink),
                    ),
                  ]),
                ),
              ),
              const SizedBox(height: 8),
              Text('音量 ${stats.levelDb.round()} dB　底噪 ${stats.floorDb.round()} dB　'
                  '門檻 ${stats.gateDb.round()} dB　${stats.passesGate ? '已超過門檻' : '低於門檻'}'),
              Text('音源：${controller.micSourceLabel}', style: small),
            ]),
          );
        },
      );
}
