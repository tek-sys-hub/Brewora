import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import '../../../Core/theme/app_colors.dart';
import '../../../Core/theme/app_theme.dart';
import '../../../Core/widgets/animated_search_bar.dart';
import '../../../Core/widgets/status_badge.dart';
import '../models/admin_models.dart';
import 'order_details_screen.dart';

class OrdersScreen extends StatefulWidget {
  const OrdersScreen({
    super.key,
    required this.orders,
    required this.onUpdateOrder,
    required this.onDeclineOrder,
  });

  final List<OrderModel> orders;
  final ValueChanged<OrderModel> onUpdateOrder;
  final ValueChanged<String> onDeclineOrder;

  @override
  State<OrdersScreen> createState() => _OrdersScreenState();
}

class _OrdersScreenState extends State<OrdersScreen> {
  String _selectedFilter = 'All';
  String _searchQuery = '';
  bool _isSearchOpen = false;
  final TextEditingController _searchController = TextEditingController();
  final FocusNode _searchFocusNode = FocusNode();

  static const List<String> _filters = ['All', 'Pending', 'Preparing', 'Served'];

  @override
  void dispose() {
    _searchController.dispose();
    _searchFocusNode.dispose();
    super.dispose();
  }

  void _toggleSearch() {
    setState(() {
      _isSearchOpen = !_isSearchOpen;
      if (_isSearchOpen) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (mounted) _searchFocusNode.requestFocus();
        });
      } else {
        _searchQuery = '';
        _searchController.clear();
        _searchFocusNode.unfocus();
      }
    });
  }

  List<OrderModel> get _filteredOrders {
    return widget.orders.where((order) {
      final matchesFilter = switch (_selectedFilter) {
        'Pending' => order.status == OrderStatus.pending,
        'Preparing' => order.status == OrderStatus.preparing ||
            order.status == OrderStatus.readyToServe,
        'Served' => order.status == OrderStatus.served ||
            order.status == OrderStatus.delivered,
        _ => true,
      };
      final q = _searchQuery.trim().toLowerCase();
      final matchesSearch = q.isEmpty ||
          order.tableName.toLowerCase().contains(q) ||
          order.id.toLowerCase().contains(q) ||
          order.items.any((item) => item.name.toLowerCase().contains(q));
      return matchesFilter && matchesSearch;
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    final orders = _filteredOrders;

    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header with sole Search icon button
          Row(
            children: [
              Expanded(
                child: Text(
                  'Orders',
                  style: AppTheme.headingStyle(fontSize: 18),
                ),
              ),
              BreworaSearchToggleButton(
                isOpen: _isSearchOpen,
                onPressed: _toggleSearch,
              ),
              IconButton(
                onPressed: () {},
                splashRadius: 20,
                icon: const BreworaIcon(
                  FontAwesomeIcons.ellipsisVertical,
                  color: AppColors.textSecondary,
                  size: 17,
                ),
              ),
            ],
          ),

          // Shared animated collapsible search bar
          BreworaAnimatedSearchBar(
            isOpen: _isSearchOpen,
            controller: _searchController,
            focusNode: _searchFocusNode,
            hintText: 'Search order...',
            query: _searchQuery,
            onChanged: (val) => setState(() => _searchQuery = val),
            onClear: () {
              _searchController.clear();
              setState(() => _searchQuery = '');
            },
          ),
          const SizedBox(height: 14),

          // Filter pills
          SizedBox(
            height: 36,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: _filters.length,
              separatorBuilder: (_, _) => const SizedBox(width: 8),
              itemBuilder: (context, index) {
                final filter = _filters[index];
                final isSelected = _selectedFilter == filter;
                return GestureDetector(
                  onTap: () => setState(() => _selectedFilter = filter),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 160),
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: isSelected
                          ? AppColors.accent
                          : AppColors.surfaceElevated,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(
                        color: isSelected ? AppColors.accent : AppColors.border,
                      ),
                    ),
                    child: Text(
                      filter,
                      style: AppTheme.headingStyle(
                        color: isSelected
                            ? AppColors.onAccent
                            : AppColors.textSecondary,
                        fontSize: 13,
                        fontWeight:
                            isSelected ? FontWeight.w700 : FontWeight.w600,
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
          const SizedBox(height: 16),

          // Orders List
          Expanded(
            child: orders.isEmpty
                ? const Center(
                    child: Text(
                      'No orders found',
                      style: TextStyle(color: AppColors.textMuted),
                    ),
                  )
                : ListView.separated(
                    padding: const EdgeInsets.only(bottom: 24),
                    itemCount: orders.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 12),
                    itemBuilder: (context, index) {
                      final order = orders[index];
                      return _OrderListTile(
                        order: order,
                        onTap: () {
                          Navigator.of(context).push(
                            MaterialPageRoute(
                              builder: (_) => OrderDetailsScreen(
                                order: order,
                                onUpdateOrder: widget.onUpdateOrder,
                                onDeclineOrder: widget.onDeclineOrder,
                              ),
                            ),
                          );
                        },
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}

class _OrderListTile extends StatelessWidget {
  const _OrderListTile({
    required this.order,
    required this.onTap,
  });

  final OrderModel order;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final itemLabel = order.itemCount == 1 ? '1 item' : '${order.itemCount} items';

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
            Container(
              width: 46,
              height: 46,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: AppColors.surfaceElevated,
                borderRadius: BorderRadius.circular(12),
              ),
              child: const BreworaIcon(
                FontAwesomeIcons.chair,
                color: AppColors.accent,
                size: 18,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    order.tableName,
                    style: AppTheme.headingStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '$itemLabel • ${AdminMockData.formatNpr(order.totalAmount)}',
                    style: const TextStyle(
                      color: AppColors.textSecondary,
                      fontSize: 12.5,
                    ),
                  ),
                ],
              ),
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                StatusBadge(
                  label: order.status.label,
                  backgroundColor: order.status.badgeColor,
                  textColor: order.status.badgeTextColor,
                  compact: true,
                ),
                const SizedBox(height: 6),
                Text(
                  order.timeAgo,
                  style: const TextStyle(
                    color: AppColors.textMuted,
                    fontSize: 11.5,
                  ),
                ),
              ],
            ),
            const SizedBox(width: 10),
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
