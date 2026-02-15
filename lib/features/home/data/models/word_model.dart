class WordModel {
  final String image;
  final String wordEn;
  final String wordMs;
  final String audioEn;
  final String audioMs;

  const WordModel({
    required this.image,
    required this.wordEn,
    required this.wordMs,
    this.audioEn = '',
    this.audioMs = '',
  });

  factory WordModel.fromJson(Map<String, dynamic> json) {
    final en = json['en'] as Map<String, dynamic>? ?? {};
    final ms = json['ms'] as Map<String, dynamic>? ?? {};
    return WordModel(
      image: json['image'] as String? ?? '',
      wordEn: en['word'] as String? ?? '',
      wordMs: ms['word'] as String? ?? '',
      audioEn: en['audio'] as String? ?? '',
      audioMs: ms['audio'] as String? ?? '',
    );
  }

  String getWord(String languageCode) {
    return languageCode == 'ms' ? wordMs : wordEn;
  }

  String getAudio(String languageCode) {
    return languageCode == 'ms' ? audioMs : audioEn;
  }
}
