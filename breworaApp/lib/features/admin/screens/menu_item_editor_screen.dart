import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import '../../../Core/theme/app_colors.dart';
import '../../../Core/theme/app_theme.dart';
import '../../../Core/widgets/brewora_background.dart';
import '../../../Core/widgets/status_badge.dart';
import '../models/admin_models.dart';

class MenuItemEditorScreen extends StatefulWidget {
  const MenuItemEditorScreen({
    super.key,
    this.existing,
    required this.onSave,
    this.onDelete,
  });

  final MenuItemModel? existing;
  final ValueChanged<MenuItemModel> onSave;
  final ValueChanged<String>? onDelete;

  @override
  State<MenuItemEditorScreen> createState() => _MenuItemEditorScreenState();
}

class _MenuItemEditorScreenState extends State<MenuItemEditorScreen> {
  late final TextEditingController _nameController;
  late final TextEditingController _priceController;
  late final TextEditingController _prepTimeController;
  late final TextEditingController _descriptionController;

  late MenuCategory _category;
  late bool _isAvailable;
  String? _imagePath;
  bool _showImagePicker = false;

  bool get _isEditing => widget.existing != null;

  @override
  void initState() {
    super.initState();
    final item = widget.existing;
    _nameController = TextEditingController(text: item?.name ?? '');
    _priceController = TextEditingController(
      text: item != null ? item.price.toString() : '',
    );
    _prepTimeController = TextEditingController(
      text: (item?.prepTimeMins ?? 10).toString(),
    );
    _descriptionController = TextEditingController(
      text: item?.description ?? '',
    );
    _category = item?.category ?? MenuCategory.food;
    _isAvailable = item?.isAvailable ?? true;
    _imagePath = item?.imagePath ?? AdminMockData.sampleProductImages.first;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _priceController.dispose();
    _prepTimeController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  void _handleSave() {
    final name = _nameController.text.trim();
    final price = int.tryParse(_priceController.text.trim()) ?? 0;
    final prepTime = int.tryParse(_prepTimeController.text.trim()) ?? 10;
    final description = _descriptionController.text.trim();

    if (name.isEmpty || price <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please enter a valid item name and price'),
          backgroundColor: AppColors.logoutBg,
        ),
      );
      return;
    }

    final icon = switch (_category) {
      MenuCategory.drinks => FontAwesomeIcons.mugHot,
      MenuCategory.dessert => FontAwesomeIcons.cakeCandles,
      _ => FontAwesomeIcons.utensils,
    };

    final result = _isEditing
        ? widget.existing!.copyWith(
            name: name,
            price: price,
            category: _category,
            icon: icon,
            isAvailable: _isAvailable,
            imagePath: _imagePath,
            description: description,
            prepTimeMins: prepTime,
          )
        : MenuItemModel(
            id: 'M${DateTime.now().millisecondsSinceEpoch}',
            name: name,
            price: price,
            category: _category,
            icon: icon,
            accentColor: AppColors.accent,
            isAvailable: _isAvailable,
            imagePath: _imagePath,
            description: description,
            prepTimeMins: prepTime,
          );

