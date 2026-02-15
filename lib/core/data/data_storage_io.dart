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

    final wordsActionFile = File(p.join(base, 'words_action.json'));
    if (!await wordsActionFile.exists()) {
      final asset = await rootBundle.loadString('assets/data/words_action.json');
      await wordsActionFile.writeAsString(asset);
    }

    for (final id in ['things', 'people', 'question', 'food', 'places']) {
      final file = File(p.join(base, 'words_$id.json'));
      if (!await file.exists()) {
        try {
          final asset = await rootBundle.loadString('assets/data/words_$id.json');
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

  static Future<List<Map<String, dynamic>>> loadWords(String categoryId) async {
    await _ensureInitialized();
    final base = await _getBasePath();
    final file = File(p.join(base, 'words_$categoryId.json'));
    if (!await file.exists()) {
      return [];
    }
    final json = jsonDecode(await file.readAsString()) as Map<String, dynamic>;
    final list = json['words'] as List<dynamic>? ?? [];
    return list.map((e) => Map<String, dynamic>.from(e as Map)).toList();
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
