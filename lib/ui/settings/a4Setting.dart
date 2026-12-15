import 'package:flutter/material.dart';
import '../../app/appColors.dart';
import '../../controller/tunerController.dart';

/// 基準音 A4 設定：調整、說明、重設
class A4Setting extends StatelessWidget {
  final TunerController controller;
  const A4Setting({super.key, required this.controller});

  @override
  Widget build(BuildContext context) => ListenableBuilder(
        listenable: controller,
        builder: (context, _) {
          final c = controller;
          return Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Row(children: [
                const SizedBox(width: 8),
                const Expanded(
                    child: Text('基準音 (A4)', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600))),
                IconButton(
                    onPressed: () => c.changeA4(-1),
                    icon: const Icon(Icons.remove),
                    tooltip: '降低基準音'),
                SizedBox(
                    width: 64,
                    child: Text('${c.a4.round()} Hz',
                        textAlign: TextAlign.center, style: const TextStyle(fontSize: 16))),
                IconButton(
                    onPressed: () => c.changeA4(1),
                    icon: const Icon(Icons.add),
                    tooltip: '提高基準音'),
              ]),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 8),
                child: Text(
                  '設定 A4 音的標準頻率，其他所有音會依此換算。一般維持 ${TunerController.defaultA4.round()} Hz；'
                  '若要配合樂團或特定樂器，可在 ${TunerController.minA4.round()}–${TunerController.maxA4.round()} Hz 之間微調。',
                  style: TextStyle(fontSize: 12, height: 1.4, color: AppColors.ink.withAlpha(160)),
                ),
              ),
              Align(
                alignment: Alignment.centerRight,
                child: TextButton.icon(
                  onPressed: c.a4 == TunerController.defaultA4 ? null : c.resetA4,
                  icon: const Icon(Icons.restart_alt),
                  label: Text('重設為 ${TunerController.defaultA4.round()} Hz'),
                ),
              ),
            ]),
          );
        },
      );
}
