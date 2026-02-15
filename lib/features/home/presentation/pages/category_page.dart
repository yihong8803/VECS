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
class CategoryPage extends StatefulWidget {
  final String categoryId;
  final String categoryName;

  const CategoryPage({
    super.key,
    required this.categoryId,
    required this.categoryName,
  });

  @override
  State<CategoryPage> createState() => _CategoryPageState();
}

class _CategoryPageState extends State<CategoryPage> {
  late Future<List<WordModel>> _wordsFuture;
  Set<String> _favouritesSet = {};
  final AudioPlayer _audioPlayer = AudioPlayer();

  @override
  void initState() {
    super.initState();
    _wordsFuture = WordService.loadWords(widget.categoryId);
    _loadFavourites();
  }

  Future<void> _loadFavourites() async {
    final list = await FavouriteService.loadFavourites();
    final set = <String>{};
    for (final f in list) {
      final c = f['categoryId'] as String? ?? '';
      final i = f['wordIndex'] as int? ?? 0;
      set.add('$c:$i');
    }
    if (mounted) setState(() => _favouritesSet = set);
  }

  @override
  void dispose() {
    _audioPlayer.dispose();
    super.dispose();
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

  Future<void> _navigateToAddCard({required Map<String, dynamic> arguments}) async {
    final result = await Navigator.pushNamed(
      context,
      AppRoutes.addCard,
      arguments: arguments,
    );
    if (result == true && mounted) {
      setState(() {
        _wordsFuture = WordService.loadWords(widget.categoryId);
      });
      _loadFavourites();
    }
  }

  Future<void> _toggleFavourite(int wordIndex) async {
    final key = '${widget.categoryId}:$wordIndex';
    if (_favouritesSet.contains(key)) {
      await FavouriteService.removeFavourite(widget.categoryId, wordIndex);
      setState(() => _favouritesSet = {..._favouritesSet}..remove(key));
    } else {
      await FavouriteService.addFavourite(widget.categoryId, wordIndex);
      setState(() => _favouritesSet = {..._favouritesSet, key});
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.surfaceWhite,
      body: Stack(
        children: [
          Positioned.fill(
            child: Image.asset(
              AppImages.background,
              fit: BoxFit.cover,
            ),
          ),
          SafeArea(
            child: Column(
              children: [
                _buildHeader(),
                const SizedBox(height: 24),
                Expanded(
                  child: FutureBuilder<List<WordModel>>(
                    future: _wordsFuture,
                    builder: (context, snapshot) {
                      if (snapshot.hasError) {
                        return Center(
                          child: Text(
                            'category.error_loading_words'.tr(),
                            style: TextStyle(color: AppColors.textPrimary),
                          ),
                        );
                      }
                      if (!snapshot.hasData) {
                        return const Center(child: CircularProgressIndicator());
                      }
                      final words = snapshot.data!;
                      if (words.isEmpty) {
                        return Center(
                          child: Text(
                            'category.no_words'.tr(),
                            style: TextStyle(color: AppColors.textPrimary),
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
                          itemCount: words.length,
                          itemBuilder: (context, index) {
                            final key = '${widget.categoryId}:$index';
                            final isFav = _favouritesSet.contains(key);
                            return _WordCard(
                              word: words[index],
                              languageCode: context.locale.languageCode,
                              isFavourite: isFav,
                              onTap: () => _playWordAudio(words[index], context.locale.languageCode),
                              onLongPress: () => _navigateToAddCard(
                                arguments: {
                                  'categoryId': widget.categoryId,
                                  'word': words[index],
                                  'wordIndex': index,
                                },
                              ),
                              onFavouriteTap: () => _toggleFavourite(index),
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

  Widget _buildHeader() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
      child: Row(
        children: [
          IconButton(
            icon: Icon(
              Icons.arrow_back,
              color: AppColors.textPrimary,
              size: 28,
            ),
            onPressed: () => Navigator.pop(context),
          ),
          Expanded(
            child: Text(
              widget.categoryName,
              style: const TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: AppColors.textPrimary,
              ),
              textAlign: TextAlign.center,
            ),
          ),
          IconButton(
            icon: Icon(
              Icons.add,
              color: AppColors.textPrimary,
              size: 28,
            ),
            onPressed: () => _navigateToAddCard(
              arguments: {'categoryId': widget.categoryId},
            ),
          ),
        ],
      ),
    );
  }
}

class _WordCard extends StatelessWidget {
  final WordModel word;
  final String languageCode;
  final bool isFavourite;
  final VoidCallback onTap;
  final VoidCallback? onLongPress;
  final VoidCallback? onFavouriteTap;

  const _WordCard({
    required this.word,
    required this.languageCode,
    required this.isFavourite,
    required this.onTap,
    this.onLongPress,
    this.onFavouriteTap,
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
                  onTap: onFavouriteTap,
                  child: Icon(
                    isFavourite ? Icons.favorite : Icons.favorite_border,
                    color: isFavourite ? Colors.pink : AppColors.iconMuted,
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
