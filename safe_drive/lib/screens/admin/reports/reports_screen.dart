import 'package:material_ui/material_ui.dart';
import 'package:safe_drive/core/constants/app_colors.dart';
import 'package:safe_drive/core/constants/app_constants.dart';
import 'package:safe_drive/core/constants/sample_data.dart';
import 'package:safe_drive/core/exceptions/app_exception.dart';
import 'package:safe_drive/core/utils/model_style.dart';
import 'package:safe_drive/layouts/admin_layout.dart';
import 'package:safe_drive/models/road_hazard_model.dart';
import 'package:safe_drive/services/safe_drive_repository.dart';
import 'package:safe_drive/widgets/admin/admin_chart_placeholder.dart';
import 'package:safe_drive/widgets/admin/admin_data_table_card.dart';
import 'package:safe_drive/widgets/admin/admin_page_header.dart';
import 'package:safe_drive/widgets/admin/admin_responsive_card_grid.dart';
import 'package:safe_drive/widgets/common/app_card.dart';
import 'package:safe_drive/widgets/common/info_banner.dart';
import 'package:safe_drive/widgets/common/status_badge.dart';

/// Reporting workspace connected to `/api/reports/dashboard` and `/api/road-hazards`.
class ReportsScreen extends StatefulWidget {
  const ReportsScreen({super.key});

  @override
  State<ReportsScreen> createState() => _ReportsScreenState();
}

class _ReportsScreenState extends State<ReportsScreen> {
  List<RoadHazardModel> _liveHazards = const [];

  @override
  void initState() {
    super.initState();
    _loadLiveAnalytics();
  }

  Future<void> _loadLiveAnalytics() async {
    try {
      final hazards = await SafeDriveRepository.instance.fetchHazards();
      if (!mounted) {
        return;
      }
      setState(() => _liveHazards = hazards);
    } on AppException {
      // Keep sample distribution when offline.
    }
  }

  static const List<_ReportDefinition> _reportDefinitions = [
    _ReportDefinition(
      title: 'Accident trend report',
      description:
          'Monthly collisions, severity mix and injury totals for Taungoo.',
      icon: Icons.car_crash_outlined,
      color: AppColors.danger,
      format: 'PDF • XLSX',
    ),
    _ReportDefinition(
      title: 'Hazard response report',
      description:
          'Reports received, verified, resolved and average closure time.',
      icon: Icons.construction_outlined,
      color: AppColors.warning,
      format: 'PDF • CSV',
    ),
    _ReportDefinition(
      title: 'Driver and vehicle registry',
      description:
          'Registered accounts, verified vehicles and pending approvals.',
      icon: Icons.directions_car_outlined,
      color: AppColors.teal,
      format: 'XLSX',
    ),
    _ReportDefinition(
      title: 'Emergency readiness summary',
      description:
          'Service directory status and outstanding integration requirements.',
      icon: Icons.health_and_safety_outlined,
      color: AppColors.info,
      format: 'PDF',
    ),
  ];

  static const List<_ReportCatalogueEntry> _catalogue = [
    _ReportCatalogueEntry(
      name: 'Accident trend report',
      period: 'Jul–Dec 2026',
      format: 'PDF',
      status: 'Preview ready',
      statusTone: StatusTone.info,
      generated: '14 Dec 2026, 08:10',
    ),
    _ReportCatalogueEntry(
      name: 'Hazard response report',
      period: 'Dec 2026',
      format: 'CSV',
      status: 'Awaiting data',
      statusTone: StatusTone.warning,
      generated: 'Not generated',
    ),
    _ReportCatalogueEntry(
      name: 'Driver and vehicle registry',
      period: 'Current',
      format: 'XLSX',
      status: 'API pending',
      statusTone: StatusTone.neutral,
      generated: 'Not generated',
    ),
    _ReportCatalogueEntry(
      name: 'Monthly safety briefing',
      period: 'Dec 2026',
      format: 'PDF',
      status: 'Scheduled',
      statusTone: StatusTone.success,
      generated: 'Planned 31 Dec 2026',
    ),
  ];

