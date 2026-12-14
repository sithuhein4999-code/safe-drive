import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:safe_drive/core/constants/app_colors.dart';
import 'package:safe_drive/core/constants/app_constants.dart';
import 'package:safe_drive/core/exceptions/app_exception.dart';
import 'package:safe_drive/core/localization/app_localizations.dart';
import 'package:safe_drive/core/utils/date_time_utils.dart';
import 'package:safe_drive/layouts/admin_layout.dart';
import 'package:safe_drive/services/alarm_sound.dart';
import 'package:safe_drive/services/safe_drive_repository.dart';
import 'package:safe_drive/widgets/admin/admin_data_table_card.dart';
import 'package:safe_drive/widgets/admin/admin_page_header.dart';
import 'package:safe_drive/widgets/admin/admin_responsive_card_grid.dart';
import 'package:safe_drive/widgets/admin/admin_stat_card.dart';
import 'package:safe_drive/widgets/common/app_card.dart';
import 'package:safe_drive/widgets/common/empty_state.dart';
import 'package:safe_drive/widgets/common/info_banner.dart';
import 'package:safe_drive/widgets/common/status_badge.dart';

/// Live emergency coordination console connected to `/api/sos` and `/api/emergency-contacts`.
class EmergencyManagementScreen extends StatefulWidget {
  const EmergencyManagementScreen({super.key});

  @override
  State<EmergencyManagementScreen> createState() =>
      _EmergencyManagementScreenState();
}

class _EmergencyManagementScreenState extends State<EmergencyManagementScreen> {
  Timer? _refreshTimer;
  List<SosAlertRecord> _alerts = const [];
  List<EmergencyContactRecord> _contacts = const [];
  bool _isLive = false;

  @override
  void initState() {
    super.initState();
    _loadData();
    if (SafeDriveRepository.instance.auth.isAuthenticated) {
      _refreshTimer = Timer.periodic(
        const Duration(seconds: 4),
        (_) => _loadData(),
      );
    }
  }

  @override
  void dispose() {
    _refreshTimer?.cancel();
    super.dispose();
  }

