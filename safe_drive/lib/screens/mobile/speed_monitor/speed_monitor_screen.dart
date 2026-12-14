import 'dart:async';
import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';
import 'package:safe_drive/core/constants/app_colors.dart';
import 'package:safe_drive/core/constants/app_constants.dart';
import 'package:safe_drive/core/constants/sample_data.dart';
import 'package:safe_drive/core/localization/app_localizations.dart';
import 'package:safe_drive/layouts/mobile_layout.dart';
import 'package:safe_drive/services/location_service.dart';
import 'package:safe_drive/services/safe_drive_repository.dart';
import 'package:safe_drive/widgets/common/app_button.dart';
import 'package:safe_drive/widgets/common/app_card.dart';
import 'package:safe_drive/widgets/common/info_banner.dart';
import 'package:safe_drive/widgets/common/section_header.dart';
import 'package:safe_drive/widgets/common/status_badge.dart';

/// Live GPS speed-awareness screen powered by `DeviceLocationService`.
class SpeedMonitorScreen extends StatefulWidget {
  const SpeedMonitorScreen({super.key});

  @override
  State<SpeedMonitorScreen> createState() => _SpeedMonitorScreenState();
}

class _SpeedMonitorScreenState extends State<SpeedMonitorScreen> {
  static const int _maxGaugeSpeed = 80;

  StreamSubscription<LocationFix>? _subscription;
  LocationFix? _currentFix;
  bool _isTracking = false;
  bool _isStarting = false;

  @override
  void dispose() {
    _subscription?.cancel();
    super.dispose();
  }

  Future<void> _toggleTracking() async {
    if (_isTracking) {
      await _subscription?.cancel();
      _subscription = null;
      if (mounted) {
        setState(() => _isTracking = false);
      }
      return;
    }

    setState(() => _isStarting = true);
    final location = SafeDriveRepository.instance.location;
    final granted = await location.requestPermission();
    if (!granted) {
      if (mounted) {
        setState(() => _isStarting = false);
        _showUnavailable(context);
      }
      return;
    }

    final initial = await location.currentFix();
    if (!mounted) {
      return;
    }
    setState(() {
      _currentFix = initial ?? _currentFix;
      _isTracking = true;
      _isStarting = false;
    });

    _subscription = location.fixes().listen(
      (fix) {
        if (mounted) {
          setState(() => _currentFix = fix);
        }
      },
      onError: (_) {
        if (mounted) {
          setState(() => _isTracking = false);
        }
      },
    );
  }