  void _showNote(BuildContext context, String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) {
    final accidentChart = <AdminChartPoint>[
      for (var index = 0; index < SampleData.monthLabels.length; index++)
        AdminChartPoint(
          label: SampleData.monthLabels[index],
          value: SampleData.monthlyAccidents[index],
        ),
    ];

    final Map<HazardType, int> hazardCounts = _liveHazards.isNotEmpty
        ? {
            for (final type in HazardType.values)
              if (_liveHazards.any((h) => h.type == type))
                type: _liveHazards.where((h) => h.type == type).length,
          }
        : SampleData.hazardDistribution;

    final hazardChart = hazardCounts.entries
        .map(
          (entry) => AdminChartPoint(
            label: entry.key.label,
            value: entry.value,
            color: ModelStyle.hazardColor(entry.key),
          ),
        )
        .toList(growable: false);

    return AdminLayout(
      title: 'Reports',
      body: ListView(
        padding: const EdgeInsets.fromLTRB(24, 24, 24, 32),
        children: [
          AdminPageHeader(
            eyebrow: 'Communication',
            title: 'Reports and analytics',
            subtitle:
                'Prepare road-safety summaries for municipal planning, '
                'partner briefings and public accountability.',
            actions: [
              OutlinedButton.icon(
                onPressed: () => _showNote(
                  context,
                  'Date-range selection will use the reporting API.',
                ),
                icon: const Icon(Icons.date_range_outlined, size: 17),
                label: const Text('01–14 Dec 2026'),
              ),
              FilledButton.icon(
                onPressed: () => _showNote(
                  context,
                  'Report generation is not connected. No file was created.',
                ),
                icon: const Icon(Icons.file_download_outlined, size: 17),
                label: const Text('Generate report'),
              ),
            ],
          ),
          const SizedBox(height: 18),
          const InfoBanner(
            message:
                'Every chart and catalogue entry below uses illustrative '
                'sample data. No report can be exported from this preview and '
                'no file is written to disk.',
            tone: BannerTone.warning,
            icon: Icons.science_outlined,
          ),
          const SizedBox(height: 18),
          AdminResponsiveCardGrid(
            childHeight: 182,
            minItemWidth: 238,
            children: [
              for (final definition in _reportDefinitions)
                _ReportTypeCard(
                  definition: definition,
                  onOpen: () => _showNote(
                    context,
                    '${definition.title} will be generated by the reporting '
                    'API.',
                  ),
                ),
            ],
          ),
          const SizedBox(height: 16),
          LayoutBuilder(
            builder: (context, constraints) {
              if (constraints.maxWidth < 900) {
                return Column(
                  children: [
                    AdminBarChartCard(
                      title: 'Accident reports',
                      subtitle: 'Last six months • sample data',
                      data: accidentChart,
                    ),
                    const SizedBox(height: 16),
                    AdminDonutChartCard(
                      title: 'Hazard distribution',
                      subtitle: 'All time • sample data',
                      data: hazardChart,
                      centerLabel: 'Reports',
                    ),
                  ],
                );
              }
              return Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    flex: 3,
                    child: AdminBarChartCard(
                      title: 'Accident reports',
                      subtitle: 'Last six months • sample data',
                      data: accidentChart,
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    flex: 2,
                    child: AdminDonutChartCard(
                      title: 'Hazard distribution',
                      subtitle: 'All time • sample data',
                      data: hazardChart,
                      centerLabel: 'Reports',
                    ),
                  ),
                ],
              );
            },
          ),
          const SizedBox(height: 16),
          AdminDataTableCard(
            title: 'Report catalogue',
            subtitle: 'Prepared templates and their current readiness',
            minWidth: 900,
            actions: [
              TextButton(
                onPressed: () => _showNote(
                  context,
                  'Report scheduling will be managed by the reporting API.',
                ),
                child: const Text('Schedule'),
              ),
            ],
            columns: const [
              DataColumn(label: Text('Report')),
              DataColumn(label: Text('Period')),
              DataColumn(label: Text('Format')),
              DataColumn(label: Text('Status')),
              DataColumn(label: Text('Generated')),
              DataColumn(label: Text('')),
            ],
            rows: [
              for (final entry in _catalogue)
                DataRow(
                  cells: [
                    DataCell(
                      SizedBox(
                        width: 220,
                        child: Text(
                          entry.name,
                          style: const TextStyle(
                            color: AppColors.textPrimary,
                            fontSize: 11.5,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ),
                    DataCell(Text(entry.period)),
                    DataCell(
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 7,
                          vertical: 3,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.surfaceMuted,
                          borderRadius: BorderRadius.circular(6),
                          border: Border.all(color: AppColors.border),
                        ),
                        child: Text(
                          entry.format,
                          style: const TextStyle(
                            color: AppColors.textSecondary,
                            fontSize: 9.5,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ),
                    DataCell(
                      StatusBadge(
                        label: entry.status,
                        tone: entry.statusTone,
                        showDot: false,
                      ),
                    ),
                    DataCell(
                      Text(
                        entry.generated,
                        style: const TextStyle(
                          color: AppColors.textSecondary,
                          fontSize: 11,
                        ),
                      ),
                    ),
                    DataCell(
                      IconButton(
                        onPressed: () => _showNote(
                          context,
                          '${entry.name} export is disabled in this preview.',
                        ),
                        tooltip: 'Download report',
                        icon: const Icon(
                          Icons.file_download_outlined,
                          size: 18,
                        ),
                      ),
                    ),
                  ],
                ),
            ],
            footer: Row(
              children: [
                const Icon(
                  Icons.verified_outlined,
                  size: 14,
                  color: AppColors.textMuted,
                ),
                const SizedBox(width: 6),
                const Expanded(
                  child: Text(
                    'Sample figures are centralised in sample_data.dart so the '
                    'dashboard and reports remain consistent.',
                    style: TextStyle(
                      color: AppColors.textMuted,
                      fontSize: 10.5,
                    ),
                  ),
                ),
                TextButton(
                  onPressed: () => _showNote(
                    context,
                    'Data-quality checks will run against the live MySQL '
                    'database.',
                  ),
                  child: const Text('Data quality'),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          LayoutBuilder(
            builder: (context, constraints) {
              const distribution = _ReportingPrinciplesCard();
              const schedule = _ScheduledReportsCard();
              if (constraints.maxWidth < 900) {
                return const Column(
                  children: [
                    distribution,
                    SizedBox(height: 16),
                    schedule,
                  ],
                );
              }
              return const Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(child: distribution),
                  SizedBox(width: 16),
                  Expanded(child: schedule),
                ],
              );
            },
          ),
          const SizedBox(height: 16),
          const InfoBanner(
            message:
                '${AppConstants.backendNote} Exports will require role-based '
                'permissions, audit history and a secure file-delivery '
                'endpoint.',
            tone: BannerTone.neutral,
            icon: Icons.storage_outlined,
          ),
        ],
      ),
    );
  }
}

class _ReportTypeCard extends StatelessWidget {
  const _ReportTypeCard({required this.definition, required this.onOpen});

  final _ReportDefinition definition;
  final VoidCallback onOpen;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      padding: const EdgeInsets.all(18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 38,
                height: 38,
                decoration: BoxDecoration(
                  color: definition.color.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(11),
                ),
                child: Icon(
                  definition.icon,
                  color: definition.color,
                  size: 19,
                ),
              ),
              const Spacer(),
              Text(
                definition.format,
                style: const TextStyle(
                  color: AppColors.textMuted,
                  fontSize: 9,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 0.2,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            definition.title,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              color: AppColors.textPrimary,
              fontSize: 13,
              fontWeight: FontWeight.w700,
              letterSpacing: -0.1,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            definition.description,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              color: AppColors.textSecondary,
              fontSize: 10.5,
              height: 1.45,
            ),
          ),
          const Spacer(),
          Align(
            alignment: Alignment.centerLeft,
            child: TextButton(
              onPressed: onOpen,
              style: TextButton.styleFrom(
                padding: const EdgeInsets.symmetric(horizontal: 4),
                minimumSize: const Size(0, 32),
                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
              ),
              child: const Text('Open report'),
            ),
          ),
        ],
      ),
    );
  }
}

