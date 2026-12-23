import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import '../../../Core/widgets/status_badge.dart';
import '../../../Core/theme/app_colors.dart';
import '../../../Core/theme/app_theme.dart';
import 'reports_screen.dart';
import 'settings_screen.dart';
import 'staff_management_screen.dart';

class MoreScreen extends StatelessWidget {
  const MoreScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'More',
            style: AppTheme.headingStyle(fontSize: 18),
          ),
          const SizedBox(height: 6),
          const Text(
            'Manage staff, analytics reports, and restaurant settings',
            style: TextStyle(
              color: AppColors.textSecondary,
              fontSize: 13.5,
            ),
          ),
          const SizedBox(height: 20),
          _MoreActionCard(
            icon: FontAwesomeIcons.chartColumn,
            title: 'Reports',
            subtitle: 'Revenue, Orders, Customers & Top Dishes',
            onTap: () {
              Navigator.of(context).push(
                MaterialPageRoute(builder: (_) => const ReportsScreen()),
              );
            },
          ),
          const SizedBox(height: 12),
          _MoreActionCard(
            icon: FontAwesomeIcons.idBadge,
            title: 'Staff Management',
            subtitle: 'Chef, Waiter, Reception & Kitchen Staff',
            onTap: () {
              Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (_) => const StaffManagementScreen(),
                ),
              );
            },
          ),
          const SizedBox(height: 12),
          _MoreActionCard(
            icon: FontAwesomeIcons.gear,
            title: 'Settings',
            subtitle: 'Restaurant info, printers, payments & preferences',
            onTap: () {
              Navigator.of(context).push(
                MaterialPageRoute(builder: (_) => const SettingsScreen()),
              );
            },
          ),
        ],
      ),
    );
  }
}

class _MoreActionCard extends StatelessWidget {
  const _MoreActionCard({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  final FaIconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(18),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: AppColors.border),
        ),
        child: Row(
          children: [
            Container(
              width: 48,
              height: 48,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: AppColors.surfaceElevated,
                borderRadius: BorderRadius.circular(14),
              ),
              child: BreworaIcon(icon, color: AppColors.accent, size: 19),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: AppTheme.headingStyle(
                      fontSize: 16.5,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    subtitle,
                    style: const TextStyle(
                      color: AppColors.textSecondary,
                      fontSize: 12.5,
                    ),
                  ),
                ],
              ),
            ),
            const BreworaIcon(
              FontAwesomeIcons.chevronRight,
              color: AppColors.textMuted,
              size: 13,
            ),
          ],
        ),
      ),
    );
  }
}
