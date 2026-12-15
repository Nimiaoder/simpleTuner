import 'package:flutter/material.dart';
import '../../app/appColors.dart';
import '../widget/glassPanel.dart';

/// 設定的大分類：標題 + 一塊玻璃面板
class SettingsSection extends StatelessWidget {
  final String title;
  final List<Widget> children;
  const SettingsSection({super.key, required this.title, required this.children});

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(top: 12),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 6),
            child: Text(title,
                style: TextStyle(
                    fontSize: 14, fontWeight: FontWeight.w600, color: AppColors.ink.withAlpha(160))),
          ),
          GlassPanel(child: Column(children: children)),
        ]),
      );
}
