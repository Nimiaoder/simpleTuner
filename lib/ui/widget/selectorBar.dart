import 'package:flutter/material.dart';
import '../../controller/tunerController.dart';
import '../../data/tuningCatalog.dart';

/// 上方的樂器、調弦、琴頭樣式與校準設定
class SelectorBar extends StatelessWidget {
  final TunerController controller;
  const SelectorBar({super.key, required this.controller});

  Widget _menu<T>(T value, List<T> items, String Function(T) label, void Function(T) onChanged) =>
      Expanded(
        child: Container(
          height: 40,
          margin: const EdgeInsets.all(3),
          padding: const EdgeInsets.symmetric(horizontal: 14),
          decoration: BoxDecoration(
            color: const Color(0x8CFFFFFF),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: const Color(0x408A5A2B)),
          ),
          child: DropdownButtonHideUnderline(
            child: DropdownButton<T>(
              value: value,
              isExpanded: true,
              borderRadius: BorderRadius.circular(20),
              dropdownColor: const Color(0xF7FFF6E8),
              items: [
                for (final item in items)
                  DropdownMenuItem(
                      value: item, child: Text(label(item), overflow: TextOverflow.ellipsis)),
              ],
              onChanged: (v) {
                if (v != null) onChanged(v);
              },
            ),
          ),
        ),
      );

  @override
  Widget build(BuildContext context) {
    final c = controller;
    return Column(children: [
      Row(children: [
        _menu(c.instrument, instrumentCatalog, (e) => e.label, c.selectInstrument),
        _menu(c.tuning, c.instrument.tunings, (e) => e.label, c.selectTuning),
      ]),
      Row(children: [
        _menu(c.headStyle, c.instrument.headStyles, (e) => e.label, c.selectHeadStyle),
      ]),
      Row(children: [
        const Text('自動判斷弦'),
        Switch(value: c.autoMode, onChanged: c.setAutoMode),
        const Spacer(),
        IconButton(onPressed: () => c.changeA4(-1), icon: const Icon(Icons.remove), tooltip: '降低基準音'),
        Text('A4=${c.a4.round()}'),
        IconButton(onPressed: () => c.changeA4(1), icon: const Icon(Icons.add), tooltip: '提高基準音'),
      ]),
    ]);
  }
}
