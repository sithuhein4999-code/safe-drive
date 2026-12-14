import 'package:material_ui/material_ui.dart';
import 'package:safe_drive/core/constants/app_colors.dart';
import 'package:safe_drive/core/constants/app_constants.dart';
import 'package:safe_drive/core/constants/sample_data.dart';
import 'package:safe_drive/core/exceptions/app_exception.dart';
import 'package:safe_drive/core/localization/app_localizations.dart';
import 'package:safe_drive/core/utils/date_time_utils.dart';
import 'package:safe_drive/core/utils/model_style.dart';
import 'package:safe_drive/layouts/admin_layout.dart';
import 'package:safe_drive/models/accident_model.dart';
import 'package:safe_drive/services/safe_drive_repository.dart';
import 'package:safe_drive/widgets/admin/admin_chart_placeholder.dart';
import 'package:safe_drive/widgets/admin/admin_data_table_card.dart';
import 'package:safe_drive/widgets/admin/admin_page_header.dart';
import 'package:safe_drive/widgets/admin/admin_responsive_card_grid.dart';
import 'package:safe_drive/widgets/admin/admin_stat_card.dart';
import 'package:safe_drive/widgets/common/app_card.dart';
import 'package:safe_drive/widgets/common/info_banner.dart';
import 'package:safe_drive/widgets/common/status_badge.dart';

/// Administrator accident register with local sample filtering.
class AccidentManagementScreen extends StatefulWidget {
  const AccidentManagementScreen({super.key});

  @override
  State<AccidentManagementScreen> createState() =>
      _AccidentManagementScreenState();
}

class _AccidentManagementScreenState extends State<AccidentManagementScreen> {
  final _searchController = TextEditingController();
  String _severityFilter = 'all';
  String _statusFilter = 'all';
  List<AccidentModel> _accidents = SampleData.accidents;
  bool _isLive = false;

  @override
  void initState() {
    super.initState();
    _loadAccidents();
  }

  Future<void> _loadAccidents({bool notify = false}) async {
    try {
      final live = await SafeDriveRepository.instance.fetchAccidents();
      if (!mounted) {
        return;
      }
      setState(() {
        _accidents = live;
        _isLive = true;
      });
      if (notify) {
        _showNote('Loaded ${live.length} accident report(s) from database.');
      }
    } on AppException catch (error) {
      if (notify && mounted) {
        _showNote(error.message);
      }
    }
  }

