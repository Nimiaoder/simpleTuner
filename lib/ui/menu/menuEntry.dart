import 'package:flutter/material.dart';
import '../../controller/tunerController.dart';

/// 選單中的一個項目。新增功能只需在 appMenu.dart 的清單加一筆
class MenuEntry {
  final IconData icon;
  final String label;
  final Widget Function(TunerController controller) pageBuilder;
  const MenuEntry(this.icon, this.label, this.pageBuilder);
}
