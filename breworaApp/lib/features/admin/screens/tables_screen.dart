import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import '../../../Core/widgets/status_badge.dart';
import '../../../Core/theme/app_colors.dart';
import '../../../Core/theme/app_theme.dart';
import '../models/admin_models.dart';

class TablesScreen extends StatelessWidget {
  const TablesScreen({
    super.key,
    required this.tables,
    required this.onUpdateTable,
    required this.onAddTable,
  });

  final List<TableModel> tables;
  final ValueChanged<TableModel> onUpdateTable;
  final VoidCallback onAddTable;

  void _showStatusSheet(BuildContext context, TableModel table) {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: AppColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(22)),
      ),
      builder: (ctx) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Table ${table.code} (${table.seats} seats)',
                  style: AppTheme.headingStyle(fontSize: 18),
                ),
                const SizedBox(height: 6),
                const Text(
                  'Update table availability status',
                  style: TextStyle(color: AppColors.textSecondary, fontSize: 13),
                ),
                const SizedBox(height: 16),
                ...TableStatus.values.map(
                  (status) => ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: BreworaIcon(
                      FontAwesomeIcons.solidCircle,
                      color: status.color,
                      size: 11,
                    ),
                    title: Text(
                      status.label,
                      style: const TextStyle(color: AppColors.textPrimary),
                    ),
                    trailing: table.status == status
                        ? const BreworaIcon(
                            FontAwesomeIcons.check,
                            color: AppColors.accent,
                            size: 16,
                          )
                        : null,
                    onTap: () {
                      onUpdateTable(table.copyWith(status: status));
                      Navigator.of(ctx).pop();
                    },
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final regularTables = tables.where((t) => !t.isWide).toList();
    final wideTables = tables.where((t) => t.isWide).toList();

    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 0),
      child: Column(
        children: [
          // Header
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Tables',
                style: AppTheme.headingStyle(fontSize: 18),
              ),
              IconButton(
                onPressed: onAddTable,
                splashRadius: 20,
                icon: const BreworaIcon(
                  FontAwesomeIcons.plus,
                  color: AppColors.accent,
                  size: 18,
                ),
              ),
            ],
          ),
          const SizedBox(height: 18),

          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.only(bottom: 24),
              child: Column(
                children: [
                  GridView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: regularTables.length,
                    gridDelegate:
                        const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 3,
                      mainAxisSpacing: 12,
                      crossAxisSpacing: 12,
                      childAspectRatio: 0.92,
                    ),
                    itemBuilder: (context, index) {
                      final table = regularTables[index];
                      return _TableCard(
                        table: table,
                        onTap: () => _showStatusSheet(context, table),
                      );
                    },
                  ),
                  if (wideTables.isNotEmpty) ...[
                    const SizedBox(height: 12),
                    Row(
                      children: List.generate(wideTables.length, (i) {
                        final table = wideTables[i];
                        return Expanded(
                          child: Padding(
                            padding: EdgeInsets.only(
                              left: i == 0 ? 0 : 6,
                              right: i == wideTables.length - 1 ? 0 : 6,
                            ),
                            child: _WideTableCard(
                              table: table,
                              onTap: () => _showStatusSheet(context, table),
                            ),
                          ),
                        );
                      }),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _TableCard extends StatelessWidget {
  const _TableCard({
    required this.table,
    required this.onTap,
  });

  final TableModel table;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 14),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: table.status == TableStatus.occupied
                ? AppColors.danger.withValues(alpha: 0.4)
                : table.status == TableStatus.pending
                    ? AppColors.warning.withValues(alpha: 0.4)
                    : AppColors.border,
          ),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            BreworaIcon(
              FontAwesomeIcons.chair,
              color: AppColors.accent.withValues(alpha: 0.9),
              size: 21,
            ),
            const SizedBox(height: 10),
            Text(
              table.code,
              style: AppTheme.headingStyle(
                fontSize: 15.5,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              table.status.label,
              style: TextStyle(
                color: table.status.color,
                fontSize: 12,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _WideTableCard extends StatelessWidget {
  const _WideTableCard({
    required this.table,
    required this.onTap,
  });

  final TableModel table;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 16),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppColors.border),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const BreworaIcon(
              FontAwesomeIcons.couch,
              color: AppColors.accent,
              size: 20,
            ),
            const SizedBox(height: 10),
            Text(
              table.status.label,
              style: TextStyle(
                color: table.status.color,
                fontSize: 13,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