  Future<void> _loadData({bool notify = false}) async {
    try {
      final alerts = await SafeDriveRepository.instance.fetchAllSosAlerts();
      final contacts =
          await SafeDriveRepository.instance.fetchEmergencyContacts();
      if (!mounted) {
        return;
      }
      setState(() {
        _alerts = alerts;
        _contacts = contacts;
        _isLive = true;
      });
      if (notify) {
        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(
            SnackBar(
              content: Text('Loaded ${alerts.length} SOS alert(s) from database.'),
            ),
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

  Future<void> _acknowledge(SosAlertRecord alert) async {
    AlarmSound.stopEmergencySiren();
    try {
      await SafeDriveRepository.instance.acknowledgeSosAlert(alert.id);
      await _loadData();
    } on AppException catch (error) {
      if (mounted) {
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
            '$feature is connected to Safe Drive internal SOS alerts.',
          ),
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    final activeCount = _alerts.where((a) => a.status == 'active').length;

    return AdminLayout(
      title: 'Emergency',
      body: ListView(
        padding: const EdgeInsets.fromLTRB(24, 24, 24, 32),
        children: [
          AdminPageHeader(
            eyebrow: AppStrings.t('Operations', 'လုပ်ငန်းဆောင်ရွက်မှု'),
            title: AppStrings.t(
              'Emergency coordination',
              'အရေးပေါ် SOS စီမံခန့်ခွဲမှု',
            ),
            subtitle: AppStrings.t(
              'Monitor live SOS alarms from Taungoo drivers and public users.',
              'တောင်ငူ ယာဉ်မောင်းနှင့် ပြည်သူများထံမှ အရေးပေါ် SOS အချက်ပေးချက်များ စောင့်ကြည့်ရန်။',
            ),
            actions: [
              OutlinedButton.icon(
                onPressed: () => _loadData(notify: true),
                icon: const Icon(Icons.refresh_rounded, size: 17),
                label: Text(AppStrings.t('Refresh', 'ပြန်စစ်')),
              ),
              FilledButton.icon(
                onPressed: AlarmSound.playEmergencySiren,
                icon: const Icon(Icons.volume_up_rounded, size: 17),
                label: Text(AppStrings.t('Test Alarm', 'Alarm စမ်းမည်')),
              ),
            ],
          ),
          const SizedBox(height: 18),
          InfoBanner(
            title: _isLive
                ? AppStrings.t(
                    'Live SOS monitoring active',
                    'အရေးပေါ် SOS စောင့်ကြည့်မှု ဖွင့်ထားသည်',
                  )
                : AppStrings.t(
                    'Waiting for API connection',
                    'API ချိတ်ဆက်မှု စောင့်ဆိုင်းနေသည်',
                  ),
            message: _isLive
                ? AppStrings.t(
                    'Incoming SOS alerts from mobile users appear below '
                    'automatically with an audible alarm.',
                    'Mobile App မှ SOS ခလုတ်နှိပ်လိုက်သည်နှင့် အောက်တွင် Alarm အသံနှင့်အတူ ချက်ချင်းပေါ်လာပါမည်။',
                  )
                : AppStrings.t(
                    'Sign in as Administrator while SafeDrive.Api is running '
                    'to receive live SOS alerts.',
                    'Live SOS များ လက်ခံရန် SafeDrive.Api ဖွင့်ပြီး Admin အကောင့်ဖြင့် ဝင်ပါ။',
                  ),
            tone: activeCount > 0
                ? BannerTone.danger
                : _isLive
                    ? BannerTone.success
                    : BannerTone.warning,
            icon: activeCount > 0
                ? Icons.emergency_rounded
                : Icons.cloud_done_outlined,
          ),
          const SizedBox(height: 18),
          AdminResponsiveCardGrid(
            childHeight: 158,
            children: [
              AdminStatCard(
                title: AppStrings.t(
                  'Live emergency requests',
                  'လက်ရှိ အရေးပေါ် SOS များ',
                ),
                value: '$activeCount',
                icon: Icons.sos_outlined,
                accentColor: AppColors.danger,
                helper: '${_alerts.length} total logged',
              ),
              AdminStatCard(
                title: AppStrings.t(
                  'Verified service contacts',
                  'အရေးပေါ် ဌာနအဆက်အသွယ်များ',
                ),
                value: '${_contacts.length}',
                icon: Icons.contact_phone_outlined,
                accentColor: AppColors.warning,
                helper: _isLive ? 'in database' : 'offline',
              ),
              AdminStatCard(
                title: AppStrings.t(
                  'Active dispatch channels',
                  'ချိတ်ဆက်ထားသော စနစ်',
                ),
                value: _isLive ? '1' : '0',
                icon: Icons.call_outlined,
                accentColor: AppColors.info,
                helper: _isLive ? 'Safe Drive SOS live' : 'offline',
              ),
            ],
          ),
          const SizedBox(height: 16),
          LayoutBuilder(
            builder: (context, constraints) {
              final liveCard = _LiveRequestsCard(
                alerts: _alerts,
                isLive: _isLive,
                onRefresh: () => _loadData(notify: true),
                onAcknowledge: _acknowledge,
              );
              if (constraints.maxWidth < 900) {
                return Column(
                  children: [
                    liveCard,
                    const SizedBox(height: 16),
                    const _ReadinessCard(),
                  ],
                );
              }
              return Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(flex: 3, child: liveCard),
                  const SizedBox(width: 16),
                  const Expanded(flex: 2, child: _ReadinessCard()),
                ],
              );
            },
          ),
          const SizedBox(height: 16),
          AdminDataTableCard(
            title: 'Emergency service directory',
            subtitle:
                'Placeholder contacts for the approved Taungoo response '
                'network',
            minWidth: 900,
            actions: [
              TextButton(
                onPressed: () =>
                    _showPreviewNote(context, 'Contact configuration'),
                child: const Text('Configure contacts'),
              ),
            ],
            columns: const [
              DataColumn(label: Text('Service')),
              DataColumn(label: Text('Coverage')),
              DataColumn(label: Text('Contact status')),
              DataColumn(label: Text('Integration')),
              DataColumn(label: Text('')),
            ],
            rows: [
              _serviceRow(
                context: context,
                icon: Icons.local_hospital_outlined,
                color: AppColors.danger,
                service: 'Ambulance service',
                coverage: 'Taungoo municipal area',
              ),
              _serviceRow(
                context: context,
                icon: Icons.local_fire_department_outlined,
                color: AppColors.warning,
                service: 'Fire and rescue',
                coverage: 'Township wide',
              ),
              _serviceRow(
                context: context,
                icon: Icons.local_police_outlined,
                color: AppColors.info,
                service: 'Traffic police',
                coverage: 'Highway and town roads',
              ),
              _serviceRow(
                context: context,
                icon: Icons.car_repair_outlined,
                color: AppColors.teal,
                service: 'Road recovery team',
                coverage: 'Bago Road corridor',
              ),
            ],
            footer: Row(
              children: [
                const Icon(
                  Icons.lock_outline_rounded,
                  size: 14,
                  color: AppColors.textMuted,
                ),
                const SizedBox(width: 6),
                const Expanded(
                  child: Text(
                    'Contact numbers are not included in the source code. '
                    'Official values will be provisioned securely.',
                    style: TextStyle(
                      color: AppColors.textMuted,
                      fontSize: 10.5,
                    ),
                  ),
                ),
                TextButton(
                  onPressed: () =>
                      _showPreviewNote(context, 'Service-level agreements'),
                  child: const Text('Readiness notes'),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          const InfoBanner(
            message:
                '${AppConstants.backendNote} Any live emergency capability '
                'requires a written agreement with the responsible services, a '
                'verified contact directory and audit logging.',
            tone: BannerTone.warning,
            icon: Icons.assured_workload_outlined,
          ),
        ],
      ),
    );
  }

  DataRow _serviceRow({
    required BuildContext context,
    required IconData icon,
    required Color color,
    required String service,
    required String coverage,
  }) {
    return DataRow(
      cells: [
        DataCell(
          SizedBox(
            width: 210,
            child: Row(
              children: [
                Container(
                  width: 30,
                  height: 30,
                  decoration: BoxDecoration(
                    color: color.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(9),
                  ),
                  child: Icon(icon, size: 15, color: color),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    service,
                    style: const TextStyle(
                      color: AppColors.textPrimary,
                      fontSize: 11.5,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        DataCell(Text(coverage)),
        const DataCell(
          StatusBadge(
            label: 'Not configured',
            tone: StatusTone.neutral,
            showDot: false,
          ),
        ),
        const DataCell(
          StatusBadge(
            label: 'Pending approval',
            tone: StatusTone.warning,
          ),
        ),
        DataCell(
          IconButton(
            onPressed: () {
              _showPreviewNote(context, 'Emergency contact details');
            },
            tooltip: 'Contact details',
            icon: const Icon(Icons.visibility_outlined, size: 18),
          ),
        ),
      ],
    );
  }
}

class _LiveRequestsCard extends StatelessWidget {
  const _LiveRequestsCard({
    required this.alerts,
    required this.isLive,
    required this.onRefresh,
    required this.onAcknowledge,
  });

  final List<SosAlertRecord> alerts;
  final bool isLive;
  final VoidCallback onRefresh;
  final ValueChanged<SosAlertRecord> onAcknowledge;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      padding: EdgeInsets.zero,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 12),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        AppStrings.t(
                          'Active emergency requests',
                          'လက်ရှိ အရေးပေါ် SOS တောင်းဆိုမှုများ',
                        ),
                        style: const TextStyle(
                          color: AppColors.textPrimary,
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                          letterSpacing: -0.2,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        isLive
                            ? '${alerts.length} SOS alert(s) recorded in database'
                            : 'Waiting for SafeDrive.Api connection.',
                        style: const TextStyle(
                          color: AppColors.textSecondary,
                          fontSize: 11.5,
                        ),
                      ),
                    ],
                  ),
                ),
                StatusBadge(
                  label: isLive ? 'Live' : 'Offline',
                  tone: isLive ? StatusTone.success : StatusTone.neutral,
                  showDot: isLive,
                ),
              ],
            ),
          ),
          const Divider(height: 1),
          if (alerts.isEmpty)
            EmptyState(
              icon: Icons.health_and_safety_outlined,
              title: AppStrings.t(
                'No emergency SOS alerts yet',
                'အရေးပေါ် SOS အချက်ပေးချက် မရှိသေးပါ',
              ),
              message: AppStrings.t(
                'When a driver or public user taps SOS, it will appear here '
                'immediately with their location.',
                'ယာဉ်မောင်း သို့မဟုတ် ပြည်သူတစ်ဦး SOS နှိပ်လိုက်သည်နှင့် ဤနေရာတွင် ချက်ချင်းပေါ်လာပါမည်။',
              ),
              action: TextButton.icon(
                onPressed: onRefresh,
                icon: const Icon(Icons.refresh_rounded, size: 16),
                label: Text(AppStrings.t('Refresh', 'ပြန်စစ်မည်')),
              ),
            )
          else
            for (var i = 0; i < alerts.length; i++) ...[
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 14, 20, 14),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      width: 40,
                      height: 40,
                      decoration: BoxDecoration(
                        color: alerts[i].status == 'active'
                            ? AppColors.dangerSoft
                            : AppColors.surfaceMuted,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Icon(
                        Icons.emergency_rounded,
                        color: alerts[i].status == 'active'
                            ? AppColors.danger
                            : AppColors.textMuted,
                        size: 20,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Expanded(
                                child: Text(
                                  '${alerts[i].userName} (${alerts[i].id})',
                                  style: const TextStyle(
                                    color: AppColors.textPrimary,
                                    fontSize: 13.5,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                              ),
                              StatusBadge(
                                label: alerts[i].status == 'active'
                                    ? 'ACTIVE SOS'
                                    : 'Acknowledged',
                                tone: alerts[i].status == 'active'
                                    ? StatusTone.danger
                                    : StatusTone.success,
                              ),
                            ],
                          ),
                          const SizedBox(height: 4),
                          Text(
                            '${alerts[i].locationName} • ${alerts[i].userPhone}',
                            style: const TextStyle(
                              color: AppColors.textSecondary,
                              fontSize: 12,
                            ),
                          ),
                          const SizedBox(height: 3),
                          Text(
                            DateTimeUtils.formatDateTime(alerts[i].triggeredAt),
                            style: const TextStyle(
                              color: AppColors.textMuted,
                              fontSize: 10.5,
                            ),
                          ),
                          if (alerts[i].status == 'active') ...[
                            const SizedBox(height: 8),
                            Wrap(
                              spacing: 8,
                              children: [
                                OutlinedButton.icon(
                                  onPressed: AlarmSound.playEmergencySiren,
                                  icon: const Icon(
                                    Icons.volume_up_rounded,
                                    size: 15,
                                  ),
                                  label: const Text('Replay Alarm'),
                                ),
                                FilledButton.icon(
                                  onPressed: () => onAcknowledge(alerts[i]),
                                  style: FilledButton.styleFrom(
                                    backgroundColor: AppColors.danger,
                                  ),
                                  icon: const Icon(
                                    Icons.check_rounded,
                                    size: 15,
                                  ),
                                  label: const Text('Acknowledge'),
                                ),
                              ],
                            ),
                          ],
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              if (i != alerts.length - 1) const Divider(height: 1, indent: 72),
            ],
        ],
      ),
    );
  }
}

class _ReadinessCard extends StatelessWidget {
  const _ReadinessCard();

  @override
  Widget build(BuildContext context) {
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Integration readiness',
            style: TextStyle(
              color: AppColors.textPrimary,
              fontSize: 15,
              fontWeight: FontWeight.w700,
              letterSpacing: -0.2,
            ),
          ),
          const SizedBox(height: 4),
          const Text(
            'Required before dispatch can be enabled',
            style: TextStyle(
              color: AppColors.textSecondary,
              fontSize: 11.5,
            ),
          ),
          const SizedBox(height: 16),
          const _ReadinessRow(
            title: 'Municipal approval',
            detail: 'Written agreement with the township authority.',
          ),
          const Divider(height: 20),
          const _ReadinessRow(
            title: 'Verified contacts',
            detail: 'Official service numbers stored server-side.',
          ),
          const Divider(height: 20),
          const _ReadinessRow(
            title: 'Consent and privacy',
            detail: 'Explicit caller consent before sharing location.',
          ),
          const Divider(height: 20),
          const _ReadinessRow(
            title: 'Audit logging',
            detail: 'Every dispatch attempt traceable and reviewable.',
          ),
          const SizedBox(height: 16),
          const InfoBanner(
            message:
                'All readiness items are currently marked pending. Nothing is '
                'operational in this build.',
            tone: BannerTone.warning,
            icon: Icons.pending_actions_outlined,
          ),
        ],
      ),
    );
  }
}

class _ReadinessRow extends StatelessWidget {
  const _ReadinessRow({required this.title, required this.detail});

  final String title;
  final String detail;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 22,
          height: 22,
          decoration: const BoxDecoration(
            color: AppColors.surfaceMuted,
            shape: BoxShape.circle,
          ),
          child: const Icon(
            Icons.schedule_rounded,
            size: 13,
            color: AppColors.textMuted,
          ),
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
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                detail,
                style: const TextStyle(
                  color: AppColors.textSecondary,
                  fontSize: 10.5,
                  height: 1.45,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(width: 8),
        const StatusBadge(
          label: 'Pending',
          tone: StatusTone.warning,
          showDot: false,
        ),
      ],
    );
  }
}
