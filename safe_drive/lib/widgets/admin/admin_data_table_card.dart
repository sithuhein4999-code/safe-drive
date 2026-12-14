import 'package:material_ui/material_ui.dart';
import 'package:safe_drive/core/constants/app_colors.dart';
import 'package:safe_drive/core/constants/app_constants.dart';
import 'package:safe_drive/widgets/common/app_card.dart';
import 'package:safe_drive/widgets/common/empty_state.dart';

/// Reusable responsive card for administrator data tables.
class AdminDataTableCard extends StatelessWidget {
  const AdminDataTableCard({
    super.key,
    required this.title,
    required this.columns,
    required this.rows,
    this.subtitle,
    this.actions = const [],
    this.minWidth = 780,
    this.footer,
    this.emptyIcon = Icons.table_rows_outlined,
    this.emptyTitle = 'No records yet',
    this.emptyMessage = 'Records will appear here once data is available.',
  });

  final String title;
  final String? subtitle;
  final List<Widget> actions;
  final List<DataColumn> columns;
  final List<DataRow> rows;
  final double minWidth;
  final Widget? footer;
  final IconData emptyIcon;
  final String emptyTitle;
  final String emptyMessage;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      padding: EdgeInsets.zero,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.lg,
              AppSpacing.lg,
              AppSpacing.lg,
              AppSpacing.md,
            ),
            child: LayoutBuilder(
              builder: (context, constraints) {
                final heading = Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: const TextStyle(
                        color: AppColors.textPrimary,
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                        letterSpacing: -0.2,
                      ),
                    ),
                    if (subtitle != null) ...[
                      const SizedBox(height: 4),
                      Text(
                        subtitle!,
                        style: const TextStyle(
                          color: AppColors.textSecondary,
                          fontSize: 11.5,
                          height: 1.4,
                        ),
                      ),
                    ],
                  ],
                );

                final actionWrap = Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  alignment: WrapAlignment.end,
                  children: actions,
                );

                if (constraints.maxWidth < 560 && actions.isNotEmpty) {
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      heading,
                      const SizedBox(height: 12),
                      actionWrap,
                    ],
                  );
                }

                return Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Expanded(child: heading),
                    if (actions.isNotEmpty) ...[
                      const SizedBox(width: 12),
                      actionWrap,
                    ],
                  ],
                );
              },
            ),
          ),
          const Divider(height: 1),
          if (rows.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 10),
              child: EmptyState(
                icon: emptyIcon,
                title: emptyTitle,
                message: emptyMessage,
              ),
            )
          else
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: ConstrainedBox(
                constraints: BoxConstraints(minWidth: minWidth),
                child: DataTable(
                  columns: columns,
                  rows: rows,
                  showCheckboxColumn: false,
                  horizontalMargin: 20,
                  columnSpacing: 24,
                  headingRowHeight: 46,
                  dataRowMinHeight: 56,
                  dataRowMaxHeight: 64,
                  headingRowColor: const WidgetStatePropertyAll<Color?>(
                    AppColors.surfaceMuted,
                  ),
                  dividerThickness: 0,
                ),
              ),
            ),
          if (footer != null) ...[
            const Divider(height: 1),
            Padding(
              padding: const EdgeInsets.all(AppSpacing.md),
              child: footer!,
            ),
          ],
        ],
      ),
    );
  }
}
