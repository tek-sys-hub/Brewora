import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import '../../../Core/theme/app_colors.dart';
import '../../../Core/theme/app_theme.dart';
import '../../../Core/widgets/brewora_background.dart';
import '../../../Core/widgets/status_badge.dart';

enum NotificationType { order, table, kitchen, system }

class AdminNotificationModel {
  const AdminNotificationModel({
    required this.id,
    required this.title,
    required this.message,
    required this.timeAgo,
    required this.type,
    required this.icon,
    required this.accentColor,
    this.isRead = false,
  });

  final String id;
  final String title;
  final String message;
  final String timeAgo;
  final NotificationType type;
  final FaIconData icon;
  final Color accentColor;
  final bool isRead;

  AdminNotificationModel copyWith({bool? isRead}) {
    return AdminNotificationModel(
      id: id,
      title: title,
      message: message,
      timeAgo: timeAgo,
      type: type,
      icon: icon,
      accentColor: accentColor,
      isRead: isRead ?? this.isRead,
    );
  }
}

class NotificationsScreen extends StatefulWidget {
  const NotificationsScreen({super.key});

  @override
  State<NotificationsScreen> createState() => _NotificationsScreenState();
}

class _NotificationsScreenState extends State<NotificationsScreen> {
  String _selectedFilter = 'All';

  static const List<String> _filters = ['All', 'Unread', 'Orders', 'Tables'];

  List<AdminNotificationModel> _notifications = const [
    AdminNotificationModel(
      id: 'N1',
      title: 'New Order • Table T3',
      message: 'Margherita Pizza × 1, Latte × 1 (NPR 720) placed.',
      timeAgo: '2m ago',
      type: NotificationType.order,
      icon: FontAwesomeIcons.receipt,
      accentColor: AppColors.warning,
      isRead: false,
    ),
    AdminNotificationModel(
      id: 'N2',
      title: 'Order Ready • Table T5',
      message: 'Kitchen marked order #ORD-105 ready to serve.',
      timeAgo: '6m ago',
      type: NotificationType.kitchen,
      icon: FontAwesomeIcons.bellConcierge,
      accentColor: AppColors.success,
      isRead: false,
    ),
    AdminNotificationModel(
      id: 'N3',
      title: 'Table T2 Occupied',
      message: '4 guests seated at Table T2 by Reception.',
      timeAgo: '14m ago',
      type: NotificationType.table,
      icon: FontAwesomeIcons.chair,
      accentColor: AppColors.info,
      isRead: false,
    ),
    AdminNotificationModel(
      id: 'N4',
      title: 'Daily Milestone Reached',
      message: 'Today’s revenue crossed NPR 24,000 (+12% vs yesterday).',
      timeAgo: '1h ago',
      type: NotificationType.system,
      icon: FontAwesomeIcons.chartLine,
      accentColor: AppColors.accent,
      isRead: true,
    ),
    AdminNotificationModel(
      id: 'N5',
      title: 'Order Delivered • Table T2',
      message: 'Latte × 1 (NPR 240) completed and billed.',
      timeAgo: '2h ago',
      type: NotificationType.order,
      icon: FontAwesomeIcons.check,
      accentColor: AppColors.success,
      isRead: true,
    ),
  ];

  List<AdminNotificationModel> get _filtered {
    return _notifications.where((n) {
      return switch (_selectedFilter) {
        'Unread' => !n.isRead,
        'Orders' =>
          n.type == NotificationType.order || n.type == NotificationType.kitchen,
        'Tables' => n.type == NotificationType.table,
        _ => true,
      };
    }).toList();
  }

  void _markAllRead() {
    setState(() {
      _notifications =
          _notifications.map((n) => n.copyWith(isRead: true)).toList();
    });
  }

  void _toggleRead(String id) {
    setState(() {
      _notifications = _notifications
          .map((n) => n.id == id ? n.copyWith(isRead: true) : n)
          .toList();
    });
  }

