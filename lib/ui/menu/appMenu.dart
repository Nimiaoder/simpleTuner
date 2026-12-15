import 'package:flutter/material.dart';
import '../../app/appColors.dart';
import '../../controller/tunerController.dart';
import '../settings/settingsPage.dart';
import 'menuEntry.dart';

/// 左上角選單
class AppMenu extends StatelessWidget {
  final TunerController controller;
  const AppMenu({super.key, required this.controller});

  /// 之後要加「更新」「關於」等項目，加在這裡即可
  static final List<MenuEntry> entries = [
    MenuEntry(Icons.settings_outlined, '設定', (c) => SettingsPage(controller: c)),
  ];

  @override
  Widget build(BuildContext context) => Drawer(
        backgroundColor: const Color(0xF5FFF6E8),
        child: SafeArea(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            const Padding(
              padding: EdgeInsets.fromLTRB(20, 24, 20, 12),
              child: Text('簡易調音器',
                  style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: AppColors.ink)),
            ),
            const Divider(),
            for (final entry in entries)
              ListTile(
                leading: Icon(entry.icon, color: AppColors.ink),
                title: Text(entry.label),
                onTap: () {
                  Navigator.pop(context); // 先關閉選單
                  Navigator.push(context,
                      MaterialPageRoute<void>(builder: (_) => entry.pageBuilder(controller)));
                },
              ),
          ]),
        ),
      );
}
