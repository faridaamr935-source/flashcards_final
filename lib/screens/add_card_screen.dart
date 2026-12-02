import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/card.dart';
import '../providers/card_provider.dart';

class CardsScreen extends StatelessWidget {
  const CardsScreen({super.key});

  Future<void> _edit(BuildContext context, [Flashcard? card]) async {
    final front = TextEditingController(text: card?.front);
    final back = TextEditingController(text: card?.back);
    final example = TextEditingController(text: card?.example);
    final provider = context.read<CardProvider>();

    await showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(card == null ? 'Add Card' : 'Edit Card'),
        content: SingleChildScrollView(
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            TextField(controller: front, decoration: const InputDecoration(labelText: 'Front (word)')),
            TextField(controller: back, decoration: const InputDecoration(labelText: 'Back (meaning)')),
            TextField(controller: example, decoration: const InputDecoration(labelText: 'Example (optional)')),
          ]),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
          FilledButton(
            onPressed: () {
              if (front.text.trim().isEmpty || back.text.trim().isEmpty) return;
              final ex = example.text.trim().isEmpty ? null : example.text.trim();
              if (card == null) {
                provider.add(Flashcard(
                  id: DateTime.now().microsecondsSinceEpoch.toString(),
                  front: front.text.trim(),
                  back: back.text.trim(),
                  example: ex,
                ));
              } else {
                card.front = front.text.trim();
                card.back = back.text.trim();
                card.example = ex;
                provider.update(card);
              }
              Navigator.pop(ctx);
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final p = context.watch<CardProvider>();
    return Scaffold(
      appBar: AppBar(title: const Text('Cards')),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _edit(context),
        child: const Icon(Icons.add),
      ),
      body: p.cards.isEmpty
          ? const Center(child: Text('No cards yet. Tap +'))
          : ListView.builder(
              itemCount: p.cards.length,
              itemBuilder: (_, i) {
                final c = p.cards[i];
                return ListTile(
                  title: Text(c.front),
                  subtitle: Text(c.example == null ? c.back : '${c.back}\n${c.example}'),
                  isThreeLine: c.example != null,
                  onTap: () => _edit(context, c),
                  trailing: IconButton(
                    icon: const Icon(Icons.delete),
                    onPressed: () => p.delete(c.id),
                  ),
                );
              },
            ),
    );
  }
}