  @override
  Widget build(BuildContext context) {
    final items = _filtered;
    final hasUnread = _notifications.any((n) => !n.isRead);

    return Scaffold(
      body: BreworaBackground(
        child: SafeArea(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header
              Padding(
                padding: const EdgeInsets.fromLTRB(8, 6, 14, 8),
                child: Row(
                  children: [
                    IconButton(
                      onPressed: () => Navigator.of(context).pop(),
                      splashRadius: 20,
                      icon: const BreworaIcon(
                        FontAwesomeIcons.arrowLeft,
                        color: AppColors.textPrimary,
                        size: 18,
                      ),
                    ),
                    Expanded(
                      child: Text(
                        'Notifications',
                        style: AppTheme.headingStyle(fontSize: 18),
                      ),
                    ),
                    if (hasUnread)
                      TextButton(
                        onPressed: _markAllRead,
                        style: TextButton.styleFrom(
                          foregroundColor: AppColors.accent,
                          padding: const EdgeInsets.symmetric(horizontal: 8),
                        ),
                        child: Text(
                          'Mark all read',
                          style: AppTheme.headingStyle(
                            color: AppColors.accent,
                            fontSize: 12.5,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                  ],
                ),
              ),

              // Filter Pills
              SizedBox(
                height: 36,
                child: ListView.separated(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  scrollDirection: Axis.horizontal,
                  itemCount: _filters.length,
                  separatorBuilder: (_, _) => const SizedBox(width: 8),
                  itemBuilder: (context, index) {
                    final f = _filters[index];
                    final selected = _selectedFilter == f;
                    return GestureDetector(
                      onTap: () => setState(() => _selectedFilter = f),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 160),
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: selected
                              ? AppColors.accent
                              : AppColors.surfaceElevated,
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(
                            color: selected
                                ? AppColors.accent
                                : AppColors.border,
                          ),
                        ),
                        child: Text(
                          f,
                          style: AppTheme.headingStyle(
                            color: selected
                                ? AppColors.onAccent
                                : AppColors.textSecondary,
                            fontSize: 13,
                            fontWeight:
                                selected ? FontWeight.w700 : FontWeight.w600,
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),
              const SizedBox(height: 16),

              // Notification List
              Expanded(
                child: items.isEmpty
                    ? const Center(
                        child: Text(
                          'No notifications',
                          style: TextStyle(color: AppColors.textMuted),
                        ),
                      )
                    : ListView.separated(
                        padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
                        itemCount: items.length,
                        separatorBuilder: (_, _) => const SizedBox(height: 10),
                        itemBuilder: (context, index) {
                          final item = items[index];
                          return InkWell(
                            onTap: () => _toggleRead(item.id),
                            borderRadius: BorderRadius.circular(18),
                            child: Container(
                              padding: const EdgeInsets.all(14),
                              decoration: BoxDecoration(
                                color: item.isRead
                                    ? AppColors.surface.withValues(alpha: 0.72)
                                    : AppColors.surface,
                                borderRadius: BorderRadius.circular(18),
                                border: Border.all(
                                  color: item.isRead
                                      ? AppColors.border
                                      : AppColors.accent
                                          .withValues(alpha: 0.35),
                                ),
                              ),
                              child: Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Container(
                                    width: 42,
                                    height: 42,
                                    alignment: Alignment.center,
                                    decoration: BoxDecoration(
                                      color: item.accentColor
                                          .withValues(alpha: 0.14),
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                    child: BreworaIcon(
                                      item.icon,
                                      color: item.accentColor,
                                      size: 16,
                                    ),
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Row(
                                          children: [
                                            Expanded(
                                              child: Text(
                                                item.title,
                                                style: AppTheme.headingStyle(
                                                  fontSize: 14.5,
                                                  fontWeight: FontWeight.w700,
                                                ),
                                              ),
                                            ),
                                            Text(
                                              item.timeAgo,
                                              style: const TextStyle(
                                                color: AppColors.textMuted,
                                                fontSize: 11.5,
                                              ),
                                            ),
                                            if (!item.isRead) ...[
                                              const SizedBox(width: 6),
                                              Container(
                                                width: 7,
                                                height: 7,
                                                decoration: const BoxDecoration(
                                                  shape: BoxShape.circle,
                                                  color: AppColors.accent,
                                                ),
                                              ),
                                            ],
                                          ],
                                        ),
                                        const SizedBox(height: 4),
                                        Text(
                                          item.message,
                                          style: const TextStyle(
                                            color: AppColors.textSecondary,
                                            fontSize: 12.5,
                                            height: 1.35,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          );
                        },
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