  void _showUnavailable(BuildContext context) {
    showDialog<void>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: Text(
            AppStrings.t(
              'Location permission required',
              'တည်နေရာ (GPS) ခွင့်ပြုချက် လိုအပ်ပါသည်',
            ),
          ),
          content: Text(
            AppStrings.t(
              'Please allow location access in your browser or device settings '
              'to measure live speed with GPS.',
              'GPS ဖြင့် အမြန်နှုန်းတိုင်းတာရန် Browser သို့မဟုတ် ဖုန်း Settings တွင် Location ခွင့်ပြုချက် ဖွင့်ပေးပါ။',
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(),
              child: Text(AppStrings.t('Close', 'ပိတ်မည်')),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final speedKph = _currentFix?.speedKph;
    final isOverLimit =
        speedKph != null && speedKph > AppConstants.defaultSpeedLimitKph;

    return MobileLayout(
      title: AppStrings.t('Speed Monitor', 'အမြန်နှုန်းတိုင်း'),
      subtitle: _isTracking
          ? AppStrings.t('Live GPS active', 'GPS တိုက်ရိုက်ချိတ်ဆက်ထားသည်')
          : AppStrings.t(
              'Tap Start GPS to measure speed',
              'အမြန်နှုန်းတိုင်းရန် GPS ဖွင့်ပါ',
            ),
      showBackButton: true,
      showNotificationAction: false,
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 28),
        children: [
          InfoBanner(
            title: _isTracking
                ? AppStrings.t('Live GPS connected', 'GPS ချိတ်ဆက်ပြီး')
                : AppStrings.t('Device GPS ready', 'Device GPS အသင့်ရှိသည်'),
            message: _currentFix != null
                ? AppStrings.t(
                    'Current location: ${_currentFix!.displayLocation}',
                    'လက်ရှိတည်နေရာ: ${_currentFix!.displayLocation}',
                  )
                : AppStrings.t(
                    'Tap "Start live GPS" below to read real-time speed and '
                    'coordinates from your device.',
                    'သင့်ဖုန်း/Browser GPS မှ အမြန်နှုန်းတိုင်းရန် အောက်ပါခလုတ်ကို နှိပ်ပါ။',
                  ),
            tone: isOverLimit
                ? BannerTone.danger
                : _isTracking
                    ? BannerTone.success
                    : BannerTone.info,
            icon: Icons.speed_rounded,
          ),
          const SizedBox(height: 14),
          AppButton(
            label: _isTracking
                ? AppStrings.t('Stop live GPS', 'GPS ရပ်မည်')
                : AppStrings.t('Start live GPS', 'GPS စတင်ဖွင့်မည်'),
            icon: _isTracking
                ? Icons.stop_circle_outlined
                : Icons.my_location_rounded,
            variant:
                _isTracking ? AppButtonVariant.danger : AppButtonVariant.primary,
            isFullWidth: true,
            isLoading: _isStarting,
            onPressed: _toggleTracking,
          ),
          const SizedBox(height: 18),
          AppCard(
            padding: const EdgeInsets.fromLTRB(16, 20, 16, 16),
            child: Column(
              children: [
                Row(
                  children: [
                    const Expanded(
                      child: Text(
                        'Live speed',
                        style: TextStyle(
                          color: AppColors.textPrimary,
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 9,
                        vertical: 5,
                      ),
                      decoration: BoxDecoration(
                        color: _isTracking
                            ? AppColors.successSoft
                            : AppColors.warningSoft,
                        borderRadius: BorderRadius.circular(999),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.my_location_rounded,
                            size: 11,
                            color: _isTracking
                                ? AppColors.success
                                : AppColors.warning,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            _isTracking ? 'GPS active' : 'GPS idle',
                            style: TextStyle(
                              color: _isTracking
                                  ? AppColors.success
                                  : AppColors.warning,
                              fontSize: 9.5,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                SizedBox(
                  width: 250,
                  height: 250,
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      CustomPaint(
                        size: const Size.square(250),
                        painter: _SpeedGaugePainter(
                          maxSpeed: _maxGaugeSpeed.toDouble(),
                          limitSpeed:
                              AppConstants.defaultSpeedLimitKph.toDouble(),
                        ),
                      ),
                      Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            speedKph == null ? '—' : speedKph.toStringAsFixed(0),
                            style: TextStyle(
                              color: isOverLimit
                                  ? AppColors.danger
                                  : AppColors.textPrimary,
                              fontSize: 48,
                              fontWeight: FontWeight.w800,
                              height: 1,
                              letterSpacing: -1.5,
                            ),
                          ),
                          const SizedBox(height: 3),
                          const Text(
                            'km/h',
                            style: TextStyle(
                              color: AppColors.textSecondary,
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          const SizedBox(height: 10),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: isOverLimit
                                  ? AppColors.dangerSoft
                                  : _isTracking
                                      ? AppColors.successSoft
                                      : AppColors.surfaceMuted,
                              borderRadius: BorderRadius.circular(999),
                              border: Border.all(color: AppColors.border),
                            ),
                            child: Text(
                              isOverLimit
                                  ? 'Over speed limit!'
                                  : _isTracking
                                      ? 'Within safe limit'
                                      : 'Tap Start live GPS',
                              style: TextStyle(
                                color: isOverLimit
                                    ? AppColors.danger
                                    : _isTracking
                                        ? AppColors.success
                                        : AppColors.textMuted,
                                fontSize: 9.5,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 10,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.surfaceMuted,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: AppColors.border),
                  ),
                  child: Row(
                    children: [
                      Container(
                        width: 26,
                        height: 26,
                        decoration: BoxDecoration(
                          color: AppColors.dangerSoft,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: const Icon(
                          Icons.speed_rounded,
                          size: 14,
                          color: AppColors.danger,
                        ),
                      ),
                      const SizedBox(width: 9),
                      Expanded(
                        child: Text(
                          'Configured Taungoo pilot limit: '
                          '${AppConstants.defaultSpeedLimitKph} km/h',
                          style: const TextStyle(
                            color: AppColors.textSecondary,
                            fontSize: 10.5,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 14),
                AppButton(
                  label: 'Start monitoring',
                  icon: Icons.play_arrow_rounded,
                  isFullWidth: true,
                  onPressed: () => _showUnavailable(context),
                ),
              ],
            ),
          ),
          const SizedBox(height: 22),
          const SectionHeader(
            title: 'Integration status',
            subtitle: 'Prepared for the future mobile data pipeline',
          ),
          const SizedBox(height: 10),
          AppCard(
            padding: const EdgeInsets.all(6),
            child: Column(
              children: [
                _IntegrationRow(
                  icon: Icons.my_location_outlined,
                  title: 'Location service',
                  description: 'No GPS provider is enabled',
                  statusLabel: 'Pending',
                  statusTone: StatusTone.warning,
                ),
                const Divider(height: 1, indent: 54),
                const _IntegrationRow(
                  icon: Icons.speed_outlined,
                  title: 'Speed analysis',
                  description: 'Requires live location fixes',
                  statusLabel: 'Pending',
                  statusTone: StatusTone.warning,
                ),
                const Divider(height: 1, indent: 54),
                const _IntegrationRow(
                  icon: Icons.record_voice_over_outlined,
                  title: 'Voice safety alerts',
                  description: 'Planned after field testing',
                  statusLabel: 'Planned',
                  statusTone: StatusTone.info,
                ),
              ],
            ),
          ),
          const SizedBox(height: 22),
          const SectionHeader(
            title: 'How it will work',
            subtitle: 'Designed around explicit user permission',
          ),
          const SizedBox(height: 10),
          const AppCard(
            child: Column(
              children: [
                _StepRow(
                  number: '01',
                  title: 'Grant permission',
                  description:
                      'The driver explicitly approves access to device '
                      'location.',
                ),
                SizedBox(height: 14),
                _StepRow(
                  number: '02',
                  title: 'Read approved data',
                  description:
                      'The mobile client receives location and speed fixes '
                      'through LocationService.',
                ),
                SizedBox(height: 14),
                _StepRow(
                  number: '03',
                  title: 'Offer a safety prompt',
                  description:
                      'A non-punitive alert can help the driver slow down. '
                      'No automated enforcement is planned.',
                ),
              ],
            ),
          ),
          const SizedBox(height: 22),
          const SectionHeader(
            title: 'Safe driving reminders',
            subtitle: 'Works with or without technology',
          ),
          const SizedBox(height: 10),
          AppCard(
            child: Column(
              children: [
                for (var index = 0;
                    index < 3 && index < SampleData.safetyTips.length;
                    index++) ...[
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Icon(
                        Icons.check_circle_outline_rounded,
                        color: AppColors.success,
                        size: 17,
                      ),
                      const SizedBox(width: 9),
                      Expanded(
                        child: Text(
                          SampleData.safetyTips[index],
                          style: const TextStyle(
                            color: AppColors.textSecondary,
                            fontSize: 12,
                            height: 1.5,
                          ),
                        ),
                      ),
                    ],
                  ),
                  if (index != 2) const SizedBox(height: 12),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _IntegrationRow extends StatelessWidget {
  const _IntegrationRow({
    required this.icon,
    required this.title,
    required this.description,
    required this.statusLabel,
    required this.statusTone,
  });

  final IconData icon;
  final String title;
  final String description;
  final String statusLabel;
  final StatusTone statusTone;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(10),
      child: Row(
        children: [
          Container(
            width: 34,
            height: 34,
            decoration: BoxDecoration(
              color: AppColors.surfaceMuted,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, size: 17, color: AppColors.textSecondary),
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
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: AppColors.textMuted,
                    fontSize: 10,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          StatusBadge(
            label: statusLabel,
            tone: statusTone,
            showDot: false,
          ),
        ],
      ),
    );
  }
}

class _StepRow extends StatelessWidget {
  const _StepRow({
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
          width: 30,
          height: 30,
          decoration: const BoxDecoration(
            color: AppColors.secondarySoft,
            shape: BoxShape.circle,
          ),
          child: Center(
            child: Text(
              number,
              style: const TextStyle(
                color: AppColors.secondaryDark,
                fontSize: 9.5,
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

class _SpeedGaugePainter extends CustomPainter {
  const _SpeedGaugePainter({
    required this.maxSpeed,
    required this.limitSpeed,
  });

  final double maxSpeed;
  final double limitSpeed;

  @override
  void paint(Canvas canvas, Size size) {
    const startAngle = math.pi * 0.75;
    const sweepAngle = math.pi * 1.5;
    final center = Offset(size.width / 2, size.height / 2 + 6);
    final radius = math.min(size.width, size.height) / 2 - 26;
    final rect = Rect.fromCircle(center: center, radius: radius);

    final track = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 14
      ..strokeCap = StrokeCap.round
      ..color = AppColors.surfaceMuted;
    canvas.drawArc(rect, startAngle, sweepAngle, false, track);

    final innerTrack = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1
      ..color = AppColors.border;
    canvas.drawCircle(center, radius - 15, innerTrack);

    for (var speed = 0; speed <= maxSpeed; speed += 10) {
      final fraction = speed / maxSpeed;
      final angle = startAngle + sweepAngle * fraction;
      final isMajor = speed % 20 == 0;
      final outer = radius + (isMajor ? 4 : 0);
      final start = Offset(
        center.dx + math.cos(angle) * (outer - (isMajor ? 14 : 8)),
        center.dy + math.sin(angle) * (outer - (isMajor ? 14 : 8)),
      );
      final end = Offset(
        center.dx + math.cos(angle) * outer,
        center.dy + math.sin(angle) * outer,
      );
      final tickPaint = Paint()
        ..color = isMajor ? AppColors.textSecondary : AppColors.border
        ..strokeWidth = isMajor ? 1.4 : 1
        ..strokeCap = StrokeCap.round;
      canvas.drawLine(start, end, tickPaint);

      if (speed == 0 || speed == 20 || speed == 40 || speed == 60 || speed == 80) {
        _paintLabel(
          canvas,
          '$speed',
          center,
          angle,
          radius - 31,
          speed == limitSpeed.toInt(),
        );
      }
    }

    final limitFraction = limitSpeed / maxSpeed;
    final limitAngle = startAngle + sweepAngle * limitFraction;
    final limitInner = Offset(
      center.dx + math.cos(limitAngle) * (radius - 9),
      center.dy + math.sin(limitAngle) * (radius - 9),
    );
    final limitOuter = Offset(
      center.dx + math.cos(limitAngle) * (radius + 9),
      center.dy + math.sin(limitAngle) * (radius + 9),
    );
    canvas.drawLine(
      limitInner,
      limitOuter,
      Paint()
        ..color = AppColors.danger
        ..strokeWidth = 2.5
        ..strokeCap = StrokeCap.round,
    );
  }

  void _paintLabel(
    Canvas canvas,
    String text,
    Offset center,
    double angle,
    double distance,
    bool highlighted,
  ) {
    final textPainter = TextPainter(
      text: TextSpan(
        text: text,
        style: TextStyle(
          color: highlighted ? AppColors.danger : AppColors.textMuted,
          fontSize: 9,
          fontWeight: highlighted ? FontWeight.w800 : FontWeight.w600,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    final position = Offset(
      center.dx + math.cos(angle) * distance - textPainter.width / 2,
      center.dy + math.sin(angle) * distance - textPainter.height / 2,
    );
    textPainter.paint(canvas, position);
  }

  @override
  bool shouldRepaint(covariant _SpeedGaugePainter oldDelegate) {
    return oldDelegate.maxSpeed != maxSpeed ||
        oldDelegate.limitSpeed != limitSpeed;
  }
}
