import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import '../../../Core/theme/app_colors.dart';
import '../../../Core/theme/app_theme.dart';
import '../../../Core/widgets/brewora_chart.dart';
import '../../../Core/widgets/status_badge.dart';
import '../models/admin_models.dart';
import 'notifications_screen.dart';
import 'reports_screen.dart';
import 'staff_editor_screen.dart';
import 'staff_management_screen.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({
    super.key,
    required this.onNavigateTab,
  });

  final ValueChanged<int> onNavigateTab;

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  late List<StaffMemberModel> _staff;

  @override
  void initState() {
    super.initState();
    _staff = AdminMockData.initialStaff();
  }

  void _openStaffEditor(StaffMemberModel member) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => StaffEditorScreen(
          existing: member,
          onSave: (updated) {
            setState(() {
              _staff = _staff
                  .map((m) => m.id == updated.id ? updated : m)
                  .toList();
            });
          },
          onDelete: (id) {
            setState(() {
              _staff = _staff.where((m) => m.id != id).toList();
            });
          },
        ),
      ),
    );
  }

  void _openStaffScreen() {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => StaffManagementScreen(
          initialStaff: _staff,
          onStaffChanged: (updated) {
            if (mounted) {
              setState(() => _staff = List<StaffMemberModel>.from(updated));
            }
          },
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final previewStaff = _staff.take(3).toList();
    final activeCount = _staff.where((s) => s.isActive).length;

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header
          Row(
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: const BoxDecoration(
                  shape: BoxShape.circle,
                  color: AppColors.accent,
                ),
                alignment: Alignment.center,
                child: Text(
                  'A',
                  style: AppTheme.headingStyle(
                    color: AppColors.onAccent,
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Hello, Admin',
                      style: AppTheme.headingStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 2),
                    const Text(
                      'Welcome back!',
                      style: TextStyle(
                        color: AppColors.textSecondary,
                        fontSize: 13,
                      ),
                    ),
                  ],
                ),
              ),
              IconButton(
                onPressed: () {
                  Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => const NotificationsScreen(),
                    ),
                  );
                },
                splashRadius: 20,
                icon: Stack(
                  clipBehavior: Clip.none,
                  children: [
                    const BreworaIcon(
                      FontAwesomeIcons.bell,
                      color: AppColors.textPrimary,
                      size: 20,
                    ),
                    Positioned(
                      right: -2,
                      top: -2,
                      child: Container(
                        width: 8,
                        height: 8,
                        decoration: const BoxDecoration(
                          shape: BoxShape.circle,
                          color: AppColors.accent,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),

          // Today's Revenue Card
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: AppColors.border),
            ),
            child: const Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        "Today's Revenue",
                        style: TextStyle(
                          color: AppColors.textSecondary,
                          fontSize: 13.5,
                        ),
                      ),
                      SizedBox(height: 6),
                      Text(
                        'NPR 24,750',
                        style: TextStyle(
                          color: AppColors.textPrimary,
                          fontSize: 25,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 0.3,
                        ),
                      ),
                      SizedBox(height: 6),
                      Row(
                        children: [
                          BreworaIcon(
                            FontAwesomeIcons.arrowUp,
                            color: AppColors.success,
                            size: 11,
                          ),
                          SizedBox(width: 4),
                          Text(
                            '12%',
                            style: TextStyle(
                              color: AppColors.success,
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                MiniBarChart(height: 44),
              ],
            ),
          ),
          const SizedBox(height: 14),

          // 2x2 KPI Grid
          Row(
            children: [
              Expanded(
                child: _KpiCard(
                  icon: FontAwesomeIcons.cartShopping,
                  trailingIcon: FontAwesomeIcons.bagShopping,
                  label: 'Total Orders',
                  value: '124',
                  trend: '8%',
                  onTap: () => widget.onNavigateTab(1),
                ),
              ),
              const SizedBox(width: 12),
              const Expanded(
                child: _KpiCard(
                  icon: FontAwesomeIcons.userGroup,
                  trailingIcon: FontAwesomeIcons.users,
                  label: 'Customers',
                  value: '98',
                  trend: '10%',
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: _KpiCard(
                  icon: FontAwesomeIcons.chair,
                  label: 'Occupied Tables',
                  value: '6 / 10',
                  onTap: () => widget.onNavigateTab(2),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _KpiCard(
                  icon: FontAwesomeIcons.clock,
                  label: 'Pending Orders',
                  value: '12',
                  onTap: () => widget.onNavigateTab(1),
                ),
              ),
            ],
          ),
          const SizedBox(height: 22),

          // Quick Actions
          Text(
            'Quick Actions',
            style: AppTheme.headingStyle(fontSize: 17.5),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: _QuickActionButton(
                  icon: FontAwesomeIcons.receipt,
                  label: 'Orders',
                  onTap: () => widget.onNavigateTab(1),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _QuickActionButton(
                  icon: FontAwesomeIcons.chair,
                  label: 'Tables',
                  onTap: () => widget.onNavigateTab(2),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _QuickActionButton(
                  icon: FontAwesomeIcons.utensils,
                  label: 'Menu',
                  onTap: () => widget.onNavigateTab(3),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _QuickActionButton(
                  icon: FontAwesomeIcons.chartColumn,
                  label: 'Reports',
                  onTap: () {
                    Navigator.of(context).push(
                      MaterialPageRoute(builder: (_) => const ReportsScreen()),
                    );
                  },
                ),
              ),
            ],
          ),
          const SizedBox(height: 22),

          // Staff Section
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  Text(
                    'Staff',
                    style: AppTheme.headingStyle(fontSize: 17.5),
                  ),
                  const SizedBox(width: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 9,
                      vertical: 3,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.surfaceElevated,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: AppColors.border),
                    ),
                    child: Text(
                      '$activeCount Active',
                      style: const TextStyle(
                        color: AppColors.success,
                        fontSize: 11.5,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
              TextButton(
                onPressed: _openStaffScreen,
                style: TextButton.styleFrom(
                  foregroundColor: AppColors.accent,
                  padding: const EdgeInsets.symmetric(horizontal: 8),
                  minimumSize: Size.zero,
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      'View More',
                      style: AppTheme.headingStyle(
                        color: AppColors.accent,
                        fontSize: 13.5,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(width: 6),
                    const BreworaIcon(
                      FontAwesomeIcons.chevronRight,
                      color: AppColors.accent,
                      size: 11,
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),

          ...previewStaff.map(
            (member) => Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: _StaffTile(
                member: member,
                onTap: () => _openStaffEditor(member),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _QuickActionButton extends StatelessWidget {
  const _QuickActionButton({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  final FaIconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 6),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppColors.border),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 38,
              height: 38,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: AppColors.accent.withValues(alpha: 0.14),
                borderRadius: BorderRadius.circular(12),
              ),
              child: BreworaIcon(
                icon,
                color: AppColors.accent,
                size: 16,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppTheme.headingStyle(
                fontSize: 12.5,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _StaffTile extends StatelessWidget {
  const _StaffTile({
    required this.member,
    required this.onTap,
  });

  final StaffMemberModel member;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(18),
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: AppColors.border),
        ),
        child: Row(
          children: [
            StaffAvatar(
              icon: member.icon,
              avatarColor: member.avatarColor,
              imagePath: member.imagePath,
              size: 44,
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    member.role,
                    style: AppTheme.headingStyle(
                      fontSize: 15.5,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    member.email,
                    style: const TextStyle(
                      color: AppColors.textSecondary,
                      fontSize: 12.5,
                    ),
                  ),
                ],
              ),
            ),
            StatusBadge(
              label: member.isActive ? 'Active' : 'Offline',
              backgroundColor: member.isActive
                  ? AppColors.successBadgeBg
                  : AppColors.surfaceElevated,
              textColor:
                  member.isActive ? Colors.white : AppColors.textMuted,
              compact: true,
            ),
          ],
        ),
      ),
    );
  }
}

class _KpiCard extends StatelessWidget {
  const _KpiCard({
    required this.icon,
    required this.label,
    required this.value,
    this.trailingIcon,
    this.trend,
    this.onTap,
  });

  final FaIconData icon;
  final FaIconData? trailingIcon;
  final String label;
  final String value;
  final String? trend;
  final VoidCallback? onTap;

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
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                BreworaIcon(icon, color: AppColors.accent, size: 18),
                if (trailingIcon != null)
                  BreworaIcon(
                    trailingIcon!,
                    color: AppColors.accent.withValues(alpha: 0.7),
                    size: 15,
                  ),
              ],
            ),
            const SizedBox(height: 14),
            Text(
              label,
              style: const TextStyle(
                color: AppColors.textSecondary,
                fontSize: 12.5,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              value,
              style: const TextStyle(
                color: AppColors.textPrimary,
                fontSize: 22,
                fontWeight: FontWeight.w700,
              ),
            ),
            if (trend != null) ...[
              const SizedBox(height: 6),
              Row(
                children: [
                  const BreworaIcon(
                    FontAwesomeIcons.arrowUp,
                    color: AppColors.success,
                    size: 10,
                  ),
                  const SizedBox(width: 4),
                  Text(
                    trend!,
                    style: const TextStyle(
                      color: AppColors.success,
                      fontSize: 12.5,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }
}