class _ReportingPrinciplesCard extends StatelessWidget {
  const _ReportingPrinciplesCard();

  @override
  Widget build(BuildContext context) {
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Reporting principles',
            style: TextStyle(
              color: AppColors.textPrimary,
              fontSize: 15,
              fontWeight: FontWeight.w700,
              letterSpacing: -0.2,
            ),
          ),
          const SizedBox(height: 4),
          const Text(
            'How Safe Drive will handle road-safety data',
            style: TextStyle(
              color: AppColors.textSecondary,
              fontSize: 11.5,
            ),
          ),
          const SizedBox(height: 16),
          const _PrincipleRow(
            icon: Icons.privacy_tip_outlined,
            title: 'Privacy by design',
            description:
                'Aggregated reports must not expose unnecessary personal '
                'details.',
          ),
          const SizedBox(height: 13),
          const _PrincipleRow(
            icon: Icons.rule_outlined,
            title: 'Consistent definitions',
            description:
                'Severity, status and resolution metrics follow one shared '
                'data dictionary.',
          ),
          const SizedBox(height: 13),
          const _PrincipleRow(
            icon: Icons.history_edu_outlined,
            title: 'Reproducible',
            description:
                'Each export records its period, filters and generation time.',
          ),
          const SizedBox(height: 13),
          const _PrincipleRow(
            icon: Icons.verified_outlined,
            title: 'Reviewed before release',
            description:
                'Public-facing summaries pass through administrator approval.',
          ),
        ],
      ),
    );
  }
}

