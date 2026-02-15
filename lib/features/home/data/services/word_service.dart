import 'package:vecs/core/data/data_storage.dart';
import '../models/word_model.dart';

class WordService {
  static Future<List<WordModel>> loadWords(String categoryId) async {
    final list = await DataStorage.loadWords(categoryId);
    return list.map((e) => WordModel.fromJson(e)).toList();
  }

  static Future<void> saveWords(String categoryId, List<WordModel> words) async {
    final list = words.map((w) => _wordToMap(w)).toList();
    await DataStorage.saveWords(categoryId, list);
  }

  static Map<String, dynamic> _wordToMap(WordModel w) {
    return {
      'image': w.image,
      'en': {'word': w.wordEn, 'audio': w.audioEn},
      'ms': {'word': w.wordMs, 'audio': w.audioMs},
    };
  }
}
