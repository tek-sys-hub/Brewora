import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import '../../../Core/widgets/status_badge.dart';
import '../../../Core/theme/app_colors.dart';
import '../../../Core/theme/app_theme.dart';
import '../../../Core/widgets/brewora_background.dart';
import 'notifications_screen.dart';
import 'splash_screen.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key, this.showBackButton = true});

  final bool showBackButton;

  static const List<_SettingItem> _settings = [
    _SettingItem(
      icon: FontAwesomeIcons.store,
      title: 'Restaurant Info',
      subtitle: 'Brewora Restaurant',
    ),
    _SettingItem(
      icon: FontAwesomeIcons.bell,
      title: 'Notifications',
      subtitle: 'Manage alerts',
    ),
    _SettingItem(
      icon: FontAwesomeIcons.print,
      title: 'Printer Settings',
      subtitle: 'Bill & kitchen printer',
    ),
    _SettingItem(
      icon: FontAwesomeIcons.creditCard,
      title: 'Payment Settings',
      subtitle: 'Cash / Card / Online',
    ),
    _SettingItem(
      icon: FontAwesomeIcons.moon,
      title: 'Appearance',
      subtitle: 'Dark / Light Mode',
    ),
    _SettingItem(
      icon: FontAwesomeIcons.globe,
      title: 'Language',
      subtitle: 'English',
    ),
    _SettingItem(
      icon: FontAwesomeIcons.circleInfo,
      title: 'About App',
      subtitle: 'v1.0.0',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final content = SafeArea(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: EdgeInsets.fromLTRB(showBackButton ? 8 : 20, 10, 20, 12),
            child: Row(
              children: [
                if (showBackButton)
                  IconButton(
                    onPressed: () => Navigator.of(context).pop(),
                    icon: const BreworaIcon(
                      FontAwesomeIcons.arrowLeft,
                      color: AppColors.textPrimary,
                      size: 18,
                    ),
                  ),
                Text(
                  'Settings',
                  style: AppTheme.headingStyle(fontSize: 18),
                ),
              ],
            ),
          ),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
              child: Column(
                children: [
                  Container(
                    decoration: BoxDecoration(
                      color: AppColors.surface,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: AppColors.border),
                    ),
                    child: Column(
                      children: List.generate(_settings.length, (index) {
                        final item = _settings[index];
                        final isLast = index == _settings.length - 1;
                        return Column(
                          children: [
                            ListTile(
                              contentPadding: const EdgeInsets.symmetric(
                                horizontal: 16,
                                vertical: 6,
                              ),
                              leading: Container(
                                width: 40,
                                height: 40,
                                alignment: Alignment.center,
                                decoration: BoxDecoration(
                                  color: AppColors.surfaceElevated,
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: BreworaIcon(
                                  item.icon,
                                  color: AppColors.accent,
                                  size: 16,
                                ),
                              ),
                              title: Text(
                                item.title,
                                style: AppTheme.headingStyle(
                                  fontSize: 15.5,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              subtitle: Text(
                                item.subtitle,
                                style: const TextStyle(
                                  color: AppColors.textSecondary,
                                  fontSize: 12.5,
                                ),
                              ),
                              trailing: const BreworaIcon(
                                FontAwesomeIcons.chevronRight,
                                color: AppColors.textMuted,
                                size: 13,
                              ),
                              onTap: () {
                                if (item.title == 'Notifications') {
                                  Navigator.of(context).push(
                                    MaterialPageRoute(
                                      builder: (_) =>
                                          const NotificationsScreen(),
                                    ),
                                  );
                                  return;
                                }
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(
                                    content: Text('${item.title} selected'),
                                    backgroundColor: AppColors.surfaceElevated,
                                  ),
                                );
                              },
                            ),
                            if (!isLast)
                              const Padding(
                                padding: EdgeInsets.symmetric(horizontal: 16),
                                child: Divider(),
                              ),
                          ],
                        );
                      }),
                    ),
                  ),
                  const SizedBox(height: 20),

                  // Logout button
                  SizedBox(
                    width: double.infinity,
                    height: 52,
                    child: ElevatedButton.icon(
                      onPressed: () {
                        Navigator.of(context).pushAndRemoveUntil(
                          MaterialPageRoute(
                            builder: (_) => const SplashScreen(),
                          ),
                          (_) => false,
                        );
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.logoutBg,
                        foregroundColor: AppColors.textPrimary,
                        elevation: 0,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                          side: BorderSide(
                            color: AppColors.danger.withValues(alpha: 0.35),
                          ),
                        ),
                      ),
                      icon: const BreworaIcon(
                        FontAwesomeIcons.rightFromBracket,
                        size: 16,
                      ),
                      label: const Text(
                        'Logout',
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                        ),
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

    if (!showBackButton) return content;

    return Scaffold(
      body: BreworaBackground(child: content),
    );
  }
}

class _SettingItem {
  const _SettingItem({
    required this.icon,
    required this.title,
    required this.subtitle,
  });

  final FaIconData icon;
  final String title;
  final String subtitle;
}