class _ScheduledReportsCard extends StatelessWidget {
  const _ScheduledReportsCard();

  @override
  Widget build(BuildContext context) {
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Scheduled reporting',
            style: TextStyle(
              color: AppColors.textPrimary,
              fontSize: 15,
              fontWeight: FontWeight.w700,
              letterSpacing: -0.2,
            ),
          ),
          const SizedBox(height: 4),
          const Text(
            'Planned recurring outputs',
            style: TextStyle(
              color: AppColors.textSecondary,
              fontSize: 11.5,
            ),
          ),
          const SizedBox(height: 16),
          const _ScheduleRow(
            icon: Icons.today_outlined,
            title: 'Daily operations digest',
            detail: 'Every day • 07:00',
            status: 'Planned',
          ),
          const Divider(height: 20),
          const _ScheduleRow(
            icon: Icons.calendar_month_outlined,
            title: 'Monthly safety briefing',
            detail: 'Last day of month • 09:00',
            status: 'Planned',
          ),
          const Divider(height: 20),
          const _ScheduleRow(
            icon: Icons.query_stats_outlined,
            title: 'Quarterly review pack',
            detail: 'Every three months',
            status: 'Planned',
          ),
          const SizedBox(height: 16),
          const InfoBanner(
            message:
                'No scheduled job is active. A background reporting service '
                'will be added after the API is deployed.',
            tone: BannerTone.neutral,
            icon: Icons.schedule_outlined,
          ),
        ],
      ),
    );
  }
}

class _ScheduleRow extends StatelessWidget {
  const _ScheduleRow({
    required this.icon,
    required this.title,
    required this.detail,
    required this.status,
  });

  final IconData icon;
  final String title;
  final String detail;
  final String status;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 32,
          height: 32,
          decoration: BoxDecoration(
            color: AppColors.surfaceMuted,
            borderRadius: BorderRadius.circular(9),
          ),
          child: Icon(icon, size: 16, color: AppColors.textSecondary),
        ),
        const SizedBox(width: 9),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: const TextStyle(
                  color: AppColors.textPrimary,
                  fontSize: 11.5,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 1),
              Text(
                detail,
                style: const TextStyle(
                  color: AppColors.textMuted,
                  fontSize: 9.5,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(width: 6),
        StatusBadge(
          label: status,
          tone: StatusTone.neutral,
          showDot: false,
        ),
      ],
    );
  }
}

class _PrincipleRow extends StatelessWidget {
  const _PrincipleRow({
    required this.icon,
    required this.title,
    required this.description,
  });

  final IconData icon;
  final String title;
  final String description;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 17, color: AppColors.info),
        const SizedBox(width: 9),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: const TextStyle(
                  color: AppColors.textPrimary,
                  fontSize: 11.5,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                description,
                style: const TextStyle(
                  color: AppColors.textSecondary,
                  fontSize: 10.5,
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

class _ReportDefinition {
  const _ReportDefinition({
    required this.title,
    required this.description,
    required this.icon,
    required this.color,
    required this.format,
  });

  final String title;
  final String description;
  final IconData icon;
  final Color color;
  final String format;
}

class _ReportCatalogueEntry {
  const _ReportCatalogueEntry({
    required this.name,
    required this.period,
    required this.format,
    required this.status,
    required this.statusTone,
    required this.generated,
  });

  final String name;
  final String period;
  final String format;
  final String status;
  final StatusTone statusTone;
  final String generated;
}
