import 'package:flutter/foundation.dart';
import '../models/card.dart';
import '../services/srs_service.dart';
import '../services/storage_service.dart';

class CardProvider extends ChangeNotifier {
  final _storage = StorageService();
  List<Flashcard> cards = [];

  List<Flashcard> get due => SrsService.due(cards);

  Future<void> load() async {
    cards = await _storage.load();
    notifyListeners();
  }

  Future<void> _save() async {
    notifyListeners();
    await _storage.save(cards);
  }

  Future<void> add(Flashcard c) {
    cards.add(c);
    return _save();
  }

  Future<void> addAll(List<Flashcard> list) {
    cards.addAll(list);
    return _save();
  }

  Future<void> update(Flashcard c) => _save(); // الكارت بيتعدل in-place

  Future<void> delete(String id) {
    cards.removeWhere((c) => c.id == id);
    return _save();
  }

  Future<void> reviewAll(List<Flashcard> all, List<Flashcard> wrong) {
    for (final c in all) {
      SrsService.review(c, !wrong.contains(c));
    }
    return _save();
  }
}
