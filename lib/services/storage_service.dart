import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/card.dart';

class StorageService {
  static const _key = 'cards';

  Future<List<Flashcard>> load() async {
    final p = await SharedPreferences.getInstance();
    final s = p.getString(_key);
    if (s == null) return [];
    return (jsonDecode(s) as List)
        .map((e) => Flashcard.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  Future<void> save(List<Flashcard> cards) async {
    final p = await SharedPreferences.getInstance();
    await p.setString(_key, jsonEncode(cards.map((c) => c.toJson()).toList()));
  }
}
