import 'dart:convert';
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

class DataStorage {
  static String? _basePath;
  static bool _initialized = false;

  static Future<String> _getBasePath() async {
    if (_basePath != null) return _basePath!;
    final dir = await getApplicationDocumentsDirectory();
    _basePath = p.join(dir.path, 'vecs_data');
    return _basePath!;
  }

  static Future<void> _ensureInitialized() async {
    if (_initialized) return;
    final base = await _getBasePath();
    await Directory(base).create(recursive: true);
    await Directory(p.join(base, 'images')).create(recursive: true);
    await Directory(p.join(base, 'sounds')).create(recursive: true);

    final categoriesFile = File(p.join(base, 'categories.json'));
    if (!await categoriesFile.exists()) {
      final asset = await rootBundle.loadString('assets/data/categories.json');
      await categoriesFile.writeAsString(asset);
    }

    for (final id in ['action', 'things', 'people', 'question', 'food', 'places']) {
      final file = File(p.join(base, 'words_$id.json'));
      var shouldLoadFromAsset = !await file.exists();
      if (!shouldLoadFromAsset) {
        try {
          final content = await file.readAsString();
          final json = jsonDecode(content) as Map<String, dynamic>;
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
          await file.writeAsString(asset);
        } catch (_) {
          await file.writeAsString('{"words":[]}');
        }
      }
    }
    _initialized = true;
  }

  static Future<List<Map<String, dynamic>>> loadCategories() async {
    await _ensureInitialized();
    final base = await _getBasePath();
    final file = File(p.join(base, 'categories.json'));
    final json = jsonDecode(await file.readAsString()) as Map<String, dynamic>;
    final list = json['categories'] as List<dynamic>? ?? [];
    return list.map((e) => Map<String, dynamic>.from(e as Map)).toList();
  }

  static Future<void> saveCategories(List<Map<String, dynamic>> categories) async {
    await _ensureInitialized();
    final base = await _getBasePath();
    final file = File(p.join(base, 'categories.json'));
    await file.writeAsString(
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
    final base = await _getBasePath();
    final file = File(p.join(base, 'words_$categoryId.json'));
    List<Map<String, dynamic>> list = [];
    if (await file.exists()) {
      try {
        final json = jsonDecode(await file.readAsString()) as Map<String, dynamic>;
        final raw = json['words'] as List<dynamic>? ?? [];
        list = raw.map((e) => Map<String, dynamic>.from(e as Map)).toList();
      } catch (_) {}
    }
    if (list.isEmpty) {
      list = await _loadWordsFromAsset(categoryId);
      if (list.isNotEmpty) {
        await file.writeAsString(
          const JsonEncoder.withIndent('  ').convert({'words': list}),
        );
      }
    }
    return list;
  }

  static Future<void> saveWords(String categoryId, List<Map<String, dynamic>> words) async {
    await _ensureInitialized();
    final base = await _getBasePath();
    final file = File(p.join(base, 'words_$categoryId.json'));
    await file.writeAsString(
      const JsonEncoder.withIndent('  ').convert({'words': words}),
    );
  }

  static Future<String> saveImageBytes(Uint8List bytes) async {
    await _ensureInitialized();
    final base = await _getBasePath();
    final name = 'img_${DateTime.now().millisecondsSinceEpoch}.png';
    final path = p.join(base, 'images', name);
    await File(path).writeAsBytes(bytes);
    return 'images/$name';
  }

  static Future<String> saveAudioFile(String sourcePath) async {
    await _ensureInitialized();
    final base = await _getBasePath();
    final ext = p.extension(sourcePath).isEmpty ? '.mp3' : p.extension(sourcePath);
    final name = 'audio_${DateTime.now().millisecondsSinceEpoch}$ext';
    final destPath = p.join(base, 'sounds', name);
    await File(sourcePath).copy(destPath);
    return 'sounds/$name';
  }

  static Future<String> saveAudioBytes(Uint8List bytes, {String extension = '.mp3'}) async {
    await _ensureInitialized();
    final base = await _getBasePath();
    if (!extension.startsWith('.')) extension = '.$extension';
    final name = 'audio_${DateTime.now().millisecondsSinceEpoch}$extension';
    final path = p.join(base, 'sounds', name);
    await File(path).writeAsBytes(bytes);
    return 'sounds/$name';
  }

  static String getFullPath(String relativePath) {
    if (_basePath == null) return relativePath;
    return p.join(_basePath!, relativePath);
  }

  static bool isAssetPath(String path) {
    return path.startsWith('assets/');
  }
}