    widget.onSave(result);
    Navigator.of(context).pop();
  }

  void _confirmDelete() {
    if (!_isEditing || widget.onDelete == null) return;
    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(18),
          side: const BorderSide(color: AppColors.border),
        ),
        title: Text(
          'Delete Item',
          style: AppTheme.headingStyle(fontSize: 18),
        ),
        content: Text(
          'Remove "${widget.existing!.name}" from the menu?',
          style: const TextStyle(color: AppColors.textSecondary),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text(
              'Cancel',
              style: TextStyle(color: AppColors.textSecondary),
            ),
          ),
          TextButton(
            onPressed: () {
              widget.onDelete!(widget.existing!.id);
              Navigator.of(ctx).pop();
              Navigator.of(context).pop();
            },
            child: const Text(
              'Delete',
              style: TextStyle(
                color: AppColors.danger,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: BreworaBackground(
        child: SafeArea(
          child: Column(
            children: [
              // Minimal Top Bar
              Padding(
                padding: const EdgeInsets.fromLTRB(8, 6, 12, 6),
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
                        _isEditing ? 'Edit Item' : 'New Menu Item',
                        style: AppTheme.headingStyle(fontSize: 18),
                      ),
                    ),
                    if (_isEditing && widget.onDelete != null)
                      IconButton(
                        onPressed: _confirmDelete,
                        splashRadius: 20,
                        icon: const BreworaIcon(
                          FontAwesomeIcons.trashCan,
                          color: AppColors.danger,
                          size: 16,
                        ),
                      ),
                  ],
                ),
              ),

              // Form Content
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Dish Image Preview & Picker
                      GestureDetector(
                        onTap: () => setState(
                          () => _showImagePicker = !_showImagePicker,
                        ),
                        child: Container(
                          height: 176,
                          width: double.infinity,
                          clipBehavior: Clip.antiAlias,
                          decoration: BoxDecoration(
                            color: AppColors.surface,
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(color: AppColors.border),
                          ),
                          child: Stack(
                            fit: StackFit.expand,
                            children: [
                              if (_imagePath != null)
                                Image.asset(
                                  _imagePath!,
                                  fit: BoxFit.cover,
                                  errorBuilder: (_, _, _) => const Center(
                                    child: BreworaIcon(
                                      FontAwesomeIcons.image,
                                      color: AppColors.textMuted,
                                      size: 32,
                                    ),
                                  ),
                                ),
                              DecoratedBox(
                                decoration: BoxDecoration(
                                  gradient: LinearGradient(
                                    begin: Alignment.topCenter,
                                    end: Alignment.bottomCenter,
                                    colors: [
                                      Colors.transparent,
                                      AppColors.backgroundDeep
                                          .withValues(alpha: 0.72),
                                    ],
                                  ),
                                ),
                              ),
                              Positioned(
                                right: 12,
                                bottom: 12,
                                child: Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 12,
                                    vertical: 7,
                                  ),
                                  decoration: BoxDecoration(
                                    color: AppColors.surface
                                        .withValues(alpha: 0.9),
                                    borderRadius: BorderRadius.circular(20),
                                    border:
                                        Border.all(color: AppColors.border),
                                  ),
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      const BreworaIcon(
                                        FontAwesomeIcons.camera,
                                        color: AppColors.accent,
                                        size: 12,
                                      ),
                                      const SizedBox(width: 7),
                                      Text(
                                        _showImagePicker
                                            ? 'Hide Photos'
                                            : 'Change Photo',
                                        style: AppTheme.headingStyle(
                                          color: AppColors.textPrimary,
                                          fontSize: 12,
                                          fontWeight: FontWeight.w700,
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

                      // Collapsible Photo Gallery Strip
                      AnimatedSize(
                        duration: const Duration(milliseconds: 220),
                        curve: Curves.easeOutCubic,
                        child: _showImagePicker
                            ? Padding(
                                padding: const EdgeInsets.only(top: 12),
                                child: SizedBox(
                                  height: 64,
                                  child: ListView.separated(
                                    scrollDirection: Axis.horizontal,
                                    itemCount:
                                        AdminMockData.sampleProductImages.length,
                                    separatorBuilder: (_, _) =>
                                        const SizedBox(width: 10),
                                    itemBuilder: (context, index) {
                                      final path = AdminMockData
                                          .sampleProductImages[index];
                                      final selected = _imagePath == path;
                                      return GestureDetector(
                                        onTap: () =>
                                            setState(() => _imagePath = path),
                                        child: AnimatedContainer(
                                          duration:
                                              const Duration(milliseconds: 150),
                                          width: 64,
                                          height: 64,
                                          clipBehavior: Clip.antiAlias,
                                          decoration: BoxDecoration(
                                            borderRadius:
                                                BorderRadius.circular(14),
                                            border: Border.all(
                                              color: selected
                                                  ? AppColors.accent
                                                  : AppColors.border,
                                              width: selected ? 2.2 : 1,
                                            ),
                                          ),
                                          child: Image.asset(
                                            path,
                                            fit: BoxFit.cover,
                                          ),
                                        ),
                                      );
                                    },
                                  ),
                                ),
                              )
                            : const SizedBox.shrink(),
                      ),
                      const SizedBox(height: 22),

                      // Item Name
                      const _FieldLabel('Item Name'),
                      const SizedBox(height: 8),
                      TextField(
                        controller: _nameController,
                        style: const TextStyle(
                          color: AppColors.textPrimary,
                          fontSize: 15,
                        ),
                        decoration: const InputDecoration(
                          hintText: 'e.g. Hazelnut Latte',
                        ),
                      ),
                      const SizedBox(height: 18),

                      // Price & Prep Time Row
                      Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const _FieldLabel('Price (NPR)'),
                                const SizedBox(height: 8),
                                TextField(
                                  controller: _priceController,
                                  keyboardType: TextInputType.number,
                                  style: const TextStyle(
                                    color: AppColors.textPrimary,
                                    fontSize: 15,
                                  ),
                                  decoration: const InputDecoration(
                                    hintText: '260',
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const _FieldLabel('Prep Time (min)'),
                                const SizedBox(height: 8),
                                TextField(
                                  controller: _prepTimeController,
                                  keyboardType: TextInputType.number,
                                  style: const TextStyle(
                                    color: AppColors.textPrimary,
                                    fontSize: 15,
                                  ),
                                  decoration: const InputDecoration(
                                    hintText: '10',
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 18),

                      // Category Selector
                      const _FieldLabel('Category'),
                      const SizedBox(height: 10),
                      Row(
                        children: [
                          MenuCategory.food,
                          MenuCategory.drinks,
                          MenuCategory.dessert,
                        ].map((cat) {
                          final selected = _category == cat;
                          return Expanded(
                            child: Padding(
                              padding: EdgeInsets.only(
                                right: cat == MenuCategory.dessert ? 0 : 8,
                              ),
                              child: GestureDetector(
                                onTap: () => setState(() => _category = cat),
                                child: AnimatedContainer(
                                  duration: const Duration(milliseconds: 160),
                                  height: 42,
                                  alignment: Alignment.center,
                                  decoration: BoxDecoration(
                                    color: selected
                                        ? AppColors.accent
                                        : AppColors.surface,
                                    borderRadius: BorderRadius.circular(12),
                                    border: Border.all(
                                      color: selected
                                          ? AppColors.accent
                                          : AppColors.border,
                                    ),
                                  ),
                                  child: Text(
                                    cat.label,
                                    style: AppTheme.headingStyle(
                                      color: selected
                                          ? AppColors.onAccent
                                          : AppColors.textSecondary,
                                      fontSize: 13.5,
                                      fontWeight: selected
                                          ? FontWeight.w700
                                          : FontWeight.w600,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          );
                        }).toList(),
                      ),
                      const SizedBox(height: 18),

                      // Description
                      const _FieldLabel('Description'),
                      const SizedBox(height: 8),
                      TextField(
                        controller: _descriptionController,
                        maxLines: 3,
                        style: const TextStyle(
                          color: AppColors.textPrimary,
                          fontSize: 14,
                          height: 1.45,
                        ),
                        decoration: const InputDecoration(
                          hintText: 'Short ingredients or tasting notes...',
                        ),
                      ),
                      const SizedBox(height: 20),

                      // Availability Row
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 14,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.surface,
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(color: AppColors.border),
                        ),
                        child: Row(
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'Available on Menu',
                                    style: AppTheme.headingStyle(
                                      fontSize: 14.5,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                  const SizedBox(height: 2),
                                  const Text(
                                    'Show this item to guests when ordering',
                                    style: TextStyle(
                                      color: AppColors.textSecondary,
                                      fontSize: 12,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            BreworaSwitch(
                              value: _isAvailable,
                              onChanged: (v) =>
                                  setState(() => _isAvailable = v),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              // Pinned Minimal Save CTA
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
                child: SizedBox(
                  width: double.infinity,
                  height: 52,
                  child: ElevatedButton(
                    onPressed: _handleSave,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.accent,
                      foregroundColor: AppColors.onAccent,
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                    child: Text(
                      _isEditing ? 'Save Changes' : 'Add to Menu',
                      style: const TextStyle(
                        fontSize: 15.5,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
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

class _FieldLabel extends StatelessWidget {
  const _FieldLabel(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: const TextStyle(
        color: AppColors.textSecondary,
        fontSize: 12.5,
        fontWeight: FontWeight.w500,
        letterSpacing: 0.2,
      ),
    );
  }
}

