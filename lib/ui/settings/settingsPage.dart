import 'package:flutter/material.dart';
import '../../app/appColors.dart';
import '../../controller/tunerController.dart';
import '../widget/woodBackground.dart';
import 'a4Setting.dart';
import 'inputDiagnosticsSetting.dart';
import 'settingsSection.dart';

/// 設定頁：依「大分類」分組，新增設定時加進對應分類即可
class SettingsPage extends StatelessWidget {
  final TunerController controller;
  const SettingsPage({super.key, required this.controller});

  @override
  Widget build(BuildContext context) => Scaffold(
        body: WoodBackground(
          child: SafeArea(
            child: ListView(padding: const EdgeInsets.all(10), children: [
              Row(children: [
                IconButton(
                    onPressed: () => Navigator.pop(context),
                    icon: const Icon(Icons.arrow_back),
                    tooltip: '返回'),
                const Text('設定',
                    style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: AppColors.ink)),
              ]),
              SettingsSection(title: '調音', children: [A4Setting(controller: controller)]),
              SettingsSection(
                  title: '進階', children: [InputDiagnosticsSetting(controller: controller)]),
            ]),
          ),
        ),
      );
}
