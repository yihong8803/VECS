import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

class FavouriteService {
  static const _key = 'vecs_favourites';

  static Future<List<Map<String, dynamic>>> loadFavourites() async {
    final prefs = await SharedPreferences.getInstance();
    final jsonStr = prefs.getString(_key);
    if (jsonStr == null) return [];
    try {
      final list = jsonDecode(jsonStr) as List<dynamic>? ?? [];
      return list
          .map((e) => Map<String, dynamic>.from(e as Map))
          .where((m) => m['categoryId'] != null && m['wordIndex'] != null)
          .toList();
    } catch (_) {
      return [];
    }
  }

  static Future<void> _saveFavourites(List<Map<String, dynamic>> list) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_key, jsonEncode(list));
  }

  static Future<void> addFavourite(String categoryId, int wordIndex) async {
    final list = await loadFavourites();
    if (list.any((e) =>
        e['categoryId'] == categoryId && e['wordIndex'] == wordIndex)) {
      return;
    }
    list.add({'categoryId': categoryId, 'wordIndex': wordIndex});
    await _saveFavourites(list);
  }

  static Future<void> removeFavourite(String categoryId, int wordIndex) async {
    final list = await loadFavourites();
    list.removeWhere((e) =>
        e['categoryId'] == categoryId && e['wordIndex'] == wordIndex);
    await _saveFavourites(list);
  }

  static Future<bool> isFavourite(String categoryId, int wordIndex) async {
    final list = await loadFavourites();
    return list.any((e) =>
        e['categoryId'] == categoryId && e['wordIndex'] == wordIndex);
  }

  static Future<void> toggleFavourite(
      String categoryId, int wordIndex) async {
    if (await isFavourite(categoryId, wordIndex)) {
      await removeFavourite(categoryId, wordIndex);
    } else {
      await addFavourite(categoryId, wordIndex);
    }
  }
}
