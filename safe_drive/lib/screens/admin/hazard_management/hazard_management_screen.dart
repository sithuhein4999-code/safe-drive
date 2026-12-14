import 'package:material_ui/material_ui.dart';
import 'package:safe_drive/core/constants/app_colors.dart';
import 'package:safe_drive/core/constants/app_constants.dart';
import 'package:safe_drive/core/constants/sample_data.dart';
import 'package:safe_drive/core/exceptions/app_exception.dart';
import 'package:safe_drive/core/localization/app_localizations.dart';
import 'package:safe_drive/core/utils/date_time_utils.dart';
import 'package:safe_drive/core/utils/model_style.dart';
import 'package:safe_drive/layouts/admin_layout.dart';
import 'package:safe_drive/models/road_hazard_model.dart';
import 'package:safe_drive/services/safe_drive_repository.dart';
import 'package:safe_drive/widgets/admin/admin_chart_placeholder.dart';
import 'package:safe_drive/widgets/admin/admin_data_table_card.dart';
import 'package:safe_drive/widgets/admin/admin_page_header.dart';
import 'package:safe_drive/widgets/admin/admin_responsive_card_grid.dart';
import 'package:safe_drive/widgets/admin/admin_stat_card.dart';
import 'package:safe_drive/widgets/common/app_card.dart';
import 'package:safe_drive/widgets/common/info_banner.dart';
import 'package:safe_drive/widgets/common/status_badge.dart';

/// Administrator hazard review queue with local sample filtering.
class HazardManagementScreen extends StatefulWidget {
  const HazardManagementScreen({super.key});

  @override
  State<HazardManagementScreen> createState() =>
      _HazardManagementScreenState();
}

class _HazardManagementScreenState extends State<HazardManagementScreen> {
  final _searchController = TextEditingController();
  String _statusFilter = 'all';
  String _typeFilter = 'all';
  List<RoadHazardModel> _hazards = SampleData.hazards;
  bool _isLive = false;

  @override
  void initState() {
    super.initState();
    _loadHazards();
  }

  Future<void> _loadHazards({bool notify = false}) async {
    try {
      final live = await SafeDriveRepository.instance.fetchHazards();
      if (!mounted) {
        return;
      }
      setState(() {
        _hazards = live;
        _isLive = true;
      });
      if (notify) {
        _showNote('Loaded ${live.length} road hazard(s) from database.');
      }
    } on AppException catch (error) {
      if (notify && mounted) {
        _showNote(error.message);
      }
    }
  }

