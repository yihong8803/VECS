import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:vecs/core/constants/app_images.dart';
import 'package:vecs/core/theme/app_colors.dart';
import 'package:vecs/core/routes/app_routes.dart';
import 'package:vecs/core/widgets/app_image.dart';
import 'package:vecs/features/home/data/models/category_model.dart';
import 'package:vecs/features/home/data/services/category_service.dart';
import 'package:vecs/features/home/presentation/pages/favourites_page.dart';
import 'package:vecs/features/settings/presentation/pages/settings_page.dart';
class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  int _selectedNavIndex = 0;
  late Future<List<CategoryModel>> _categoriesFuture;
  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _categoriesFuture = CategoryService.loadCategories();
  }


  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _navigateToAddCategory() async {
    final result = await Navigator.pushNamed(context, AppRoutes.addCategory);
    if (result == true && mounted) {
      setState(() {
        _categoriesFuture = CategoryService.loadCategories();
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.surfaceWhite,
      body: IndexedStack(
        index: _selectedNavIndex,
        children: [
          _buildHomeContent(),
          FavouritesPage(isVisible: _selectedNavIndex == 1),
          const SettingsPage(),
        ],
      ),
      bottomNavigationBar: _buildBottomNav(),
      floatingActionButton: _selectedNavIndex == 0
          ? FloatingActionButton(
              onPressed: _navigateToAddCategory,
              backgroundColor: AppColors.button,
              foregroundColor: AppColors.textSecondary,
              child: const Icon(Icons.add, size: 32),
            )
          : null,
    );
  }

  Widget _buildHomeContent() {
    return Stack(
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
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(child: _buildSearchBar()),
                ],
              ),
              const SizedBox(height: 16),
              Expanded(
                  child: FutureBuilder<List<CategoryModel>>(
                    future: _categoriesFuture,
                    builder: (context, snapshot) {
                      if (snapshot.hasError) {
                        return Center(
                          child: Text(
                            'home.error_loading_categories'.tr(),
                            style: TextStyle(color: AppColors.textPrimary),
                          ),
                        );
                      }
                      if (!snapshot.hasData) {
                        return const Center(child: CircularProgressIndicator());
                      }
                      var categories = snapshot.data!;
                      final languageCode = context.locale.languageCode;
                      final query = _searchController.text.trim().toLowerCase();
                      if (query.isNotEmpty) {
                        categories = categories
                            .where((c) =>
                                c.getName(languageCode).toLowerCase().contains(query))
                            .toList();
                      }
                      return Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 24),
                        child: GridView.builder(
                          gridDelegate:
                              const SliverGridDelegateWithFixedCrossAxisCount(
                            crossAxisCount: 2,
                            mainAxisSpacing: 16,
                            crossAxisSpacing: 16,
                            childAspectRatio: 0.85,
                          ),
                          itemCount: categories.length,
                          itemBuilder: (context, index) {
                            return _CategoryCard(
                              category: categories[index],
                              languageCode: context.locale.languageCode,
                              onTap: () {
                                Navigator.pushNamed(
                                  context,
                                  AppRoutes.category,
                                  arguments: {
                                    'categoryId': categories[index].id,
                                    'categoryName': categories[index].getName(context.locale.languageCode),
                                  },
                                );
                              },
                              onLongPress: () async {
                                final result = await Navigator.pushNamed(
                                  context,
                                  AppRoutes.editCategory,
                                  arguments: categories[index],
                                );
                                if (result == true && mounted) {
                                  setState(() {
                                    _categoriesFuture = CategoryService.loadCategories();
                                  });
                                }
                              },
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
      );
  }

  Widget _buildSearchBar() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: Container(
        height: 48,
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(0.9),
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: AppColors.shadowLight,
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: TextField(
          controller: _searchController,
          onChanged: (_) => setState(() {}),
          decoration: InputDecoration(
            hintText: 'home.search_hint'.tr(),
            hintStyle: TextStyle(color: AppColors.textMuted, fontSize: 16),
            prefixIcon: Icon(
              Icons.search,
              color: AppColors.iconMuted,
              size: 24,
            ),
            suffixIcon: _searchController.text.isNotEmpty
                ? IconButton(
                    icon: Icon(Icons.close, color: AppColors.iconMuted, size: 20),
                    onPressed: () {
                      _searchController.clear();
                      setState(() {});
                    },
                  )
                : null,
            border: InputBorder.none,
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 20,
              vertical: 14,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildBottomNav() {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 16),
      decoration: BoxDecoration(
        color: AppColors.surfaceWhite,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, -2),
          ),
        ],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [
          IconButton(
            icon: Icon(
              _selectedNavIndex == 0 ? Icons.home : Icons.home_outlined,
              color: _selectedNavIndex == 0 ? AppColors.button : AppColors.textPrimary,
              size: 28,
            ),
            onPressed: () => setState(() => _selectedNavIndex = 0),
          ),
          IconButton(
            icon: Icon(
              _selectedNavIndex == 1 ? Icons.favorite : Icons.favorite_border,
              color: _selectedNavIndex == 1 ? Colors.pink : AppColors.textPrimary,
              size: 32,
            ),
            onPressed: () => setState(() => _selectedNavIndex = 1),
          ),
          IconButton(
            icon: Icon(
              _selectedNavIndex == 2 ? Icons.settings : Icons.settings_outlined,
              color: _selectedNavIndex == 2 ? AppColors.button : AppColors.textPrimary,
              size: 28,
            ),
            onPressed: () => setState(() => _selectedNavIndex = 2),
          ),
        ],
      ),
    );
  }
}

class _CategoryCard extends StatelessWidget {
  final CategoryModel category;
  final String languageCode;
  final VoidCallback onTap;
  final VoidCallback? onLongPress;

  const _CategoryCard({
    required this.category,
    required this.languageCode,
    required this.onTap,
    this.onLongPress,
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
          child: Column(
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
                      path: category.image,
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
                  category.getName(languageCode),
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
        ),
      ),
    );
  }
}
