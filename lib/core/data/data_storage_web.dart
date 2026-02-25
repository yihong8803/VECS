import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';

class DataStorage {
  static const _categoriesKey = 'vecs_categories';
  static const _wordsPrefix = 'vecs_words_';
  static bool _initialized = false;

  static Future<void> _ensureInitialized() async {
    if (_initialized) return;
    final prefs = await SharedPreferences.getInstance();
    if (!prefs.containsKey(_categoriesKey)) {
      final asset = await rootBundle.loadString('assets/data/categories.json');
      await prefs.setString(_categoriesKey, asset);
    }
    for (final id in ['action', 'things', 'people', 'question', 'food', 'places']) {
      var shouldLoadFromAsset = !prefs.containsKey('$_wordsPrefix$id');
      if (!shouldLoadFromAsset) {
        try {
          final jsonStr = prefs.getString('$_wordsPrefix$id') ?? '{"words":[]}';
          final json = jsonDecode(jsonStr) as Map<String, dynamic>;
          final words = json['words'] as List<dynamic>? ?? [];
          if (words.isEmpty) shouldLoadFromAsset = true;
        } catch (_) {
          shouldLoadFromAsset = true;
        }
      }
      if (shouldLoadFromAsset) {
        try {
          final assetPath = id == 'action'
              ? 'assets/data/actions/words.json'
              : id == 'things'
                  ? 'assets/data/things/words.json'
                  : id == 'people'
                      ? 'assets/data/people/words.json'
                      : id == 'question'
                          ? 'assets/data/question/words.json'
                          : id == 'food'
                              ? 'assets/data/food/words.json'
                              : id == 'places'
                                  ? 'assets/data/places/words.json'
                                  : 'assets/data/words_$id.json';
          final asset = await rootBundle.loadString(assetPath);
          await prefs.setString('$_wordsPrefix$id', asset);
        } catch (_) {
          await prefs.setString('$_wordsPrefix$id', '{"words":[]}');
        }
      }
    }
    _initialized = true;
  }

  static Future<List<Map<String, dynamic>>> loadCategories() async {
    await _ensureInitialized();
    final prefs = await SharedPreferences.getInstance();
    final jsonStr = prefs.getString(_categoriesKey) ?? '{"categories":[]}';
    final json = jsonDecode(jsonStr) as Map<String, dynamic>;
    final list = json['categories'] as List<dynamic>? ?? [];
    return list.map((e) => Map<String, dynamic>.from(e as Map)).toList();
  }

  static Future<void> saveCategories(List<Map<String, dynamic>> categories) async {
    await _ensureInitialized();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      _categoriesKey,
      const JsonEncoder.withIndent('  ').convert({'categories': categories}),
    );
  }

  static String _getWordsAssetPath(String categoryId) {
    return categoryId == 'action'
        ? 'assets/data/actions/words.json'
        : categoryId == 'things'
            ? 'assets/data/things/words.json'
            : categoryId == 'people'
                ? 'assets/data/people/words.json'
                : categoryId == 'question'
                    ? 'assets/data/question/words.json'
                    : categoryId == 'food'
                        ? 'assets/data/food/words.json'
                        : categoryId == 'places'
                            ? 'assets/data/places/words.json'
                            : 'assets/data/words_$categoryId.json';
  }

  static Future<List<Map<String, dynamic>>> _loadWordsFromAsset(String categoryId) async {
    try {
      final path = _getWordsAssetPath(categoryId);
      final s = await rootBundle.loadString(path);
      final json = jsonDecode(s) as Map<String, dynamic>;
      final list = json['words'] as List<dynamic>? ?? [];
      return list.map((e) => Map<String, dynamic>.from(e as Map)).toList();
    } catch (_) {
      return [];
    }
  }

  static Future<List<Map<String, dynamic>>> loadWords(String categoryId) async {
    await _ensureInitialized();
    final prefs = await SharedPreferences.getInstance();
    final jsonStr = prefs.getString('$_wordsPrefix$categoryId') ?? '{"words":[]}';
    final json = jsonDecode(jsonStr) as Map<String, dynamic>;
    List<dynamic> raw = json['words'] as List<dynamic>? ?? [];
    List<Map<String, dynamic>> list = raw.map((e) => Map<String, dynamic>.from(e as Map)).toList();
    if (list.isEmpty) {
      list = await _loadWordsFromAsset(categoryId);
      if (list.isNotEmpty) {
        await prefs.setString(
          '$_wordsPrefix$categoryId',
          const JsonEncoder.withIndent('  ').convert({'words': list}),
        );
      }
    }
    return list;
  }

  static Future<void> saveWords(String categoryId, List<Map<String, dynamic>> words) async {
    await _ensureInitialized();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      '$_wordsPrefix$categoryId',
      const JsonEncoder.withIndent('  ').convert({'words': words}),
    );
  }

  static Future<String> saveImageBytes(Uint8List bytes) async {
    final base64 = base64Encode(bytes);
    return 'data:image/png;base64,$base64';
  }

  static Future<String> saveAudioFile(String sourcePath) async {
    throw UnsupportedError('Audio file import not supported on web. Use asset paths.');
  }

  static Future<String> saveAudioBytes(Uint8List bytes, {String extension = '.mp3'}) async {
    throw UnsupportedError('Audio import from bytes not supported on web.');
  }

  static String getFullPath(String relativePath) => relativePath;

  static bool isAssetPath(String path) {
    return path.startsWith('assets/') || path.startsWith('data:');
  }
}
