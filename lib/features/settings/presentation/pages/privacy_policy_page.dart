import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:vecs/core/constants/app_images.dart';
import 'package:vecs/core/theme/app_colors.dart';

class PrivacyPolicyPage extends StatelessWidget {
  const PrivacyPolicyPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          Positioned.fill(
            child: Image.asset(
              AppImages.background,
              fit: BoxFit.cover,
            ),
          ),
          Container(
            decoration: BoxDecoration(
              color: AppColors.surfaceWhite,
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  AppColors.surfaceWhite,
                  AppColors.surfaceWhite,
                  AppColors.button.withValues(alpha: 0.08),
                ],
                stops: const [0.0, 0.6, 1.0],
              ),
            ),
            child: SafeArea(
              child: Column(
                children: [
                  _buildHeader(context),
                  Expanded(
                    child: SingleChildScrollView(
                      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'privacy.heading'.tr(),
                            style: TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                              color: AppColors.primaryBlue.withValues(alpha: 0.9),
                            ),
                          ),
                          const SizedBox(height: 20),
                          _bodyText('privacy.intro'.tr()),
                          const SizedBox(height: 16),
                          _bodyText('privacy.stored_intro'.tr()),
                          const SizedBox(height: 12),
                          _bullet('privacy.bullet_language'.tr()),
                          _bullet('privacy.bullet_audio'.tr()),
                          _bullet('privacy.bullet_favourites'.tr()),
                          const SizedBox(height: 16),
                          _bodyText('privacy.paragraph_use'.tr()),
                          const SizedBox(height: 16),
                          _bodyText('privacy.paragraph_audio'.tr()),
                          const SizedBox(height: 16),
                          _bodyText('privacy.paragraph_children'.tr()),
                          const SizedBox(height: 24),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 16),
      child: Row(
        children: [
          IconButton(
            icon: Icon(Icons.chevron_left, color: AppColors.textPrimary, size: 32),
            onPressed: () => Navigator.pop(context),
          ),
          Expanded(
            child: Text(
              'privacy.title'.tr(),
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: AppColors.textPrimary,
              ),
              textAlign: TextAlign.center,
            ),
          ),
          const SizedBox(width: 48),
        ],
      ),
    );
  }

  Widget _bodyText(String text) {
    return Text(
      text,
      style: TextStyle(
        fontSize: 15,
        height: 1.5,
        color: AppColors.textMuted,
      ),
    );
  }

  Widget _bullet(String text) {
    return Padding(
      padding: const EdgeInsets.only(left: 16, bottom: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '• ',
            style: TextStyle(
              fontSize: 15,
              height: 1.5,
              color: AppColors.textMuted,
            ),
          ),
          Expanded(
            child: Text(
              text,
              style: TextStyle(
                fontSize: 15,
                height: 1.5,
                color: AppColors.textMuted,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
