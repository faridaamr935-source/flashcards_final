import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/card.dart';
import '../providers/card_provider.dart';

/// كل سطر: front,back,example(اختياري)  — أو بـ Tab
class ImportScreen extends StatefulWidget {
  const ImportScreen({super.key});

  @override
  State<ImportScreen> createState() => _ImportScreenState();
}

class _ImportScreenState extends State<ImportScreen> {
  final _ctrl = TextEditingController();

  void _import() {
    final stamp = DateTime.now().microsecondsSinceEpoch;
    final list = <Flashcard>[];
    for (final line in _ctrl.text.split('\n')) {
      final parts = line.split(RegExp(r'[,\t]')).map((e) => e.trim()).toList();
      if (parts.length < 2 || parts[0].isEmpty || parts[1].isEmpty) continue;
      list.add(Flashcard(
        id: '${stamp}_${list.length}',
        front: parts[0],
        back: parts[1],
        example: parts.length > 2 && parts[2].isNotEmpty ? parts[2] : null,
      ));
    }
    context.read<CardProvider>().addAll(list);
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text('Imported ${list.length} cards')));
    if (list.isNotEmpty) Navigator.pop(context);
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Import')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(children: [
          const Text('One card per line: front,back,example(optional)'),
          const SizedBox(height: 8),
          Expanded(
            child: TextField(
              controller: _ctrl,
              maxLines: null,
              expands: true,
              textAlignVertical: TextAlignVertical.top,
              decoration: const InputDecoration(
                  border: OutlineInputBorder(),
                  hintText: 'apple,تفاحة,I eat an apple\nbook,كتاب'),
            ),
          ),
          const SizedBox(height: 12),
          FilledButton(onPressed: _import, child: const Text('Import')),
        ]),
      ),
    );
  }
}