  Future<void> _updateStatus(
    AccidentModel accident,
    AccidentStatus nextStatus,
  ) async {
    try {
      final updated = await SafeDriveRepository.instance
          .updateAccidentStatus(accident.id, nextStatus);
      if (!mounted) {
        return;
      }
      setState(() {
        _accidents = _accidents
            .map((a) => a.id == updated.id ? updated : a)
            .toList(growable: false);
        _isLive = true;
      });
      _showNote('Accident ${updated.id} marked ${updated.status.label}.');
    } on AppException catch (error) {
      if (mounted) {
        _showNote(error.message);
      }
    }
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  List<AccidentModel> get _filteredAccidents {
    final query = _searchController.text.trim().toLowerCase();
    return _accidents.where((accident) {
      final matchesSeverity = _severityFilter == 'all' ||
          accident.severity.name == _severityFilter;
      final matchesStatus = _statusFilter == 'all' ||
          accident.status.name == _statusFilter;
      final matchesSearch = query.isEmpty ||
          accident.id.toLowerCase().contains(query) ||
          accident.location.toLowerCase().contains(query) ||
          accident.reporterName.toLowerCase().contains(query);
      return matchesSeverity && matchesStatus && matchesSearch;
    }).toList(growable: false);
  }

  void _showNote(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  void _showAccidentDetails(AccidentModel accident) {
    showDialog<void>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: Row(
            children: [
              Container(
                width: 38,
                height: 38,
                decoration: BoxDecoration(
                  color: ModelStyle.accidentSeverityColor(accident.severity)
                      .withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(
                  Icons.car_crash_outlined,
                  size: 19,
                  color: ModelStyle.accidentSeverityColor(accident.severity),
                ),
              ),
              const SizedBox(width: 11),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      accident.id,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      accident.location,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: AppColors.textMuted,
                        fontSize: 10.5,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          content: SizedBox(
            width: 460,
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      StatusBadge(
                        label: accident.severity.label,
                        tone: accidentSeverityTone(accident.severity),
                      ),
                      StatusBadge(
                        label: accident.status.label,
                        tone: accidentStatusTone(accident.status),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  _DetailLine(
                    label: 'Occurred',
                    value: DateTimeUtils.formatDateTime(accident.occurredAt),
                  ),
                  _DetailLine(
                    label: 'Reported',
                    value: DateTimeUtils.formatDateTime(accident.createdAt),
                  ),
                  _DetailLine(
                    label: 'Reporter',
                    value: accident.reporterName.isEmpty
                        ? 'Not recorded'
                        : accident.reporterName,
                  ),
                  _DetailLine(
                    label: 'Injuries',
                    value: '${accident.injuries}',
                  ),
                  _DetailLine(
                    label: 'Vehicles',
                    value: '${accident.vehiclesInvolved}',
                  ),
                  _DetailLine(
                    label: 'Coordinates',
                    value: accident.hasCoordinates
                        ? '${accident.latitude}, ${accident.longitude}'
                        : 'Not captured in preview',
                  ),
                  const SizedBox(height: 12),
                  Text(
                    accident.description,
                    style: const TextStyle(
                      color: AppColors.textSecondary,
                      fontSize: 12,
                      height: 1.55,
                    ),
                  ),
                  const SizedBox(height: 14),
                  const InfoBanner(
                    message:
                        'Status changes save directly to the Safe Drive '
                        'database.',
                    tone: BannerTone.neutral,
                    icon: Icons.admin_panel_settings_outlined,
                  ),
                ],
              ),
            ),
          ),
          actions: [
            if (_isLive) ...[
              if (accident.status != AccidentStatus.underReview)
                OutlinedButton(
                  onPressed: () {
                    Navigator.of(dialogContext).pop();
                    _updateStatus(accident, AccidentStatus.underReview);
                  },
                  child: const Text('Under review'),
                ),
              if (accident.status != AccidentStatus.resolved)
                FilledButton(
                  onPressed: () {
                    Navigator.of(dialogContext).pop();
                    _updateStatus(accident, AccidentStatus.resolved);
                  },
                  child: const Text('Resolve'),
                ),
            ],
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(),
              child: const Text('Close'),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final filteredAccidents = _filteredAccidents;
    final underReviewCount = _accidents
        .where((accident) => accident.status == AccidentStatus.underReview)
        .length;
    final injuries = _accidents.fold<int>(
      0,
      (total, accident) => total + accident.injuries,
    );

    final chartData = <AdminChartPoint>[
      for (var index = 0; index < SampleData.monthLabels.length; index++)
        AdminChartPoint(
          label: SampleData.monthLabels[index],
          value: SampleData.monthlyAccidents[index],
        ),
    ];

    return AdminLayout(
      title: 'Accidents',
      body: ListView(
        padding: const EdgeInsets.fromLTRB(24, 24, 24, 32),
        children: [
          AdminPageHeader(
            eyebrow: AppStrings.t('Operations', 'လုပ်ငန်းဆောင်ရွက်မှု'),
            title: AppStrings.t('Accident management', 'မတော်တဆမှုများ စီမံခန့်ခွဲမှု'),
            subtitle: AppStrings.t(
              'Review reported collisions, follow up on investigations and '
              'keep Taungoo road-safety records accountable.',
              'တင်ပြလာသော ယာဉ်မတော်တဆမှုများကို စစ်ဆေးဖြေရှင်းရန်။',
            ),
            actions: [
              OutlinedButton.icon(
                onPressed: () => _loadAccidents(notify: true),
                icon: const Icon(Icons.refresh_rounded, size: 17),
                label: Text(AppStrings.t('Refresh', 'ပြန်စစ်')),
              ),
              FilledButton.icon(
                onPressed: () => _showNote(
                  'Accident export will be generated by the reporting API.',
                ),
                icon: const Icon(Icons.file_download_outlined, size: 17),
                label: Text(AppStrings.t('Export', 'ထုတ်ယူမည်')),
              ),
            ],
          ),
          const SizedBox(height: 18),
          const InfoBanner(
            message:
                'All accident records below are illustrative samples. No '
                'incident was reported through this build and no emergency '
                'dispatch was triggered.',
            tone: BannerTone.warning,
            icon: Icons.science_outlined,
          ),
          const SizedBox(height: 18),
          AdminResponsiveCardGrid(
            childHeight: 154,
            children: [
              AdminStatCard(
                title: 'Accidents this month',
                value: '${SampleData.accidentsThisMonth}',
                icon: Icons.car_crash_outlined,
                accentColor: AppColors.danger,
                trendLabel: '-14.3%',
                trendUp: false,
                helper: 'vs last month',
              ),
              AdminStatCard(
                title: 'Under review',
                value: '$underReviewCount',
                icon: Icons.fact_check_outlined,
                accentColor: AppColors.warning,
                helper: 'sample open cases',
              ),
              AdminStatCard(
                title: 'Recorded injuries',
                value: '$injuries',
                icon: Icons.medical_services_outlined,
                accentColor: AppColors.info,
                helper: 'across sample records',
              ),
            ],
          ),
          const SizedBox(height: 16),
          AdminBarChartCard(
            title: 'Accident reports',
            subtitle: 'Last six months • sample data',
            data: chartData,
          ),
          const SizedBox(height: 16),
          AppCard(
            padding: const EdgeInsets.all(12),
            child: LayoutBuilder(
              builder: (context, constraints) {
                final search = TextField(
                  controller: _searchController,
                  onChanged: (_) => setState(() {}),
                  style: const TextStyle(fontSize: 13),
                  decoration: InputDecoration(
                    hintText: 'Search reference, location or reporter',
                    prefixIcon: const Icon(Icons.search_rounded, size: 19),
                    suffixIcon: _searchController.text.isEmpty
                        ? null
                        : IconButton(
                            tooltip: 'Clear search',
                            onPressed: () {
                              _searchController.clear();
                              setState(() {});
                            },
                            icon: const Icon(Icons.close_rounded, size: 17),
                          ),
                  ),
                );

                final severityFilter = _AccidentFilterDropdown(
                  icon: Icons.warning_amber_rounded,
                  value: _severityFilter,
                  items: const {
                    'all': 'All severities',
                    'minor': 'Minor',
                    'moderate': 'Moderate',
                    'major': 'Major',
                    'fatal': 'Fatal',
                  },
                  onChanged: (value) {
                    if (value != null) {
                      setState(() => _severityFilter = value);
                    }
                  },
                );

                final statusFilter = _AccidentFilterDropdown(
                  icon: Icons.tune_rounded,
                  value: _statusFilter,
                  items: const {
                    'all': 'All statuses',
                    'reported': 'Reported',
                    'underReview': 'Under review',
                    'resolved': 'Resolved',
                    'closed': 'Closed',
                  },
                  onChanged: (value) {
                    if (value != null) {
                      setState(() => _statusFilter = value);
                    }
                  },
                );

                if (constraints.maxWidth < 860) {
                  return Column(
                    children: [
                      search,
                      const SizedBox(height: 10),
                      Row(
                        children: [
                          Expanded(child: severityFilter),
                          const SizedBox(width: 10),
                          Expanded(child: statusFilter),
                        ],
                      ),
                    ],
                  );
                }

                return Row(
                  children: [
                    Expanded(flex: 2, child: search),
                    const SizedBox(width: 10),
                    Expanded(child: severityFilter),
                    const SizedBox(width: 10),
                    Expanded(child: statusFilter),
                  ],
                );
              },
            ),
          ),
          const SizedBox(height: 16),
          AdminDataTableCard(
            title: 'Accident register',
            subtitle:
                '${filteredAccidents.length} sample record'
                '${filteredAccidents.length == 1 ? '' : 's'} shown',
            minWidth: 1020,
            emptyTitle: 'No matching accidents',
            emptyMessage: 'Try another reference, severity or status filter.',
            columns: const [
              DataColumn(label: Text('Reference')),
              DataColumn(label: Text('Location')),
              DataColumn(label: Text('Severity')),
              DataColumn(label: Text('Status')),
              DataColumn(label: Text('Injuries')),
              DataColumn(label: Text('Occurred')),
              DataColumn(label: Text('')),
            ],
            rows: [
              for (final accident in filteredAccidents)
                DataRow(
                  cells: [
                    DataCell(
                      Text(
                        accident.id,
                        style: const TextStyle(
                          color: AppColors.primary,
                          fontSize: 11.5,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    DataCell(
                      SizedBox(
                        width: 230,
                        child: Text(
                          accident.location,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ),
                    DataCell(
                      StatusBadge(
                        label: accident.severity.label,
                        tone: accidentSeverityTone(accident.severity),
                        showDot: false,
                      ),
                    ),
                    DataCell(
                      StatusBadge(
                        label: accident.status.label,
                        tone: accidentStatusTone(accident.status),
                      ),
                    ),
                    DataCell(Text('${accident.injuries}')),
                    DataCell(
                      Text(DateTimeUtils.formatDateTime(accident.occurredAt)),
                    ),
                    DataCell(
                      IconButton(
                        onPressed: () => _showAccidentDetails(accident),
                        tooltip: 'View accident',
                        icon: const Icon(
                          Icons.visibility_outlined,
                          size: 18,
                        ),
                      ),
                    ),
                  ],
                ),
            ],
            footer: Row(
              children: [
                Expanded(
                  child: Text(
                    'Showing ${filteredAccidents.length} of '
                    '${SampleData.accidents.length} sample accidents',
                    style: const TextStyle(
                      color: AppColors.textMuted,
                      fontSize: 10.5,
                    ),
                  ),
                ),
                TextButton(
                  onPressed: () => _showNote(
                    'Case assignment and audit history will be added with the '
                    'accident API.',
                  ),
                  child: const Text('Review workflow'),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          const InfoBanner(
            message:
                '${AppConstants.backendNote} Accident severity is never '
                'assigned automatically in this preview.',
            tone: BannerTone.neutral,
            icon: Icons.storage_outlined,
          ),
        ],
      ),
    );
  }
}

class _AccidentFilterDropdown extends StatelessWidget {
  const _AccidentFilterDropdown({
    required this.icon,
    required this.value,
    required this.items,
    required this.onChanged,
  });

  final IconData icon;
  final String value;
  final Map<String, String> items;
  final ValueChanged<String?> onChanged;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 49,
      padding: const EdgeInsets.symmetric(horizontal: 12),
      decoration: BoxDecoration(
        color: AppColors.surfaceMuted,
        borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        children: [
          Icon(icon, size: 18, color: AppColors.textSecondary),
          const SizedBox(width: 8),
          Expanded(
            child: DropdownButtonHideUnderline(
              child: DropdownButton<String>(
                value: value,
                isExpanded: true,
                isDense: true,
                borderRadius: BorderRadius.circular(12),
                icon: const Icon(Icons.expand_more_rounded, size: 18),
                style: const TextStyle(
                  color: AppColors.textPrimary,
                  fontSize: 12.5,
                  fontWeight: FontWeight.w500,
                ),
                items: [
                  for (final entry in items.entries)
                    DropdownMenuItem(
                      value: entry.key,
                      child: Text(entry.value),
                    ),
                ],
                onChanged: onChanged,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _DetailLine extends StatelessWidget {
  const _DetailLine({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 88,
            child: Text(
              label,
              style: const TextStyle(
                color: AppColors.textMuted,
                fontSize: 11.5,
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(
                color: AppColors.textPrimary,
                fontSize: 12,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
