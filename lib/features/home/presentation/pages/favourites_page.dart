import 'package:audioplayers/audioplayers.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:vecs/core/constants/app_images.dart';
import 'package:vecs/core/data/data_storage.dart';
import 'package:vecs/core/theme/app_colors.dart';
import 'package:vecs/core/routes/app_routes.dart';
import 'package:vecs/core/widgets/app_image.dart';
import 'package:vecs/features/home/data/models/word_model.dart';
import 'package:vecs/features/home/data/services/favourite_service.dart';
import 'package:vecs/features/home/data/services/word_service.dart';
class FavouritesPage extends StatefulWidget {
  final bool isVisible;

  const FavouritesPage({super.key, required this.isVisible});

  @override
  State<FavouritesPage> createState() => _FavouritesPageState();
}

class _FavouritesPageState extends State<FavouritesPage> {
  late Future<List<_FavouriteWord>> _favouritesFuture;
  final AudioPlayer _audioPlayer = AudioPlayer();

  @override
  void initState() {
    super.initState();
    _favouritesFuture = _loadFavourites();
  }

  @override
  void didUpdateWidget(FavouritesPage oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.isVisible && !oldWidget.isVisible) {
      _refresh();
    }
  }

  @override
  void dispose() {
    _audioPlayer.dispose();
    super.dispose();
  }

  Future<List<_FavouriteWord>> _loadFavourites() async {
    final favs = await FavouriteService.loadFavourites();
    final result = <_FavouriteWord>[];
    for (final f in favs) {
      final categoryId = f['categoryId'] as String? ?? '';
      final wordIndex = f['wordIndex'] as int? ?? 0;
      final words = await WordService.loadWords(categoryId);
      if (wordIndex >= 0 && wordIndex < words.length) {
        result.add(_FavouriteWord(
          categoryId: categoryId,
          wordIndex: wordIndex,
          word: words[wordIndex],
        ));
      }
    }
    return result;
  }

  void _refresh() {
    setState(() {
      _favouritesFuture = _loadFavourites();
    });
  }

  Future<void> _playWordAudio(WordModel word, String languageCode) async {
    final audioPath = word.getAudio(languageCode);
    if (audioPath.isEmpty) return;
    await _audioPlayer.stop();
    final assetPath = audioPath.startsWith('assets/') ? audioPath.substring(7) : audioPath;
    final isCustomAudio = assetPath.startsWith('sounds/audio_');
    if (isCustomAudio) {
      await _audioPlayer.play(DeviceFileSource(DataStorage.getFullPath(audioPath)));
    } else {
      await _audioPlayer.play(AssetSource(assetPath));
    }
  }

  Future<void> _navigateToEdit(WordModel word, String categoryId, int wordIndex) async {
    final result = await Navigator.pushNamed(
      context,
      AppRoutes.addCard,
      arguments: {
        'categoryId': categoryId,
        'word': word,
        'wordIndex': wordIndex,
      },
    );
    if (result == true && mounted) {
      _refresh();
    }
  }

  Future<void> _onUnfavourite(String categoryId, int wordIndex) async {
    await FavouriteService.removeFavourite(categoryId, wordIndex);
    if (mounted) _refresh();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.surfaceWhite,
      body: Stack(
        children: [
          Positioned.fill(
            child: Image.asset(AppImages.background, fit: BoxFit.cover),
          ),
          SafeArea(
            child: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
                  child: Text(
                    'favourites.title'.tr(),
                    style: const TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      color: AppColors.textPrimary,
                    ),
                  ),
                ),
                Expanded(
                  child: FutureBuilder<List<_FavouriteWord>>(
                    future: _favouritesFuture,
                    builder: (context, snapshot) {
                      if (snapshot.hasError) {
                        return Center(
                          child: Text(
                            'favourites.error_loading'.tr(),
                            style: TextStyle(color: AppColors.textPrimary),
                          ),
                        );
                      }
                      if (!snapshot.hasData) {
                        return const Center(child: CircularProgressIndicator());
                      }
                      final items = snapshot.data!;
                      if (items.isEmpty) {
                        return Center(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(Icons.favorite_border, size: 64, color: AppColors.iconMuted),
                              const SizedBox(height: 16),
                              Text(
                                'favourites.empty_title'.tr(),
                                style: TextStyle(
                                  fontSize: 18,
                                  color: AppColors.textMuted,
                                ),
                              ),
                              const SizedBox(height: 8),
                              Text(
                                'favourites.empty_subtitle'.tr(),
                                style: TextStyle(
                                  fontSize: 14,
                                  color: AppColors.textMuted,
                                ),
                                textAlign: TextAlign.center,
                              ),
                            ],
                          ),
                        );
                      }
                      return Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 24),
                        child: GridView.builder(
                          gridDelegate:
                              const SliverGridDelegateWithFixedCrossAxisCount(
                            crossAxisCount: 2,
                            mainAxisSpacing: 16,
                            crossAxisSpacing: 16,
                            childAspectRatio: 0.9,
                          ),
                          itemCount: items.length,
                          itemBuilder: (context, index) {
                            final item = items[index];
                            return _FavouriteWordCard(
                              word: item.word,
                              languageCode: context.locale.languageCode,
                              onTap: () => _playWordAudio(item.word, context.locale.languageCode),
                              onLongPress: () => _navigateToEdit(
                                item.word,
                                item.categoryId,
                                item.wordIndex,
                              ),
                              onUnfavourite: () => _onUnfavourite(
                                item.categoryId,
                                item.wordIndex,
                              ),
                            );
                          },
                        ),
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _FavouriteWord {
  final String categoryId;
  final int wordIndex;
  final WordModel word;

  _FavouriteWord({
    required this.categoryId,
    required this.wordIndex,
    required this.word,
  });
}

class _FavouriteWordCard extends StatelessWidget {
  final WordModel word;
  final String languageCode;
  final VoidCallback onTap;
  final VoidCallback onLongPress;
  final VoidCallback onUnfavourite;

  const _FavouriteWordCard({
    required this.word,
    required this.languageCode,
    required this.onTap,
    required this.onLongPress,
    required this.onUnfavourite,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      borderRadius: BorderRadius.circular(20),
      elevation: 0,
      child: InkWell(
        onTap: onTap,
        onLongPress: onLongPress,
        borderRadius: BorderRadius.circular(20),
        splashColor: AppColors.button.withOpacity(0.3),
        highlightColor: AppColors.button.withOpacity(0.15),
        child: Container(
          decoration: BoxDecoration(
            color: AppColors.surfaceWhite,
            borderRadius: BorderRadius.circular(20),
            boxShadow: [
              BoxShadow(
                color: AppColors.shadowLight,
                blurRadius: 12,
                offset: const Offset(0, 4),
                spreadRadius: 0,
              ),
              BoxShadow(
                color: Colors.black.withOpacity(0.06),
                blurRadius: 6,
                offset: const Offset(0, 2),
                spreadRadius: 0,
              ),
            ],
          ),
          child: Stack(
            children: [
              Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Expanded(
                    flex: 3,
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Center(
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(12),
                          child: AppImage(
                            path: word.image,
                            fit: BoxFit.contain,
                          ),
                        ),
                      ),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.only(bottom: 16),
                    child: Center(
                      child: Text(
                        word.getWord(languageCode),
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: AppColors.textPrimary,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ),
                  ),
                ],
              ),
              Positioned(
                top: 8,
                right: 8,
                child: GestureDetector(
                  onTap: () {
                    onUnfavourite();
                  },
                  child: Icon(
                    Icons.favorite,
                    color: Colors.pink,
                    size: 28,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
