import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import '../../../Core/theme/app_colors.dart';
import '../../../Core/theme/app_theme.dart';
import '../../../Core/widgets/animated_search_bar.dart';
import '../../../Core/widgets/brewora_background.dart';
import '../../../Core/widgets/status_badge.dart';
import '../models/admin_models.dart';
import 'staff_editor_screen.dart';

class StaffManagementScreen extends StatefulWidget {
  const StaffManagementScreen({
    super.key,
    this.initialStaff,
    this.onStaffChanged,
  });

  final List<StaffMemberModel>? initialStaff;
  final ValueChanged<List<StaffMemberModel>>? onStaffChanged;

  @override
  State<StaffManagementScreen> createState() => _StaffManagementScreenState();
}

class _StaffManagementScreenState extends State<StaffManagementScreen> {
  late List<StaffMemberModel> _staff;
  String _searchQuery = '';
  bool _isSearchOpen = false;
  final TextEditingController _searchController = TextEditingController();
  final FocusNode _searchFocusNode = FocusNode();

  @override
  void initState() {
    super.initState();
    _staff = List<StaffMemberModel>.from(
      widget.initialStaff ?? AdminMockData.initialStaff(),
    );
  }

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

  List<StaffMemberModel> get _filteredStaff {
    final q = _searchQuery.trim().toLowerCase();
    if (q.isEmpty) return _staff;
    return _staff
        .where(
          (m) =>
              m.role.toLowerCase().contains(q) ||
              m.name.toLowerCase().contains(q) ||
              m.email.toLowerCase().contains(q),
        )
        .toList();
  }

  void _openStaffEditor({StaffMemberModel? existing}) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => StaffEditorScreen(
          existing: existing,
          onSave: (member) {
            setState(() {
              if (existing != null) {
                _staff = _staff
                    .map((m) => m.id == member.id ? member : m)
                    .toList();
              } else {
                _staff = [..._staff, member];
              }
            });
            widget.onStaffChanged?.call(_staff);
          },
          onDelete: existing != null
              ? (id) {
                  setState(() {
                    _staff = _staff.where((m) => m.id != id).toList();
                  });
                  widget.onStaffChanged?.call(_staff);
                }
              : null,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final staffList = _filteredStaff;

    return Scaffold(
      body: BreworaBackground(
        child: SafeArea(
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(8, 8, 12, 4),
                child: Row(
                  children: [
                    IconButton(
                      key: const Key('staff_back_button'),
                      onPressed: () => Navigator.of(context).pop(),
                      icon: const BreworaIcon(
                        FontAwesomeIcons.arrowLeft,
                        color: AppColors.textPrimary,
                        size: 18,
                      ),
                    ),
                    Expanded(
                      child: Text(
                        'Staff Management',
                        style: AppTheme.headingStyle(fontSize: 18),
                      ),
                    ),
                    BreworaSearchToggleButton(
                      isOpen: _isSearchOpen,
                      onPressed: _toggleSearch,
                    ),
                    IconButton(
                      onPressed: () => _openStaffEditor(),
                      splashRadius: 20,
                      icon: const BreworaIcon(
                        FontAwesomeIcons.plus,
                        color: AppColors.accent,
                        size: 18,
                      ),
                    ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: BreworaAnimatedSearchBar(
                  isOpen: _isSearchOpen,
                  controller: _searchController,
                  focusNode: _searchFocusNode,
                  hintText: 'Search staff...',
                  query: _searchQuery,
                  onChanged: (val) => setState(() => _searchQuery = val),
                  onClear: () {
                    _searchController.clear();
                    setState(() => _searchQuery = '');
                  },
                ),
              ),
              const SizedBox(height: 10),
              Expanded(
                child: staffList.isEmpty
                    ? const Center(
                        child: Text(
                          'No staff members found',
                          style: TextStyle(color: AppColors.textMuted),
                        ),
                      )
                    : ListView.separated(
                        padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
                        itemCount: staffList.length,
                        separatorBuilder: (_, _) => const SizedBox(height: 12),
                        itemBuilder: (context, index) {
                          final member = staffList[index];
                          return InkWell(
                            onTap: () => _openStaffEditor(existing: member),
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
                                    size: 46,
                                  ),
                                  const SizedBox(width: 14),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          member.role,
                                          style: AppTheme.headingStyle(
                                            fontSize: 16,
                                            fontWeight: FontWeight.w700,
                                          ),
                                        ),
                                        const SizedBox(height: 3),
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
                                    label:
                                        member.isActive ? 'Active' : 'Offline',
                                    backgroundColor: member.isActive
                                        ? AppColors.successBadgeBg
                                        : AppColors.surfaceElevated,
                                    textColor: member.isActive
                                        ? Colors.white
                                        : AppColors.textMuted,
                                    compact: true,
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
