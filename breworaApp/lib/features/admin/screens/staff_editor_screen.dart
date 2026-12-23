import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import '../../../Core/theme/app_colors.dart';
import '../../../Core/theme/app_theme.dart';
import '../../../Core/widgets/brewora_background.dart';
import '../../../Core/widgets/status_badge.dart';
import '../models/admin_models.dart';

class StaffEditorScreen extends StatefulWidget {
  const StaffEditorScreen({
    super.key,
    this.existing,
    required this.onSave,
    this.onDelete,
  });

  final StaffMemberModel? existing;
  final ValueChanged<StaffMemberModel> onSave;
  final ValueChanged<String>? onDelete;

  @override
  State<StaffEditorScreen> createState() => _StaffEditorScreenState();
}

class _StaffEditorScreenState extends State<StaffEditorScreen> {
  late final TextEditingController _nameController;
  late final TextEditingController _roleController;
  late final TextEditingController _emailController;
  late final TextEditingController _phoneController;

  late String _shift;
  late bool _isActive;
  String? _imagePath;
  bool _showPhotoPicker = false;

  static const List<String> _quickRoles = [
    'Chef',
    'Waiter',
    'Reception',
    'Kitchen Staff',
    'Barista',
  ];

  static const List<String> _shifts = ['Morning', 'Evening', 'Full Day'];

  bool get _isEditing => widget.existing != null;

  @override
  void initState() {
    super.initState();
    final m = widget.existing;
    _nameController = TextEditingController(text: m?.name ?? '');
    _roleController = TextEditingController(text: m?.role ?? 'Waiter');
    _emailController = TextEditingController(text: m?.email ?? '');
    _phoneController = TextEditingController(text: m?.phone ?? '');
    _shift = m?.shift ?? 'Morning';
    _isActive = m?.isActive ?? true;
    _imagePath = m?.imagePath ?? AdminMockData.sampleStaffImages.first;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _roleController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    super.dispose();
  }

  FaIconData _iconForRole(String role) {
    final lower = role.toLowerCase();
    if (lower.contains('chef')) return FontAwesomeIcons.utensils;
    if (lower.contains('waiter')) return FontAwesomeIcons.bellConcierge;
    if (lower.contains('reception')) return FontAwesomeIcons.headset;
    if (lower.contains('kitchen')) return FontAwesomeIcons.fireBurner;
    if (lower.contains('barista')) return FontAwesomeIcons.mugHot;
    return FontAwesomeIcons.user;
  }

