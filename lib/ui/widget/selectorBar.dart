import 'package:flutter/material.dart';
import '../../controller/tunerController.dart';
import '../../data/tuningCatalog.dart';

/// 上方的樂器、調弦、琴頭樣式與校準設定
class SelectorBar extends StatelessWidget {
  final TunerController controller;
  const SelectorBar({super.key, required this.controller});

  Widget _menu<T>(T value, List<T> items, String Function(T) label, void Function(T) onChanged) =>
      Expanded(
        child: DropdownButton<T>(
          value: value,
          isExpanded: true,
          items: [for (final item in items) DropdownMenuItem(value: item, child: Text(label(item)))],
          onChanged: (v) {
            if (v != null) onChanged(v);
          },
        ),
      );

  @override
  Widget build(BuildContext context) {
    final c = controller;
    return Column(children: [
      Row(children: [
        _menu(c.instrument, instrumentCatalog, (e) => e.label, c.selectInstrument),
        const SizedBox(width: 12),
        _menu(c.tuning, c.instrument.tunings, (e) => e.label, c.selectTuning),
      ]),
      Row(children: [
        _menu(c.headStyle, c.instrument.headStyles, (e) => e.label, c.selectHeadStyle),
        IconButton(onPressed: () => c.changeA4(-1), icon: const Icon(Icons.remove), tooltip: '降低基準音'),
        Text('A4=${c.a4.round()}'),
        IconButton(onPressed: () => c.changeA4(1), icon: const Icon(Icons.add), tooltip: '提高基準音'),
      ]),
      SwitchListTile(
        dense: true,
        contentPadding: EdgeInsets.zero,
        title: const Text('自動判斷目前的弦'),
        value: c.autoMode,
        onChanged: c.setAutoMode,
      ),
    ]);
  }
}
