import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:safe_drive/app/app_routes.dart';
import 'package:safe_drive/core/constants/app_colors.dart';
import 'package:safe_drive/core/constants/app_constants.dart';
import 'package:safe_drive/core/constants/sample_data.dart';
import 'package:safe_drive/core/exceptions/app_exception.dart';
import 'package:safe_drive/core/localization/app_localizations.dart';
import 'package:safe_drive/core/utils/date_time_utils.dart';
import 'package:safe_drive/core/utils/model_style.dart';
import 'package:safe_drive/layouts/admin_layout.dart';
import 'package:safe_drive/models/accident_model.dart';
import 'package:safe_drive/models/road_hazard_model.dart';
import 'package:safe_drive/services/safe_drive_repository.dart';
import 'package:safe_drive/widgets/admin/admin_chart_placeholder.dart';
import 'package:safe_drive/widgets/admin/admin_data_table_card.dart';
import 'package:safe_drive/widgets/admin/admin_page_header.dart';
import 'package:safe_drive/widgets/admin/admin_responsive_card_grid.dart';
import 'package:safe_drive/widgets/admin/admin_stat_card.dart';
import 'package:safe_drive/widgets/common/info_banner.dart';
import 'package:safe_drive/widgets/common/status_badge.dart';

/// Administrator operations overview.
class AdminDashboardScreen extends StatefulWidget {
  const AdminDashboardScreen({super.key});

  @override
  State<AdminDashboardScreen> createState() => _AdminDashboardScreenState();
}

class _AdminDashboardScreenState extends State<AdminDashboardScreen> {
  DashboardSummary? _liveSummary;
  List<AccidentModel> _recentAccidents = SampleData.accidents;
  List<RoadHazardModel> _liveHazards = const [];

  @override
  void initState() {
    super.initState();
    _loadDashboard();
  }

  Future<void> _loadDashboard({bool notify = false}) async {
    try {
      final summary =
          await SafeDriveRepository.instance.fetchDashboardSummary();
      final accidents = await SafeDriveRepository.instance.fetchAccidents();
      final hazards = await SafeDriveRepository.instance.fetchHazards();
      if (!mounted) {
        return;
      }
      setState(() {
        _liveSummary = summary;
        if (accidents.isNotEmpty) {
          _recentAccidents = accidents;
        }
        _liveHazards = hazards;
      });
      if (notify) {
        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(
            const SnackBar(content: Text('Dashboard refreshed from database.')),
          );
      }
    } on AppException catch (error) {
      if (notify && mounted) {
        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(SnackBar(content: Text(error.message)));
      }
    }
  }

