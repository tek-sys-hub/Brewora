import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import '../../../Core/theme/app_colors.dart';
import '../../../Core/widgets/brewora_background.dart';
import '../../../Core/widgets/status_badge.dart';
import '../models/admin_models.dart';
import 'dashboard_screen.dart';
import 'menu_management_screen.dart';
import 'more_screen.dart';
import 'orders_screen.dart';
import 'tables_screen.dart';

class AdminShell extends StatefulWidget {
  const AdminShell({super.key});

  @override
  State<AdminShell> createState() => _AdminShellState();
}

class _AdminShellState extends State<AdminShell> {
  int _currentIndex = 0;

  late List<OrderModel> _orders;
  late List<TableModel> _tables;
  late List<MenuItemModel> _menuItems;

  @override
  void initState() {
    super.initState();
    _orders = AdminMockData.initialOrders();
    _tables = AdminMockData.initialTables();
    _menuItems = AdminMockData.initialMenuItems();
  }

  void _updateOrder(OrderModel updated) {
    setState(() {
      _orders = _orders
          .map((o) => o.id == updated.id ? updated : o)
          .toList();
    });
  }

  void _declineOrder(String id) {
    setState(() {
      _orders = _orders.where((o) => o.id != id).toList();
    });
  }

  void _updateTable(TableModel updated) {
    setState(() {
      _tables = _tables
          .map((t) => t.code == updated.code ? updated : t)
          .toList();
    });
  }

  void _addTable() {
    setState(() {
      final nextNum = _tables.length + 1;
      _tables = [
        ..._tables,
        TableModel(code: 'T$nextNum', status: TableStatus.available),
      ];
    });
  }

  void _addMenuItem(MenuItemModel item) {
    setState(() {
      _menuItems = [..._menuItems, item];
    });
  }

  void _updateMenuItem(MenuItemModel updated) {
    setState(() {
      _menuItems = _menuItems
          .map((m) => m.id == updated.id ? updated : m)
          .toList();
    });
  }

  void _deleteMenuItem(String id) {
    setState(() {
      _menuItems = _menuItems.where((m) => m.id != id).toList();
    });
  }

  @override
  Widget build(BuildContext context) {
    final pages = [
      DashboardScreen(
        onNavigateTab: (index) => setState(() => _currentIndex = index),
      ),
      OrdersScreen(
        orders: _orders,
        onUpdateOrder: _updateOrder,
        onDeclineOrder: _declineOrder,
      ),
      TablesScreen(
        tables: _tables,
        onUpdateTable: _updateTable,
        onAddTable: _addTable,
      ),
      MenuManagementScreen(
        items: _menuItems,
        onAddItem: _addMenuItem,
        onUpdateItem: _updateMenuItem,
        onDeleteItem: _deleteMenuItem,
      ),
      const MoreScreen(),
    ];

    return Scaffold(
      body: BreworaBackground(
        child: SafeArea(
          bottom: false,
          child: IndexedStack(
            index: _currentIndex,
            children: pages,
          ),
        ),
      ),
      bottomNavigationBar: _BreworaBottomNav(
        currentIndex: _currentIndex,
        onTap: (index) => setState(() => _currentIndex = index),
      ),
    );
  }
}

class _BreworaBottomNav extends StatelessWidget {
  const _BreworaBottomNav({
    required this.currentIndex,
    required this.onTap,
  });

  final int currentIndex;
  final ValueChanged<int> onTap;

  static const List<_NavItem> _items = [
    _NavItem(label: 'Home', icon: FontAwesomeIcons.solidHouse),
    _NavItem(label: 'Orders', icon: FontAwesomeIcons.receipt),
    _NavItem(label: 'Tables', icon: FontAwesomeIcons.chair),
    _NavItem(label: 'Menu', icon: FontAwesomeIcons.bookOpen),
    _NavItem(label: 'More', icon: FontAwesomeIcons.bars),
  ];

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: Color(0xFF140D09),
        border: Border(
          top: BorderSide(color: AppColors.border, width: 1),
        ),
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
          child: Row(
            children: List.generate(_items.length, (index) {
              final item = _items[index];
              final isActive = index == currentIndex;
              return Expanded(
                child: InkWell(
                  onTap: () => onTap(index),
                  borderRadius: BorderRadius.circular(12),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 4),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        BreworaIcon(
                          item.icon,
                          color: isActive
                              ? AppColors.accent
                              : AppColors.textMuted,
                          size: 18,
                        ),
                        const SizedBox(height: 5),
                        Text(
                          item.label,
                          style: TextStyle(
                            color: isActive
                                ? AppColors.accent
                                : AppColors.textMuted,
                            fontSize: 11,
                            fontWeight: isActive
                                ? FontWeight.w600
                                : FontWeight.w400,
                          ),
                        ),
                        const SizedBox(height: 4),
                        AnimatedContainer(
                          duration: const Duration(milliseconds: 180),
                          width: isActive ? 20 : 0,
                          height: 2.5,
                          decoration: BoxDecoration(
                            color: AppColors.accent,
                            borderRadius: BorderRadius.circular(2),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            }),
          ),
        ),
      ),
    );
  }
}

class _NavItem {
  const _NavItem({
    required this.label,
    required this.icon,
  });

  final String label;
  final FaIconData icon;
}
