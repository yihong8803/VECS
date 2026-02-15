import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:vecs/features/splash/presentation/pages/splash_page.dart';
import 'package:vecs/features/auth/presentation/pages/sign_up_page.dart';
import 'package:vecs/features/auth/presentation/pages/login_page.dart';
import 'package:vecs/features/onboarding/presentation/pages/onboarding_page.dart';
import 'package:vecs/features/onboarding/presentation/pages/choose_language_page.dart';
import 'package:vecs/features/onboarding/presentation/pages/choose_role_page.dart';
import 'package:vecs/features/home/presentation/pages/home_page.dart';
import 'package:vecs/features/home/presentation/pages/category_page.dart';
import 'package:vecs/features/home/presentation/pages/add_card_page.dart';
import 'package:vecs/features/home/presentation/pages/edit_category_page.dart';
import 'package:vecs/features/home/presentation/pages/add_category_page.dart';
import 'package:vecs/features/settings/presentation/pages/settings_page.dart';
import 'package:vecs/features/settings/presentation/pages/privacy_policy_page.dart';
import 'package:vecs/features/settings/presentation/pages/about_us_page.dart';
import 'package:vecs/core/routes/app_routes.dart';
import 'package:vecs/features/home/data/models/word_model.dart';
import 'package:vecs/features/home/data/models/category_model.dart';

class RouteGenerator {
  static Route<dynamic> generateRoute(RouteSettings settings) {
    switch (settings.name) {
      case AppRoutes.splash:
        return MaterialPageRoute(builder: (_) => const SplashPage());
      case AppRoutes.signUp:
        return MaterialPageRoute(builder: (_) => const SignUpPage());
      case AppRoutes.login:
        return MaterialPageRoute(builder: (_) => const LoginPage());
      case AppRoutes.onboarding:
        return MaterialPageRoute(builder: (_) => const OnboardingPage());
      case AppRoutes.chooseLanguage: {
        final fromSettings = settings.arguments is Map && (settings.arguments as Map)['fromSettings'] == true;
        return MaterialPageRoute(
          builder: (_) => ChooseLanguagePage(fromSettings: fromSettings),
        );
      }
      case AppRoutes.chooseRole:
        return MaterialPageRoute(builder: (_) => const ChooseRolePage());
      case AppRoutes.home:
        return MaterialPageRoute(builder: (_) => const HomePage());
      case AppRoutes.category: {
        String categoryId = 'action';
        String categoryName = 'ACTION';
        final args = settings.arguments;
        if (args is Map<String, String>) {
          categoryId = args['categoryId'] ?? categoryId;
          categoryName = args['categoryName'] ?? categoryName;
        }
        return MaterialPageRoute(
          builder: (_) => CategoryPage(
            categoryId: categoryId,
            categoryName: categoryName,
          ),
        );
      }
      case AppRoutes.addCard: {
        final args = settings.arguments;
        final map = args is Map ? args : <String, dynamic>{};
        final categoryId = (map['categoryId'] ?? 'action') as String;
        WordModel? existingWord;
        int? wordIndex;
        if (map['word'] != null && map['word'] is WordModel) {
          existingWord = map['word'] as WordModel;
          wordIndex = map['wordIndex'] as int?;
        }
        return MaterialPageRoute(
          builder: (_) => AddCardPage(
            categoryId: categoryId,
            existingWord: existingWord,
            wordIndex: wordIndex,
          ),
        );
      }
      case AppRoutes.editCategory: {
        final args = settings.arguments;
        final category = args is CategoryModel ? args : null;
        if (category == null) return _errorRoute();
        return MaterialPageRoute(
          builder: (_) => EditCategoryPage(category: category),
        );
      }
      case AppRoutes.addCategory:
        return MaterialPageRoute(
          builder: (_) => const AddCategoryPage(),
        );
      case AppRoutes.settings:
        return MaterialPageRoute(
          builder: (_) => const SettingsPage(),
        );
      case AppRoutes.privacyPolicy:
        return MaterialPageRoute(
          builder: (_) => const PrivacyPolicyPage(),
        );
      case AppRoutes.aboutUs:
        return MaterialPageRoute(
          builder: (_) => const AboutUsPage(),
        );
      default:
        return _errorRoute();
    }
  }

  static Route<dynamic> _errorRoute() {
    return MaterialPageRoute(
      builder: (_) {
        return Scaffold(
          appBar: AppBar(title: Text('common.error'.tr())),
          body: Center(child: Text('common.page_not_found'.tr())),
        );
      },
    );
  }
}
