import 'package:material_ui/material_ui.dart';
import 'package:safe_drive/core/constants/app_colors.dart';
import 'package:safe_drive/core/constants/app_constants.dart';
import 'package:safe_drive/core/exceptions/app_exception.dart';
import 'package:safe_drive/core/localization/app_localizations.dart';
import 'package:safe_drive/core/utils/date_time_utils.dart';
import 'package:safe_drive/core/utils/validators.dart';
import 'package:safe_drive/layouts/mobile_layout.dart';
import 'package:safe_drive/services/safe_drive_repository.dart';
import 'package:safe_drive/widgets/common/app_button.dart';
import 'package:safe_drive/widgets/common/app_card.dart';
import 'package:safe_drive/widgets/common/app_text_field.dart';
import 'package:safe_drive/widgets/common/info_banner.dart';
import 'package:safe_drive/widgets/common/section_header.dart';

/// Driving-history screen connected to `/api/trips` with sample fallback.
class DrivingHistoryScreen extends StatefulWidget {
  const DrivingHistoryScreen({super.key});

  @override
  State<DrivingHistoryScreen> createState() => _DrivingHistoryScreenState();
}

class _DrivingHistoryScreenState extends State<DrivingHistoryScreen> {
  static final List<_DriveRecord> _sampleDrives = [
    _DriveRecord(
      route: 'Bago Road • Town loop',
      date: '13 Dec 2026',
      distance: '8.4 km',
      duration: '22 min',
      notes: 1,
      color: AppColors.info,
    ),
    _DriveRecord(
      route: 'Taungoo → Yedashe',
      date: '11 Dec 2026',
      distance: '24.1 km',
      duration: '38 min',
      notes: 0,
      color: AppColors.teal,
    ),
    _DriveRecord(
      route: 'Kandawgyi Road',
      date: '9 Dec 2026',
      distance: '5.2 km',
      duration: '15 min',
      notes: 0,
      color: AppColors.success,
    ),
    _DriveRecord(
      route: 'Shwe Oo Daung circuit',
      date: '7 Dec 2026',
      distance: '6.8 km',
      duration: '19 min',
      notes: 2,
      color: AppColors.warning,
    ),
  ];

  List<_DriveRecord> _drives = _sampleDrives;
  bool _isLive = false;

  @override
  void initState() {
    super.initState();
    _loadTrips();
  }

  _DriveRecord _toDriveRecord(DrivingTripRecord trip) {
    final color = trip.safetyNotes == 0
        ? AppColors.success
        : trip.safetyNotes == 1
            ? AppColors.info
            : AppColors.warning;
    return _DriveRecord(
      route: trip.routeName,
      date: DateTimeUtils.formatDate(trip.completedAt),
      distance: '${trip.distanceKm.toStringAsFixed(1)} km',
      duration: '${trip.durationMinutes} min',
      notes: trip.safetyNotes,
      color: color,
    );
  }

  Future<void> _loadTrips() async {
    try {
      final live = await SafeDriveRepository.instance.fetchMyTrips();
      if (!mounted) {
        return;
      }
      setState(() {
        if (live.isNotEmpty) {
          _drives = live.map(_toDriveRecord).toList(growable: false);
        }
        _isLive = true;
      });
    } on AppException {
      // Keep sample drives when offline.
    }
  }

