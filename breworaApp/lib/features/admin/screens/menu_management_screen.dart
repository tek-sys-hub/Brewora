import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import '../../../Core/theme/app_colors.dart';
import '../../../Core/theme/app_theme.dart';
import '../../../Core/widgets/animated_search_bar.dart';
import '../../../Core/widgets/status_badge.dart';
import '../models/admin_models.dart';
import 'menu_item_editor_screen.dart';

class MenuManagementScreen extends StatefulWidget {
  const MenuManagementScreen({
    super.key,
    required this.items,
    required this.onAddItem,
    required this.onUpdateItem,
    required this.onDeleteItem,
  });

  final List<MenuItemModel> items;
  final ValueChanged<MenuItemModel> onAddItem;
  final ValueChanged<MenuItemModel> onUpdateItem;
  final ValueChanged<String> onDeleteItem;

  @override
  State<MenuManagementScreen> createState() => _MenuManagementScreenState();
}

class _MenuManagementScreenState extends State<MenuManagementScreen> {
  MenuCategory _selectedCategory = MenuCategory.all;
  String _searchQuery = '';
  bool _isSearchOpen = false;
  final TextEditingController _searchController = TextEditingController();
  final FocusNode _searchFocusNode = FocusNode();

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

  List<MenuItemModel> get _filteredItems {
    return widget.items.where((item) {
      final matchesCat = _selectedCategory == MenuCategory.all ||
          item.category == _selectedCategory;
      final q = _searchQuery.trim().toLowerCase();
      final matchesSearch = q.isEmpty || item.name.toLowerCase().contains(q);
      return matchesCat && matchesSearch;
    }).toList();
  }

  void _openItemEditor({MenuItemModel? existing}) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => MenuItemEditorScreen(
          existing: existing,
          onSave: (item) {
            if (existing != null) {
              widget.onUpdateItem(item);
            } else {
              widget.onAddItem(item);
            }
          },
          onDelete: existing != null ? widget.onDeleteItem : null,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final items = _filteredItems;

    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Top Nav Bar with sole Search & Add icon buttons
          Row(
            children: [
              Expanded(
                child: Text(
                  'Menu Management',
                  style: AppTheme.headingStyle(fontSize: 18),
                ),
              ),
              BreworaSearchToggleButton(
                isOpen: _isSearchOpen,
                onPressed: _toggleSearch,
              ),
              IconButton(
                onPressed: () => _openItemEditor(),
                splashRadius: 20,
                icon: const BreworaIcon(
                  FontAwesomeIcons.plus,
                  color: AppColors.accent,
                  size: 18,
                ),
              ),
            ],
          ),

          // Shared animated collapsible search bar
          BreworaAnimatedSearchBar(
            isOpen: _isSearchOpen,
            controller: _searchController,
            focusNode: _searchFocusNode,
            hintText: 'Search menu...',
            query: _searchQuery,
            onChanged: (val) => setState(() => _searchQuery = val),
            onClear: () {
              _searchController.clear();
              setState(() => _searchQuery = '');
            },
          ),
          const SizedBox(height: 14),

          // Category chips
          SizedBox(
            height: 36,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: MenuCategory.values.length,
              separatorBuilder: (_, _) => const SizedBox(width: 8),
              itemBuilder: (context, index) {
                final cat = MenuCategory.values[index];
                final selected = _selectedCategory == cat;
                return GestureDetector(
                  onTap: () => setState(() => _selectedCategory = cat),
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
                        color: selected ? AppColors.accent : AppColors.border,
                      ),
                    ),
                    child: Text(
                      cat.label,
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
          const SizedBox(height: 14),

          // Menu list (tap any item to open full minimal editor)
          Expanded(
            child: items.isEmpty
                ? const Center(
                    child: Text(
                      'No menu items found',
                      style: TextStyle(color: AppColors.textMuted),
                    ),
                  )
                : ListView.separated(
                    padding: const EdgeInsets.only(bottom: 24),
                    itemCount: items.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 10),
                    itemBuilder: (context, index) {
                      final item = items[index];
                      return InkWell(
                        onTap: () => _openItemEditor(existing: item),
                        borderRadius: BorderRadius.circular(18),
                        child: Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: AppColors.surface,
                            borderRadius: BorderRadius.circular(18),
                            border: Border.all(color: AppColors.border),
                          ),
                          child: Row(
                            children: [
                              FoodThumbnail(
                                icon: item.icon,
                                accentColor: item.accentColor,
                                imagePath: item.imagePath,
                                size: 52,
                              ),
                              const SizedBox(width: 14),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      item.name,
                                      style: AppTheme.headingStyle(
                                        fontSize: 15.5,
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      '${AdminMockData.formatNpr(item.price)} • ${item.prepTimeMins} min',
                                      style: const TextStyle(
                                        color: AppColors.textSecondary,
                                        fontSize: 13,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              const Padding(
                                padding: EdgeInsets.only(right: 6),
                                child: BreworaIcon(
                                  FontAwesomeIcons.chevronRight,
                                  color: AppColors.textMuted,
                                  size: 13,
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
    );
  }
}