  void _handleSave() {
    final role = _roleController.text.trim();
    final email = _emailController.text.trim();
    final name = _nameController.text.trim();
    final phone = _phoneController.text.trim();

    if (role.isEmpty || email.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please enter a valid role and email'),
          backgroundColor: AppColors.logoutBg,
        ),
      );
      return;
    }

    final icon = _iconForRole(role);
    final result = _isEditing
        ? widget.existing!.copyWith(
            name: name,
            role: role,
            email: email,
            phone: phone,
            shift: _shift,
            isActive: _isActive,
            icon: icon,
            imagePath: _imagePath,
          )
        : StaffMemberModel(
            id: 'S${DateTime.now().millisecondsSinceEpoch}',
            name: name,
            role: role,
            email: email,
            phone: phone,
            shift: _shift,
            isActive: _isActive,
            icon: icon,
            avatarColor: AppColors.accent,
            imagePath: _imagePath,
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
          'Remove Staff',
          style: AppTheme.headingStyle(fontSize: 18),
        ),
        content: Text(
          'Remove "${widget.existing!.role}" from staff management?',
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
              'Remove',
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
                        _isEditing ? 'Edit Staff' : 'New Staff Member',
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

              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Centered Avatar + Photo Picker Toggle
                      Center(
                        child: Column(
                          children: [
                            GestureDetector(
                              onTap: () => setState(
                                () => _showPhotoPicker = !_showPhotoPicker,
                              ),
                              child: Stack(
                                clipBehavior: Clip.none,
                                children: [
                                  StaffAvatar(
                                    icon: _iconForRole(_roleController.text),
                                    avatarColor: AppColors.accent,
                                    imagePath: _imagePath,
                                    size: 86,
                                  ),
                                  Positioned(
                                    right: -2,
                                    bottom: -2,
                                    child: Container(
                                      width: 28,
                                      height: 28,
                                      alignment: Alignment.center,
                                      decoration: BoxDecoration(
                                        shape: BoxShape.circle,
                                        color: AppColors.accent,
                                        border: Border.all(
                                          color: AppColors.background,
                                          width: 2,
                                        ),
                                      ),
                                      child: const BreworaIcon(
                                        FontAwesomeIcons.camera,
                                        color: AppColors.onAccent,
                                        size: 11,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(height: 8),
                            GestureDetector(
                              onTap: () => setState(
                                () => _showPhotoPicker = !_showPhotoPicker,
                              ),
                              child: Text(
                                _showPhotoPicker
                                    ? 'Hide Photos'
                                    : 'Change Photo',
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

                      // Collapsible Avatar Gallery
                      AnimatedSize(
                        duration: const Duration(milliseconds: 220),
                        curve: Curves.easeOutCubic,
                        child: _showPhotoPicker
                            ? Padding(
                                padding: const EdgeInsets.only(top: 14),
                                child: Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: AdminMockData.sampleStaffImages
                                      .map((path) {
                                    final selected = _imagePath == path;
                                    return Padding(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 6,
                                      ),
                                      child: GestureDetector(
                                        onTap: () =>
                                            setState(() => _imagePath = path),
                                        child: AnimatedContainer(
                                          duration: const Duration(
                                            milliseconds: 150,
                                          ),
                                          width: 54,
                                          height: 54,
                                          clipBehavior: Clip.antiAlias,
                                          decoration: BoxDecoration(
                                            shape: BoxShape.circle,
                                            border: Border.all(
                                              color: selected
                                                  ? AppColors.accent
                                                  : AppColors.border,
                                              width: selected ? 2.4 : 1,
                                            ),
                                          ),
                                          child: Image.asset(
                                            path,
                                            fit: BoxFit.cover,
                                          ),
                                        ),
                                      ),
                                    );
                                  }).toList(),
                                ),
                              )
                            : const SizedBox.shrink(),
                      ),
                      const SizedBox(height: 22),

                      // Full Name
                      const _FieldLabel('Full Name'),
                      const SizedBox(height: 8),
                      TextField(
                        controller: _nameController,
                        style: const TextStyle(
                          color: AppColors.textPrimary,
                          fontSize: 15,
                        ),
                        decoration: const InputDecoration(
                          hintText: 'e.g. Aarav Shrestha',
                        ),
                      ),
                      const SizedBox(height: 18),

                      // Role
                      const _FieldLabel('Role'),
                      const SizedBox(height: 8),
                      TextField(
                        controller: _roleController,
                        onChanged: (_) => setState(() {}),
                        style: const TextStyle(
                          color: AppColors.textPrimary,
                          fontSize: 15,
                        ),
                        decoration: const InputDecoration(
                          hintText: 'e.g. Chef, Waiter, Barista',
                        ),
                      ),
                      const SizedBox(height: 10),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: _quickRoles.map((r) {
                          final selected = _roleController.text.trim() == r;
                          return GestureDetector(
                            onTap: () => setState(() => _roleController.text = r),
                            child: AnimatedContainer(
                              duration: const Duration(milliseconds: 150),
                              padding: const EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 6,
                              ),
                              decoration: BoxDecoration(
                                color: selected
                                    ? AppColors.accent
                                    : AppColors.surface,
                                borderRadius: BorderRadius.circular(18),
                                border: Border.all(
                                  color: selected
                                      ? AppColors.accent
                                      : AppColors.border,
                                ),
                              ),
                              child: Text(
                                r,
                                style: TextStyle(
                                  color: selected
                                      ? AppColors.onAccent
                                      : AppColors.textSecondary,
                                  fontSize: 12,
                                  fontWeight: selected
                                      ? FontWeight.w600
                                      : FontWeight.w400,
                                ),
                              ),
                            ),
                          );
                        }).toList(),
                      ),
                      const SizedBox(height: 18),

                      // Email
                      const _FieldLabel('Email'),
                      const SizedBox(height: 8),
                      TextField(
                        controller: _emailController,
                        keyboardType: TextInputType.emailAddress,
                        style: const TextStyle(
                          color: AppColors.textPrimary,
                          fontSize: 15,
                        ),
                        decoration: const InputDecoration(
                          hintText: 'staff@brewora.com',
                        ),
                      ),
                      const SizedBox(height: 18),

                      // Phone
                      const _FieldLabel('Phone'),
                      const SizedBox(height: 8),
                      TextField(
                        controller: _phoneController,
                        keyboardType: TextInputType.phone,
                        style: const TextStyle(
                          color: AppColors.textPrimary,
                          fontSize: 15,
                        ),
                        decoration: const InputDecoration(
                          hintText: '+977 98XXXXXXXX',
                        ),
                      ),
                      const SizedBox(height: 18),

                      // Shift Selector
                      const _FieldLabel('Shift'),
                      const SizedBox(height: 10),
                      Row(
                        children: _shifts.map((s) {
                          final selected = _shift == s;
                          return Expanded(
                            child: Padding(
                              padding: EdgeInsets.only(
                                right: s == _shifts.last ? 0 : 8,
                              ),
                              child: GestureDetector(
                                onTap: () => setState(() => _shift = s),
                                child: AnimatedContainer(
                                  duration: const Duration(milliseconds: 160),
                                  height: 40,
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
                                    s,
                                    style: AppTheme.headingStyle(
                                      color: selected
                                          ? AppColors.onAccent
                                          : AppColors.textSecondary,
                                      fontSize: 13,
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
                      const SizedBox(height: 20),

                      // Active Status Row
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
                                    'Active Staff',
                                    style: AppTheme.headingStyle(
                                      fontSize: 14.5,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                  const SizedBox(height: 2),
                                  const Text(
                                    'Allow access and shift assignments',
                                    style: TextStyle(
                                      color: AppColors.textSecondary,
                                      fontSize: 12,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            BreworaSwitch(
                              value: _isActive,
                              onChanged: (v) => setState(() => _isActive = v),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              // Pinned Save CTA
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
                      _isEditing ? 'Save Changes' : 'Add Staff Member',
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