  Future<void> _logDriveDialog() async {
    final formKey = GlobalKey<FormState>();
    final routeCtrl = TextEditingController();
    final kmCtrl = TextEditingController(text: '6.5');
    final minCtrl = TextEditingController(text: '18');
    var saving = false;

    final created = await showDialog<DrivingTripRecord>(
      context: context,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              title: const Text('Log a completed drive'),
              content: SizedBox(
                width: 400,
                child: Form(
                  key: formKey,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      AppTextField(
                        controller: routeCtrl,
                        label: 'Route (e.g. Bago Road → Station)',
                        prefixIcon: Icons.route_outlined,
                        validator: (v) =>
                            Validators.requiredField(v, fieldName: 'Route'),
                      ),
                      const SizedBox(height: 10),
                      Row(
                        children: [
                          Expanded(
                            child: AppTextField(
                              controller: kmCtrl,
                              label: 'Distance (km)',
                              keyboardType: TextInputType.number,
                              validator: Validators.positiveNumber,
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: AppTextField(
                              controller: minCtrl,
                              label: 'Duration (min)',
                              keyboardType: TextInputType.number,
                              validator: Validators.positiveNumber,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
              actions: [
                TextButton(
                  onPressed: saving
                      ? null
                      : () => Navigator.of(dialogContext).pop(),
                  child: const Text('Cancel'),
                ),
                FilledButton(
                  onPressed: saving
                      ? null
                      : () async {
                          if (!(formKey.currentState?.validate() ?? false)) {
                            return;
                          }
                          setDialogState(() => saving = true);
                          try {
                            final trip =
                                await SafeDriveRepository.instance.logTrip(
                              routeName: routeCtrl.text,
                              distanceKm:
                                  double.tryParse(kmCtrl.text.trim()) ?? 5.0,
                              durationMinutes:
                                  int.tryParse(minCtrl.text.trim()) ?? 15,
                            );
                            if (dialogContext.mounted) {
                              Navigator.of(dialogContext).pop(trip);
                            }
                          } on AppException catch (error) {
                            setDialogState(() => saving = false);
                            if (mounted) {
                              ScaffoldMessenger.of(this.context)
                                ..hideCurrentSnackBar()
                                ..showSnackBar(
                                  SnackBar(content: Text(error.message)),
                                );
                            }
                          }
                        },
                  child: Text(saving ? 'Saving...' : 'Save trip'),
                ),
              ],
            );
          },
        );
      },
    );

    routeCtrl.dispose();
    kmCtrl.dispose();
    minCtrl.dispose();

    if (created != null && mounted) {
      setState(() {
        _drives = [_toDriveRecord(created), ..._drives];
        _isLive = true;
      });
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(content: Text('Trip "${created.routeName}" saved.')),
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    return MobileLayout(
      title: AppStrings.t('Driving History', 'ခရီးစဉ်မှတ်တမ်း'),
      subtitle: _isLive
          ? AppStrings.t(
              'Synced with Safe Drive database',
              'Safe Drive database နှင့် ချိတ်ဆက်ပြီး',
            )
          : AppStrings.t('Sample summary', 'နမူနာ အကျဉ်းချုပ်'),
      showBackButton: true,
      showNotificationAction: false,
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 28),
        children: [
          InfoBanner(
            title: _isLive
                ? AppStrings.t('Connected to database', 'Database ချိတ်ဆက်ပြီး')
                : AppStrings.t('Sample history only', 'နမူနာ မှတ်တမ်း'),
            message: _isLive
                ? AppStrings.t(
                    'Your logged drives are stored in the Safe Drive database.',
                    'သင့်မောင်းနှင်မှု ခရီးစဉ်များကို database ထဲတွင် သိမ်းဆည်းထားပါသည်။',
                  )
                : AppStrings.t(
                    'Sign in while SafeDrive.Api is running to load and log '
                    'your real trips.',
                    'တကယ့်ခရီးစဉ်များ မှတ်တမ်းတင်ရန် SafeDrive.Api ဖွင့်၍ ဝင်ရောက်ပါ။',
                  ),
            tone: _isLive ? BannerTone.success : BannerTone.warning,
            icon: _isLive ? Icons.cloud_done_outlined : Icons.route_outlined,
          ),
          const SizedBox(height: 14),
          AppButton(
            label: AppStrings.t('Log a drive', 'ခရီးစဉ်အသစ် မှတ်မည်'),
            icon: Icons.add_road_rounded,
            isFullWidth: true,
            onPressed: _logDriveDialog,
          ),
          const SizedBox(height: 16),
          const _HistorySummary(),
          const SizedBox(height: 20),
          const SectionHeader(
            title: 'Weekly activity',
            subtitle: 'Sample distance profile',
          ),
          const SizedBox(height: 10),
          const AppCard(
            child: Column(
              children: [
                _WeeklyBars(
                  values: [0.35, 0.58, 0.42, 0.76, 0.51, 0.9, 0.28],
                  labels: ['M', 'T', 'W', 'T', 'F', 'S', 'S'],
                ),
                SizedBox(height: 12),
                Row(
                  children: [
                    Icon(
                      Icons.info_outline_rounded,
                      size: 13,
                      color: AppColors.textMuted,
                    ),
                    SizedBox(width: 5),
                    Expanded(
                      child: Text(
                        'Illustrative activity • no GPS session was recorded.',
                        style: TextStyle(
                          color: AppColors.textMuted,
                          fontSize: 10,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 22),
          const SectionHeader(
            title: 'Recent drives',
            subtitle: 'Four sample journeys',
          ),
          const SizedBox(height: 10),
          for (var index = 0; index < _drives.length; index++) ...[
            _DriveCard(record: _drives[index]),
            if (index != _drives.length - 1) const SizedBox(height: 10),
          ],
          const SizedBox(height: 22),
          const InfoBanner(
            message:
                'When live tracking is approved, sessions will be uploaded to '
                'the Safe Drive API and stored in MySQL with clear privacy '
                'controls.',
            tone: BannerTone.neutral,
            icon: Icons.cloud_outlined,
          ),
        ],
      ),
    );
  }
}

class _HistorySummary extends StatelessWidget {
  const _HistorySummary();

  @override
  Widget build(BuildContext context) {
    return Container(
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        gradient: AppColors.heroGradient,
        borderRadius: BorderRadius.circular(AppSpacing.radiusXl),
      ),
      child: Stack(
        children: [
          Positioned(
            right: -45,
            top: -50,
            child: Container(
              width: 160,
              height: 160,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: AppColors.secondary.withValues(alpha: 0.12),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Expanded(
                      child: Text(
                        'December 2026',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(999),
                      ),
                      child: const Text(
                        'SAMPLE',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 8,
                          fontWeight: FontWeight.w800,
                          letterSpacing: 0.6,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 18),
                const Row(
                  children: [
                    Expanded(
                      child: _SummaryStat(label: 'Distance', value: '42.6 km'),
                    ),
                    _SummaryDivider(),
                    Expanded(
                      child: _SummaryStat(label: 'Journeys', value: '9'),
                    ),
                    _SummaryDivider(),
                    Expanded(
                      child: _SummaryStat(label: 'Notes', value: '3'),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                Text(
                  'A calm, focused drive is the safest kind.',
                  style: TextStyle(
                    color: Colors.white.withValues(alpha: 0.55),
                    fontSize: 9.5,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _SummaryStat extends StatelessWidget {
  const _SummaryStat({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          value,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 18,
            fontWeight: FontWeight.w800,
            letterSpacing: -0.4,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          label,
          style: TextStyle(
            color: Colors.white.withValues(alpha: 0.5),
            fontSize: 9.5,
          ),
        ),
      ],
    );
  }
}

class _SummaryDivider extends StatelessWidget {
  const _SummaryDivider();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 1,
      height: 32,
      margin: const EdgeInsets.symmetric(horizontal: 10),
      color: Colors.white.withValues(alpha: 0.12),
    );
  }
}

class _WeeklyBars extends StatelessWidget {
  const _WeeklyBars({required this.values, required this.labels});

  final List<double> values;
  final List<String> labels;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 120,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (var index = 0; index < values.length; index++)
            Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 4),
                child: Column(
                  children: [
                    Expanded(
                      child: Align(
                        alignment: Alignment.bottomCenter,
                        child: FractionallySizedBox(
                          heightFactor: values[index],
                          widthFactor: 0.64,
                          child: Container(
                            decoration: BoxDecoration(
                              gradient: LinearGradient(
                                begin: Alignment.bottomCenter,
                                end: Alignment.topCenter,
                                colors: index == 5
                                    ? [
                                        AppColors.secondaryDark,
                                        AppColors.secondary,
                                      ]
                                    : [
                                        AppColors.primary.withValues(
                                          alpha: 0.32,
                                        ),
                                        AppColors.primary.withValues(
                                          alpha: 0.16,
                                        ),
                                      ],
                              ),
                              borderRadius: const BorderRadius.vertical(
                                top: Radius.circular(5),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 7),
                    Text(
                      labels[index],
                      style: TextStyle(
                        color: index == 5
                            ? AppColors.primary
                            : AppColors.textMuted,
                        fontSize: 9.5,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _DriveCard extends StatelessWidget {
  const _DriveCard({required this.record});

  final _DriveRecord record;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      padding: const EdgeInsets.all(14),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: record.color.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(11),
            ),
            child: Icon(
              Icons.alt_route_rounded,
              color: record.color,
              size: 19,
            ),
          ),
          const SizedBox(width: 11),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  record.route,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: AppColors.textPrimary,
                    fontSize: 12.5,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 3),
                Row(
                  children: [
                    Text(
                      record.date,
                      style: const TextStyle(
                        color: AppColors.textMuted,
                        fontSize: 10,
                      ),
                    ),
                    const SizedBox(width: 7),
                    const Text(
                      '•',
                      style: TextStyle(
                        color: AppColors.textMuted,
                        fontSize: 9,
                      ),
                    ),
                    const SizedBox(width: 7),
                    Flexible(
                      child: Text(
                        '${record.notes} note${record.notes == 1 ? '' : 's'}',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: AppColors.textMuted,
                          fontSize: 10,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                record.distance,
                style: const TextStyle(
                  color: AppColors.textPrimary,
                  fontSize: 12,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 3),
              Text(
                record.duration,
                style: const TextStyle(
                  color: AppColors.textMuted,
                  fontSize: 9.5,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _DriveRecord {
  const _DriveRecord({
    required this.route,
    required this.date,
    required this.distance,
    required this.duration,
    required this.notes,
    required this.color,
  });

  final String route;
  final String date;
  final String distance;
  final String duration;
  final int notes;
  final Color color;
}
