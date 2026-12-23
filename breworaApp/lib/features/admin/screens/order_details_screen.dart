import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import '../../../Core/theme/app_colors.dart';
import '../../../Core/theme/app_theme.dart';
import '../../../Core/widgets/brewora_background.dart';
import '../../../Core/widgets/status_badge.dart';
import '../models/admin_models.dart';

class OrderDetailsScreen extends StatefulWidget {
  const OrderDetailsScreen({
    super.key,
    required this.order,
    required this.onUpdateOrder,
    required this.onDeclineOrder,
  });

  final OrderModel order;
  final ValueChanged<OrderModel> onUpdateOrder;
  final ValueChanged<String> onDeclineOrder;

  @override
  State<OrderDetailsScreen> createState() => _OrderDetailsScreenState();
}

class _OrderDetailsScreenState extends State<OrderDetailsScreen> {
  late OrderModel _order;

  @override
  void initState() {
    super.initState();
    _order = widget.order;
  }

  void _advanceStatus() {
    final next = _order.status.nextStatus;
    if (next == null) return;
    final updated = _order.copyWith(status: next);
    setState(() => _order = updated);
    widget.onUpdateOrder(updated);
  }

  void _declineOrder() {
    widget.onDeclineOrder(_order.id);
    Navigator.of(context).pop();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('${_order.tableName} order declined'),
        backgroundColor: AppColors.logoutBg,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final itemLabel =
        _order.itemCount == 1 ? '1 Item' : '${_order.itemCount} Items';
    final nextLabel = _order.status.nextActionLabel;

    return Scaffold(
      body: BreworaBackground(
        child: SafeArea(
          child: Column(
            children: [
              // App bar
              Padding(
                padding: const EdgeInsets.fromLTRB(8, 8, 8, 8),
                child: Row(
                  children: [
                    IconButton(
                      onPressed: () => Navigator.of(context).pop(),
                      icon: const BreworaIcon(
                        FontAwesomeIcons.arrowLeft,
                        color: AppColors.textPrimary,
                        size: 18,
                      ),
                    ),
                    Expanded(
                      child: Text(
                        'Order Details',
                        textAlign: TextAlign.center,
                        style: AppTheme.headingStyle(fontSize: 18),
                      ),
                    ),
                    IconButton(
                      onPressed: () {},
                      icon: const BreworaIcon(
                        FontAwesomeIcons.ellipsisVertical,
                        color: AppColors.textSecondary,
                        size: 18,
                      ),
                    ),
                  ],
                ),
              ),

              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Order summary card
                      Container(
                        padding: const EdgeInsets.all(18),
                        decoration: BoxDecoration(
                          color: AppColors.surface,
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(color: AppColors.border),
                        ),
                        child: Column(
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  _order.tableName,
                                  style: AppTheme.headingStyle(fontSize: 20),
                                ),
                                StatusBadge(
                                  label: _order.status.label,
                                  backgroundColor: _order.status.badgeColor,
                                  textColor: _order.status.badgeTextColor,
                                ),
                              ],
                            ),
                            const SizedBox(height: 6),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  '$itemLabel • ${AdminMockData.formatNpr(_order.totalAmount)}',
                                  style: const TextStyle(
                                    color: AppColors.textSecondary,
                                    fontSize: 13.5,
                                  ),
                                ),
                                Text(
                                  _order.timeAgo,
                                  style: const TextStyle(
                                    color: AppColors.textMuted,
                                    fontSize: 12.5,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 16),
                            const Divider(),
                            const SizedBox(height: 14),

                            // Items list
                            ...List.generate(_order.items.length, (index) {
                              final item = _order.items[index];
                              return Padding(
                                padding: EdgeInsets.only(
                                  bottom: index == _order.items.length - 1
                                      ? 0
                                      : 14,
                                ),
                                child: Row(
                                  children: [
                                    FoodThumbnail(
                                      icon: item.icon,
                                      accentColor: item.accentColor,
                                      imagePath: item.imagePath,
                                      size: 48,
                                    ),
                                    const SizedBox(width: 14),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            item.name,
                                            style: AppTheme.headingStyle(
                                              fontSize: 15.5,
                                              fontWeight: FontWeight.w700,
                                            ),
                                          ),
                                          const SizedBox(height: 3),
                                          Text(
                                            AdminMockData.formatNpr(item.price),
                                            style: const TextStyle(
                                              color: AppColors.textSecondary,
                                              fontSize: 13,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                    Text(
                                      '× ${item.quantity}',
                                      style: const TextStyle(
                                        color: AppColors.textPrimary,
                                        fontSize: 14,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  ],
                                ),
                              );
                            }),

                            const SizedBox(height: 16),
                            const Divider(),
                            const SizedBox(height: 14),

                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                const Text(
                                  'Total Amount',
                                  style: TextStyle(
                                    color: AppColors.textSecondary,
                                    fontSize: 14.5,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                                Text(
                                  AdminMockData.formatNpr(_order.totalAmount),
                                  style: const TextStyle(
                                    color: AppColors.textPrimary,
                                    fontSize: 17,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 24),

                      // Order Status Timeline
                      Text(
                        'Order Status',
                        style: AppTheme.headingStyle(fontSize: 17),
                      ),
                      const SizedBox(height: 16),
                      _OrderStatusTimeline(
                        currentStep: _order.status.stepIndex,
                        placedTime: _order.timeAgo,
                      ),
                      const SizedBox(height: 26),

                      // Primary Action Button
                      if (nextLabel != null) ...[
                        SizedBox(
                          width: double.infinity,
                          height: 52,
                          child: ElevatedButton.icon(
                            onPressed: _advanceStatus,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppColors.accent,
                              foregroundColor: AppColors.onAccent,
                              elevation: 0,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(14),
                              ),
                            ),
                            icon: const BreworaIcon(
                              FontAwesomeIcons.kitchenSet,
                              size: 16,
                            ),
                            label: Text(
                              nextLabel,
                              style: const TextStyle(
                                fontSize: 15.5,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 12),
                      ],

                      // Secondary Decline Button
                      SizedBox(
                        width: double.infinity,
                        height: 50,
                        child: OutlinedButton.icon(
                          onPressed: _declineOrder,
                          style: OutlinedButton.styleFrom(
                            foregroundColor: AppColors.textPrimary,
                            side: const BorderSide(color: AppColors.border),
                            backgroundColor:
                                AppColors.surface.withValues(alpha: 0.5),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(14),
                            ),
                          ),
                          icon: const BreworaIcon(FontAwesomeIcons.xmark, size: 15),
                          label: const Text(
                            'Decline Order',
                            style: TextStyle(
                              fontSize: 14.5,
                              fontWeight: FontWeight.w600,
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
        ),
      ),
    );
  }
}

class _OrderStatusTimeline extends StatelessWidget {
  const _OrderStatusTimeline({
    required this.currentStep,
    required this.placedTime,
  });

  final int currentStep;
  final String placedTime;

  static const List<String> _steps = [
    'Order Placed',
    'Preparing',
    'Ready to Serve',
    'Served',
  ];

  @override
  Widget build(BuildContext context) {
    return Column(
      children: List.generate(_steps.length, (index) {
        final isReached = index <= currentStep;
        final isCurrent = index == currentStep;
        final isLast = index == _steps.length - 1;

        return Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Column(
              children: [
                Container(
                  width: 20,
                  height: 20,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: isCurrent
                        ? AppColors.warning.withValues(alpha: 0.25)
                        : Colors.transparent,
                    border: Border.all(
                      color: isReached
                          ? AppColors.warning
                          : AppColors.textMuted,
                      width: 2,
                    ),
                  ),
                  child: isReached
                      ? Center(
                          child: Container(
                            width: 8,
                            height: 8,
                            decoration: const BoxDecoration(
                              shape: BoxShape.circle,
                              color: AppColors.warning,
                            ),
                          ),
                        )
                      : null,
                ),
                if (!isLast)
                  Container(
                    width: 1.5,
                    height: 30,
                    color: index < currentStep
                        ? AppColors.warning.withValues(alpha: 0.7)
                        : AppColors.border,
                  ),
              ],
            ),
            const SizedBox(width: 14),
            Padding(
              padding: const EdgeInsets.only(top: 1),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    _steps[index],
                    style: TextStyle(
                      color: isReached
                          ? AppColors.textPrimary
                          : AppColors.textSecondary,
                      fontSize: 14.5,
                      fontWeight:
                          isCurrent ? FontWeight.w600 : FontWeight.w400,
                    ),
                  ),
                  if (index == 0)
                    Padding(
                      padding: const EdgeInsets.only(top: 2),
                      child: Text(
                        placedTime,
                        style: const TextStyle(
                          color: AppColors.textMuted,
                          fontSize: 12,
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ],
        );
      }),
    );
  }
}