  void _showPreviewNote(BuildContext context, String feature) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(
            '$feature will be connected to the reporting API in a future '
            'release.',
          ),
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    final numberFormat = NumberFormat.decimalPattern();
    final driversCount =
        _liveSummary?.registeredDrivers ?? SampleData.registeredDrivers;
    final vehiclesCount =
        _liveSummary?.registeredVehicles ?? SampleData.registeredVehicles;
    final accidentsCount =
        _liveSummary?.totalAccidents ?? SampleData.accidentsThisMonth;
    final hazardsCount =
        _liveSummary?.activeHazards ?? SampleData.activeHazardCount;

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
      title: 'Dashboard',
      body: ListView(
        padding: const EdgeInsets.fromLTRB(24, 24, 24, 32),
        children: [
          AdminPageHeader(
            eyebrow: AppStrings.t('Overview', 'ခြုံငုံသုံးသပ်ချက်'),
            title: AppStrings.t(
              'Operations dashboard',
              'လုပ်ငန်းဆောင်ရွက်မှု ဒက်ရှ်ဘုတ်',
            ),
            subtitle: AppStrings.t(
              'A consolidated view of Safe Drive activity across Taungoo.',
              'တောင်ငူမြို့နယ် Safe Drive လုပ်ငန်းများကို တစ်နေရာတည်းမှ စောင့်ကြည့်ရန်။',
            ),
            actions: [
              OutlinedButton.icon(
                onPressed: () => _loadDashboard(notify: true),
                icon: const Icon(Icons.refresh_rounded, size: 17),
                label: Text(AppStrings.t('Refresh', 'ပြန်စစ်')),
              ),
              FilledButton.icon(
                onPressed: () =>
                    _showPreviewNote(context, 'Dashboard export'),
                icon: const Icon(Icons.file_download_outlined, size: 17),
                label: Text(AppStrings.t('Export report', 'အစီရင်ခံစာထုတ်')),
              ),
            ],
          ),
          const SizedBox(height: 18),
          InfoBanner(
            title: _liveSummary != null
                ? 'Connected to Safe Drive API'
                : 'Preview data only',
            message: _liveSummary != null
                ? 'KPI totals are loaded live from the ASP.NET Core Web API.'
                : 'Dashboard totals, charts and tables use illustrative '
                    'records. Sign in with the backend running for live data.',
            tone: _liveSummary != null
                ? BannerTone.success
                : BannerTone.warning,
            icon: _liveSummary != null
                ? Icons.cloud_done_outlined
                : Icons.science_outlined,
          ),
          const SizedBox(height: 18),
          AdminResponsiveCardGrid(
            childHeight: 158,
            children: [
              AdminStatCard(
                title: AppStrings.t('Registered drivers', 'မှတ်ပုံတင် ယာဉ်မောင်းများ'),
                value: numberFormat.format(driversCount),
                icon: Icons.people_outline_rounded,
                accentColor: AppColors.info,
                trendLabel: '+8.2%',
                helper: _liveSummary != null
                    ? AppStrings.t('live count', 'Database မှ')
                    : AppStrings.t('vs last month', 'ယခင်လနှင့်နှိုင်းယှဉ်'),
              ),
              AdminStatCard(
                title: AppStrings.t('Registered vehicles', 'မှတ်ပုံတင် ယာဉ်များ'),
                value: numberFormat.format(vehiclesCount),
                icon: Icons.directions_car_outlined,
                accentColor: AppColors.teal,
                trendLabel: '+4.6%',
                helper: _liveSummary != null
                    ? AppStrings.t('live count', 'Database မှ')
                    : AppStrings.t('vs last month', 'ယခင်လနှင့်နှိုင်းယှဉ်'),
              ),
              AdminStatCard(
                title: AppStrings.t('Accidents this month', 'မတော်တဆမှုများ'),
                value: numberFormat.format(accidentsCount),
                icon: Icons.car_crash_outlined,
                accentColor: AppColors.danger,
                trendLabel: '-14.3%',
                trendUp: false,
                helper: _liveSummary != null
                    ? AppStrings.t('live total', 'စုစုပေါင်း')
                    : AppStrings.t('vs last month', 'ယခင်လနှင့်နှိုင်းယှဉ်'),
              ),
              AdminStatCard(
                title: AppStrings.t('Active road hazards', 'လက်ရှိ လမ်းအန္တရာယ်များ'),
                value: hazardsCount.toString().padLeft(2, '0'),
                icon: Icons.construction_outlined,
                accentColor: AppColors.warning,
                trendLabel: '+2',
                helper: AppStrings.t('awaiting action', 'ဆောင်ရွက်ရန်ကျန်'),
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
                      title: 'Hazards by category',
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
                      title: 'Hazards by category',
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
            title: 'Recent accident reports',
            subtitle: 'Latest sample reports awaiting review or closure',
            minWidth: 900,
            actions: [
              TextButton(
                onPressed: () =>
                    Navigator.of(context).pushReplacementNamed(
                  AppRoutes.adminAccidents,
                ),
                child: const Text('View all'),
              ),
            ],
            columns: const [
              DataColumn(label: Text('Reference')),
              DataColumn(label: Text('Location')),
              DataColumn(label: Text('Severity')),
              DataColumn(label: Text('Status')),
              DataColumn(label: Text('Reported')),
            ],
            rows: [
              for (final accident in _recentAccidents.take(4))
                DataRow(
                  cells: [
                    DataCell(
                      Text(
                        accident.id,
                        style: const TextStyle(
                          color: AppColors.primary,
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    DataCell(
                      SizedBox(
                        width: 220,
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
                    DataCell(Text(DateTimeUtils.formatDate(accident.occurredAt))),
                  ],
                ),
            ],
            footer: Row(
              children: [
                const Icon(
                  Icons.info_outline_rounded,
                  size: 14,
                  color: AppColors.textMuted,
                ),
                const SizedBox(width: 6),
                const Expanded(
                  child: Text(
                    'Sample records shown. Live accident data will be served '
                    'by the ASP.NET Core API.',
                    style: TextStyle(
                      color: AppColors.textMuted,
                      fontSize: 10.5,
                    ),
                  ),
                ),
                TextButton(
                  onPressed: () => Navigator.of(context).pushReplacementNamed(
                    AppRoutes.adminReports,
                  ),
                  child: const Text('Open reports'),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          AppCardPreviewNote(
            onOpenHazards: () => Navigator.of(context).pushReplacementNamed(
              AppRoutes.adminHazards,
            ),
          ),
        ],
      ),
    );
  }
}

class AppCardPreviewNote extends StatelessWidget {
  const AppCardPreviewNote({super.key, required this.onOpenHazards});

  final VoidCallback onOpenHazards;

  @override
  Widget build(BuildContext context) {
    final activeHazards = SampleData.hazards
        .where((hazard) => hazard.status != HazardStatus.resolved)
        .length;

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.primary,
        borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
      ),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final content = Row(
            children: [
              Container(
                width: 42,
                height: 42,
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(
                  Icons.construction_rounded,
                  color: AppColors.secondary,
                  size: 21,
                ),
              ),
              const SizedBox(width: 13),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Hazard review queue',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 13.5,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      '$activeHazards sample hazards are pending, verified or '
                      'in progress.',
                      style: TextStyle(
                        color: Colors.white.withValues(alpha: 0.62),
                        fontSize: 11,
                        height: 1.45,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          );

          if (constraints.maxWidth < 540) {
            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                content,
                const SizedBox(height: 14),
                OutlinedButton(
                  onPressed: onOpenHazards,
                  style: OutlinedButton.styleFrom(
                    foregroundColor: Colors.white,
                    side: BorderSide(
                      color: Colors.white.withValues(alpha: 0.2),
                    ),
                  ),
                  child: const Text('Review hazards'),
                ),
              ],
            );
          }

          return Row(
            children: [
              Expanded(child: content),
              const SizedBox(width: 16),
              OutlinedButton(
                onPressed: onOpenHazards,
                style: OutlinedButton.styleFrom(
                  foregroundColor: Colors.white,
                  side: BorderSide(
                    color: Colors.white.withValues(alpha: 0.2),
                  ),
                ),
                child: const Text('Review hazards'),
              ),
            ],
          );
        },
      ),
    );
  }
}
