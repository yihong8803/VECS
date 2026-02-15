import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:vecs/core/constants/app_images.dart';
import 'package:vecs/core/theme/app_colors.dart';
import 'package:vecs/core/routes/app_routes.dart';

class SettingsPage extends StatefulWidget {
  const SettingsPage({super.key});

  @override
  State<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends State<SettingsPage> {
  bool _textToSpeechEnabled = true;
  bool _textLabelEnabled = true;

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
                    child: ListView(
                      children: [
                        _buildSettingTile(
                          title: 'settings.text_to_speech'.tr(),
                          trailing: Switch(
                            value: _textToSpeechEnabled,
                            onChanged: (v) => setState(() => _textToSpeechEnabled = v),
                            activeTrackColor: AppColors.button.withValues(alpha: 0.6),
                            thumbColor: WidgetStateProperty.resolveWith((states) {
                              if (states.contains(WidgetState.selected)) return AppColors.button;
                              return null;
                            }),
                          ),
                        ),
                        const Divider(height: 1),
                        _buildSettingTile(
                          title: 'settings.text_label'.tr(),
                          trailing: Switch(
                            value: _textLabelEnabled,
                            onChanged: (v) => setState(() => _textLabelEnabled = v),
                            activeTrackColor: AppColors.button.withValues(alpha: 0.6),
                            thumbColor: WidgetStateProperty.resolveWith((states) {
                              if (states.contains(WidgetState.selected)) return AppColors.button;
                              return null;
                            }),
                          ),
                        ),
                        const Divider(height: 1),
                        _buildSettingTile(
                          title: 'settings.languages'.tr(),
                          trailing: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                context.locale.languageCode == 'ms'
                                    ? 'settings.current_language_malay'.tr()
                                    : 'settings.current_language_english'.tr(),
                                style: TextStyle(
                                  fontSize: 14,
                                  color: AppColors.textMuted,
                                ),
                              ),
                              const SizedBox(width: 4),
                              Icon(Icons.chevron_right, color: AppColors.iconMuted, size: 24),
                            ],
                          ),
                          onTap: () {
                            Navigator.pushNamed(
                              context,
                              AppRoutes.chooseLanguage,
                              arguments: {'fromSettings': true},
                            );
                          },
                        ),
                        const Divider(height: 1),
                        _buildSettingTile(
                          title: 'settings.privacy_policy'.tr(),
                          trailing: Icon(Icons.chevron_right, color: AppColors.iconMuted, size: 24),
                          onTap: () {
                            Navigator.pushNamed(context, AppRoutes.privacyPolicy);
                          },
                        ),
                        const Divider(height: 1),
                        _buildSettingTile(
                          title: 'settings.about_us'.tr(),
                          trailing: Icon(Icons.chevron_right, color: AppColors.iconMuted, size: 24),
                          onTap: () {
                            Navigator.pushNamed(context, AppRoutes.aboutUs);
                          },
                        ),
                        const Divider(height: 1),
                        _buildSettingTile(
                          title: 'settings.logout'.tr(),
                          trailing: Icon(Icons.logout, color: AppColors.iconMuted, size: 24),
                          onTap: () {
                            Navigator.pushNamedAndRemoveUntil(
                              context,
                              AppRoutes.login,
                              (route) => false,
                            );
                          },
                        ),
                      ],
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
          const SizedBox(width: 48),
          Expanded(
            child: Text(
              'settings.title'.tr(),
              style: const TextStyle(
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

  Widget _buildSettingTile({
    required String title,
    required Widget trailing,
    VoidCallback? onTap,
  }) {
    final child = Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
      child: Row(
        children: [
          Text(
            title,
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w500,
              color: AppColors.textPrimary,
            ),
          ),
          const Spacer(),
          trailing,
        ],
      ),
    );
    if (onTap != null) {
      return InkWell(
        onTap: onTap,
        child: child,
      );
    }
    return child;
  }
}