  Future<void> _updateHazardStatus(
    RoadHazardModel hazard,
    HazardStatus nextStatus,
  ) async {
    try {
      final updated = await SafeDriveRepository.instance
          .updateHazardStatus(hazard.id, nextStatus);
      if (!mounted) {
        return;
      }
      setState(() {
        _hazards = _hazards
            .map((h) => h.id == updated.id ? updated : h)
            .toList(growable: false);
        _isLive = true;
      });
      _showNote('Hazard ${updated.id} marked ${updated.status.label}.');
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

  List<RoadHazardModel> get _filteredHazards {
    final query = _searchController.text.trim().toLowerCase();
    return _hazards.where((hazard) {
      final matchesStatus = _statusFilter == 'all' ||
          hazard.status.name == _statusFilter;
      final matchesType =
          _typeFilter == 'all' || hazard.type.name == _typeFilter;
      final matchesSearch = query.isEmpty ||
          hazard.id.toLowerCase().contains(query) ||
          hazard.location.toLowerCase().contains(query) ||
          hazard.reportedBy.toLowerCase().contains(query);
      return matchesStatus && matchesType && matchesSearch;
    }).toList(growable: false);
  }

  void _showNote(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  void _showHazardDetails(RoadHazardModel hazard) {
    final color = ModelStyle.hazardColor(hazard.type);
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
                  color: color.withValues(alpha: 0.11),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(
                  ModelStyle.hazardIcon(hazard.type),
                  color: color,
                  size: 19,
                ),
              ),
              const SizedBox(width: 11),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      hazard.type.label,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      hazard.id,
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
                        label: hazard.status.label,
                        tone: hazardStatusTone(hazard.status),
                      ),
                      StatusBadge(
                        label: '${hazard.severity.label} severity',
                        tone: hazardSeverityTone(hazard.severity),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  _HazardDetailLine(
                    label: 'Location',
                    value: hazard.location,
                  ),
                  _HazardDetailLine(
                    label: 'Reported',
                    value: DateTimeUtils.formatDateTime(hazard.reportedAt),
                  ),
                  _HazardDetailLine(
                    label: 'Reported by',
                    value: hazard.reportedBy.isEmpty
                        ? 'Not recorded'
                        : hazard.reportedBy,
                  ),
                  _HazardDetailLine(
                    label: 'Coordinates',
                    value: hazard.hasCoordinates
                        ? '${hazard.latitude}, ${hazard.longitude}'
                        : 'Not captured in preview',
                  ),
                  const SizedBox(height: 12),
                  Text(
                    hazard.description,
                    style: const TextStyle(
                      color: AppColors.textSecondary,
                      fontSize: 12,
                      height: 1.55,
                    ),
                  ),
                  const SizedBox(height: 14),
                  const InfoBanner(
                    message:
                        'Verification and resolution updates save directly to '
                        'the Safe Drive database.',
                    tone: BannerTone.neutral,
                    icon: Icons.engineering_outlined,
                  ),
                ],
              ),
            ),
          ),
          actions: [
            if (_isLive) ...[
              if (hazard.status == HazardStatus.pending)
                OutlinedButton(
                  onPressed: () {
                    Navigator.of(dialogContext).pop();
                    _updateHazardStatus(hazard, HazardStatus.verified);
                  },
                  child: const Text('Verify'),
                ),
              if (hazard.status != HazardStatus.resolved)
                FilledButton(
                  onPressed: () {
                    Navigator.of(dialogContext).pop();
                    _updateHazardStatus(hazard, HazardStatus.resolved);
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
    final filteredHazards = _filteredHazards;
    final pendingCount = _hazards
        .where((hazard) => hazard.status == HazardStatus.pending)
        .length;
    final highCount = _hazards
        .where((hazard) => hazard.severity == HazardSeverity.high)
        .length;
    final resolvedCount = _hazards
        .where((hazard) => hazard.status == HazardStatus.resolved)
        .length;

    final chartData = SampleData.hazardDistribution.entries
        .map(
          (entry) => AdminChartPoint(
            label: entry.key.label,
            value: entry.value,
            color: ModelStyle.hazardColor(entry.key),
          ),
        )
        .toList(growable: false);

    return AdminLayout(
      title: 'Road hazards',
      body: ListView(
        padding: const EdgeInsets.fromLTRB(24, 24, 24, 32),
        children: [
          AdminPageHeader(
            eyebrow: AppStrings.t('Operations', 'လုပ်ငန်းဆောင်ရွက်မှု'),
            title: AppStrings.t('Hazard management', 'လမ်းအန္တရာယ်များ စီမံခန့်ခွဲမှု'),
            subtitle: AppStrings.t(
              'Verify public reports, track roadworks and close resolved '
              'obstructions across the Taungoo road network.',
              'တင်ပြလာသော လမ်းအန္တရာယ်များကို အတည်ပြုခြင်းနှင့် ဖြေရှင်းခြင်း။',
            ),
            actions: [
              OutlinedButton.icon(
                onPressed: () => _loadHazards(notify: true),
                icon: const Icon(Icons.refresh_rounded, size: 17),
                label: Text(AppStrings.t('Refresh', 'ပြန်စစ်')),
              ),
              FilledButton.icon(
                onPressed: () => _showNote(
                  'Hazard export will be generated by the reporting API.',
                ),
                icon: const Icon(Icons.file_download_outlined, size: 17),
                label: Text(AppStrings.t('Export', 'ထုတ်ယူမည်')),
              ),
            ],
          ),
          const SizedBox(height: 18),
          InfoBanner(
            title: _isLive
                ? 'Connected to Safe Drive database'
                : 'Preview sample data',
            message: _isLive
                ? 'Showing live road hazards from SafeDrive.Api. Verifying and '
                    'resolving reports update the database immediately.'
                : 'Hazard positions, verification status and photographs below '
                    'are illustrative samples.',
            tone: _isLive ? BannerTone.success : BannerTone.warning,
            icon: _isLive
                ? Icons.cloud_done_outlined
                : Icons.science_outlined,
          ),
          const SizedBox(height: 18),
          AdminResponsiveCardGrid(
            childHeight: 154,
            children: [
              AdminStatCard(
                title: 'Awaiting verification',
                value: '$pendingCount',
                icon: Icons.hourglass_empty_rounded,
                accentColor: AppColors.warning,
                helper: 'sample reports',
              ),
              AdminStatCard(
                title: 'High severity',
                value: '$highCount',
                icon: Icons.warning_amber_rounded,
                accentColor: AppColors.danger,
                helper: 'needs priority review',
              ),
              AdminStatCard(
                title: 'Resolved',
                value: '$resolvedCount',
                icon: Icons.check_circle_outline_rounded,
                accentColor: AppColors.success,
                helper: 'sample closure',
              ),
            ],
          ),
          const SizedBox(height: 16),
          LayoutBuilder(
            builder: (context, constraints) {
              if (constraints.maxWidth < 900) {
                return Column(
                  children: [
                    AdminDonutChartCard(
                      title: 'Hazards by category',
                      subtitle: 'All time • sample data',
                      data: chartData,
                      centerLabel: 'Reports',
                    ),
                    const SizedBox(height: 16),
                    const _VerificationGuideCard(),
                  ],
                );
              }
              return Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    flex: 3,
                    child: AdminDonutChartCard(
                      title: 'Hazards by category',
                      subtitle: 'All time • sample data',
                      data: chartData,
                      centerLabel: 'Reports',
                    ),
                  ),
                  const SizedBox(width: 16),
                  const Expanded(flex: 2, child: _VerificationGuideCard()),
                ],
              );
            },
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

                final statusFilter = _HazardFilterDropdown(
                  icon: Icons.tune_rounded,
                  value: _statusFilter,
                  items: const {
                    'all': 'All statuses',
                    'pending': 'Pending',
                    'verified': 'Verified',
                    'inProgress': 'In progress',
                    'resolved': 'Resolved',
                  },
                  onChanged: (value) {
                    if (value != null) {
                      setState(() => _statusFilter = value);
                    }
                  },
                );

                final typeFilter = _HazardFilterDropdown(
                  icon: Icons.construction_outlined,
                  value: _typeFilter,
                  items: {
                    'all': 'All hazard types',
                    for (final type in HazardType.values)
                      type.name: type.label,
                  },
                  onChanged: (value) {
                    if (value != null) {
                      setState(() => _typeFilter = value);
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
                          Expanded(child: statusFilter),
                          const SizedBox(width: 10),
                          Expanded(child: typeFilter),
                        ],
                      ),
                    ],
                  );
                }

                return Row(
                  children: [
                    Expanded(flex: 2, child: search),
                    const SizedBox(width: 10),
                    Expanded(child: statusFilter),
                    const SizedBox(width: 10),
                    Expanded(child: typeFilter),
                  ],
                );
              },
            ),
          ),
          const SizedBox(height: 16),
          AdminDataTableCard(
            title: 'Hazard review queue',
            subtitle:
                '${filteredHazards.length} sample record'
                '${filteredHazards.length == 1 ? '' : 's'} shown',
            minWidth: 1040,
            emptyTitle: 'No matching hazards',
            emptyMessage: 'Try another status, hazard type or search term.',
            columns: const [
              DataColumn(label: Text('Hazard')),
              DataColumn(label: Text('Location')),
              DataColumn(label: Text('Severity')),
              DataColumn(label: Text('Status')),
              DataColumn(label: Text('Reported by')),
              DataColumn(label: Text('Reported')),
              DataColumn(label: Text('')),
            ],
            rows: [
              for (final hazard in filteredHazards)
                DataRow(
                  cells: [
                    DataCell(
                      SizedBox(
                        width: 150,
                        child: Row(
                          children: [
                            Container(
                              width: 30,
                              height: 30,
                              decoration: BoxDecoration(
                                color: ModelStyle.hazardColor(hazard.type)
                                    .withValues(alpha: 0.1),
                                borderRadius: BorderRadius.circular(9),
                              ),
                              child: Icon(
                                ModelStyle.hazardIcon(hazard.type),
                                size: 15,
                                color: ModelStyle.hazardColor(hazard.type),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    hazard.type.label,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(
                                      color: AppColors.textPrimary,
                                      fontSize: 11.5,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                  const SizedBox(height: 1),
                                  Text(
                                    hazard.id,
                                    style: const TextStyle(
                                      color: AppColors.textMuted,
                                      fontSize: 9.5,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    DataCell(
                      SizedBox(
                        width: 230,
                        child: Text(
                          hazard.location,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ),
                    DataCell(
                      StatusBadge(
                        label: hazard.severity.label,
                        tone: hazardSeverityTone(hazard.severity),
                        showDot: false,
                      ),
                    ),
                    DataCell(
                      StatusBadge(
                        label: hazard.status.label,
                        tone: hazardStatusTone(hazard.status),
                      ),
                    ),
                    DataCell(
                      SizedBox(
                        width: 120,
                        child: Text(
                          hazard.reportedBy,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ),
                    DataCell(
                      Text(DateTimeUtils.formatDateTime(hazard.reportedAt)),
                    ),
                    DataCell(
                      IconButton(
                        onPressed: () => _showHazardDetails(hazard),
                        tooltip: 'View hazard',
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
                    'Showing ${filteredHazards.length} of '
                    '${SampleData.hazards.length} sample hazards',
                    style: const TextStyle(
                      color: AppColors.textMuted,
                      fontSize: 10.5,
                    ),
                  ),
                ),
                TextButton(
                  onPressed: () => _showNote(
                    'Verification and work-order assignment will be handled by '
                    'the hazard API.',
                  ),
                  child: const Text('Review queue workflow'),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          const InfoBanner(
            message:
                '${AppConstants.backendNote} Public map publication requires '
                'administrator verification and is disabled in this preview.',
            tone: BannerTone.neutral,
            icon: Icons.storage_outlined,
          ),
        ],
      ),
    );
  }
}

class _VerificationGuideCard extends StatelessWidget {
  const _VerificationGuideCard();

  @override
  Widget build(BuildContext context) {
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Verification workflow',
            style: TextStyle(
              color: AppColors.textPrimary,
              fontSize: 15,
              fontWeight: FontWeight.w700,
              letterSpacing: -0.2,
            ),
          ),
          const SizedBox(height: 4),
          const Text(
            'Planned administrator steps',
            style: TextStyle(
              color: AppColors.textSecondary,
              fontSize: 11.5,
            ),
          ),
          const SizedBox(height: 16),
          const _WorkflowStep(
            number: '01',
            title: 'Check the report',
            description:
                'Compare location, description and any evidence supplied by '
                'the reporter.',
          ),
          const SizedBox(height: 14),
          const _WorkflowStep(
            number: '02',
            title: 'Verify on site',
            description:
                'A field officer confirms the hazard before it is shown to '
                'drivers.',
          ),
          const SizedBox(height: 14),
          const _WorkflowStep(
            number: '03',
            title: 'Coordinate repair',
            description:
                'Assign the responsible municipal or road authority team.',
          ),
          const SizedBox(height: 14),
          const _WorkflowStep(
            number: '04',
            title: 'Resolve and close',
            description:
                'Record the fix, publish an update and archive the report.',
          ),
          const SizedBox(height: 14),
          const InfoBanner(
            message: 'This workflow is a design preview only.',
            tone: BannerTone.neutral,
            icon: Icons.science_outlined,
          ),
        ],
      ),
    );
  }
}

class _WorkflowStep extends StatelessWidget {
  const _WorkflowStep({
    required this.number,
    required this.title,
    required this.description,
  });

  final String number;
  final String title;
  final String description;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 28,
          height: 28,
          decoration: const BoxDecoration(
            color: AppColors.secondarySoft,
            shape: BoxShape.circle,
          ),
          child: Center(
            child: Text(
              number,
              style: const TextStyle(
                color: AppColors.secondaryDark,
                fontSize: 9,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: const TextStyle(
                  color: AppColors.textPrimary,
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                description,
                style: const TextStyle(
                  color: AppColors.textSecondary,
                  fontSize: 11,
                  height: 1.45,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _HazardFilterDropdown extends StatelessWidget {
  const _HazardFilterDropdown({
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

class _HazardDetailLine extends StatelessWidget {
  const _HazardDetailLine({required this.label, required this.value});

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
