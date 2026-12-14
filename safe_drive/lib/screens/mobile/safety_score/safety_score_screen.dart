import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';
import 'package:safe_drive/core/constants/app_colors.dart';
import 'package:safe_drive/core/constants/app_constants.dart';
import 'package:safe_drive/core/constants/clay_style.dart';
import 'package:safe_drive/core/exceptions/app_exception.dart';
import 'package:safe_drive/core/localization/app_localizations.dart';
import 'package:safe_drive/layouts/mobile_layout.dart';
import 'package:safe_drive/services/safe_drive_repository.dart';
import 'package:safe_drive/widgets/common/app_card.dart';
import 'package:safe_drive/widgets/common/info_banner.dart';
import 'package:safe_drive/widgets/common/section_header.dart';
import 'package:safe_drive/widgets/common/status_badge.dart';

/// Driver safety score breakdown computed from live logged trips when online.
class SafetyScoreScreen extends StatefulWidget {
  const SafetyScoreScreen({super.key});

  @override
  State<SafetyScoreScreen> createState() => _SafetyScoreScreenState();
}

class _SafetyScoreScreenState extends State<SafetyScoreScreen> {
  List<DrivingTripRecord> _trips = [
    DrivingTripRecord(
      id: 'TRP-S1',
      routeName: 'Bago Road • Town loop',
      distanceKm: 8.4,
      durationMinutes: 22,
      safetyNotes: 1,
      completedAt: DateTime(2026, 12, 13),
    ),
    DrivingTripRecord(
      id: 'TRP-S2',
      routeName: 'Taungoo → Yedashe',
      distanceKm: 24.1,
      durationMinutes: 38,
      safetyNotes: 0,
      completedAt: DateTime(2026, 12, 11),
    ),
    DrivingTripRecord(
      id: 'TRP-S3',
      routeName: 'Kandawgyi Road',
      distanceKm: 5.2,
      durationMinutes: 15,
      safetyNotes: 0,
      completedAt: DateTime(2026, 12, 9),
    ),
  ];
  bool _isLive = false;

  @override
  void initState() {
    super.initState();
    _loadTrips();
  }

  Future<void> _loadTrips() async {
    try {
      final live = await SafeDriveRepository.instance.fetchMyTrips();
      if (!mounted) {
        return;
      }
      setState(() {
        if (live.isNotEmpty) {
          _trips = live;
        }
        _isLive = true;
      });
    } on AppException {
      // Keep sample trips when offline.
    }
  }

  int get _safetyScore {
    if (_trips.isEmpty) {
      return 88;
    }
    final totalNotes = _trips.fold<int>(0, (sum, t) => sum + t.safetyNotes);
    final penalty = totalNotes * 4;
    final consistencyBonus = math.min(6, _trips.length * 2);
    return (92 + consistencyBonus - penalty).clamp(45, 100);
  }

  String get _gradeLabel {
    final score = _safetyScore;
    if (score >= 90) return 'Excellent driver';
    if (score >= 80) return 'Safe & steady';
    if (score >= 65) return 'Needs attention';
    return 'High risk';
  }

  StatusTone get _gradeTone {
    final score = _safetyScore;
    if (score >= 85) return StatusTone.success;
    if (score >= 70) return StatusTone.info;
    return StatusTone.warning;
  }

  @override
  Widget build(BuildContext context) {
    final score = _safetyScore;
    final totalKm = _trips.fold<double>(0, (sum, t) => sum + t.distanceKm);
    final cleanTrips = _trips.where((t) => t.safetyNotes == 0).length;
    final cleanRate = _trips.isEmpty
        ? 100
        : ((cleanTrips / _trips.length) * 100).round();

    return MobileLayout(
      title: AppStrings.t('Safety Score', 'ဘေးကင်းရေးရမှတ်'),
      subtitle: _isLive
          ? AppStrings.t(
              'Calculated from database trips',
              'Database ခရီးစဉ်များမှ တွက်ချက်ထားသည်',
            )
          : AppStrings.t('Driver rating', 'ယာဉ်မောင်း အဆင့်သတ်မှတ်ချက်'),
      showBackButton: true,
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 28),
        children: [
          Container(
            padding: const EdgeInsets.all(22),
            decoration: ClayStyle.darkSurface(
              radius: AppSpacing.radiusXl,
              depth: 1.05,
            ),
            child: Row(
              children: [
                SizedBox(
                  width: 112,
                  height: 112,
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      CustomPaint(
                        size: const Size.square(112),
                        painter: _ScoreRingPainter(progress: score / 100),
                      ),
                      Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            '$score',
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 30,
                              fontWeight: FontWeight.w900,
                              height: 1.0,
                            ),
                          ),
                          Text(
                            '/ 100',
                            style: TextStyle(
                              color: Colors.white.withValues(alpha: 0.6),
                              fontSize: 11,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 18),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      StatusBadge(
                        label: _gradeLabel,
                        tone: _gradeTone,
                      ),
                      const SizedBox(height: 10),
                      const Text(
                        'Your Taungoo driving rating',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 16.5,
                          fontWeight: FontWeight.w800,
                          height: 1.25,
                        ),
                      ),
                      const SizedBox(height: 5),
                      Text(
                        'Based on ${_trips.length} logged trips '
                        '(${totalKm.toStringAsFixed(1)} km total).',
                        style: TextStyle(
                          color: Colors.white.withValues(alpha: 0.72),
                          fontSize: 12,
                          height: 1.4,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          InfoBanner(
            title: _isLive ? 'Synced with database' : 'Preview score',
            message: _isLive
                ? 'Your safety score updates automatically as you log trips in '
                    'Driving History.'
                : 'Sign in while SafeDrive.Api is running to compute your score '
                    'from your live driving history.',
            tone: _isLive ? BannerTone.success : BannerTone.info,
            icon: _isLive ? Icons.cloud_done_outlined : Icons.verified_outlined,
          ),
          const SizedBox(height: 20),
          SectionHeader(
            title: AppStrings.t('Score breakdown', 'ရမှတ် အသေးစိတ်'),
            subtitle: AppStrings.t(
              'Key habits that shape your rating',
              'သင့်ရမှတ်ကို ဆုံးဖြတ်သော အဓိကအချက်များ',
            ),
          ),
          const SizedBox(height: 12),
          _MetricCard(
            icon: Icons.verified_user_outlined,
            color: AppColors.success,
            title: 'Clean-trip rate',
            subtitle: '$cleanTrips of ${_trips.length} trips with zero notes',
            value: '$cleanRate%',
          ),
          const SizedBox(height: 10),
          _MetricCard(
            icon: Icons.route_outlined,
            color: AppColors.info,
            title: 'Logged distance',
            subtitle: 'Consistent trip tracking across Taungoo',
            value: '${totalKm.toStringAsFixed(1)} km',
          ),
          const SizedBox(height: 10),
          _MetricCard(
            icon: Icons.speed_rounded,
            color: AppColors.teal,
            title: 'Speed discipline',
            subtitle: 'Adherence to 40 km/h urban speed zone',
            value: score >= 85 ? 'High' : 'Moderate',
          ),
          const SizedBox(height: 22),
          const SectionHeader(
            title: 'How to improve your score',
            subtitle: 'Simple daily habits',
          ),
          const SizedBox(height: 10),
          AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: const [
                _AdviceRow(
                  text: 'Keep speed under 40 km/h on Bago Road & near markets.',
                ),
                SizedBox(height: 10),
                _AdviceRow(
                  text: 'Log your completed drives regularly in Driving History.',
                ),
                SizedBox(height: 10),
                _AdviceRow(
                  text: 'Report road hazards early to protect nearby drivers.',
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ScoreRingPainter extends CustomPainter {
  const _ScoreRingPainter({required this.progress});

  final double progress;

  @override
  void paint(Canvas canvas, Size size) {
    final center = size.center(Offset.zero);
    final radius = (size.width / 2) - 8;

    final trackPaint = Paint()
      ..color = Colors.white.withValues(alpha: 0.14)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 10
      ..strokeCap = StrokeCap.round;

    final activePaint = Paint()
      ..shader = const SweepGradient(
        startAngle: -math.pi / 2,
        endAngle: math.pi * 1.5,
        colors: [AppColors.secondary, AppColors.success, AppColors.secondary],
      ).createShader(Rect.fromCircle(center: center, radius: radius))
      ..style = PaintingStyle.stroke
      ..strokeWidth = 10
      ..strokeCap = StrokeCap.round;

    canvas.drawCircle(center, radius, trackPaint);
    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      -math.pi / 2,
      math.pi * 2 * progress.clamp(0.0, 1.0),
      false,
      activePaint,
    );
  }

  @override
  bool shouldRepaint(covariant _ScoreRingPainter oldDelegate) =>
      oldDelegate.progress != progress;
}

class _MetricCard extends StatelessWidget {
  const _MetricCard({
    required this.icon,
    required this.color,
    required this.title,
    required this.subtitle,
    required this.value,
  });

  final IconData icon;
  final Color color;
  final String title;
  final String subtitle;
  final String value;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      padding: const EdgeInsets.all(14),
      child: Row(
        children: [
          Container(
            width: 42,
            height: 42,
            decoration: ClayStyle.iconWell(accentColor: color, radius: 14),
            child: Icon(icon, color: color, size: 20),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    color: AppColors.textPrimary,
                    fontSize: 13.5,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  subtitle,
                  style: const TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: 11.5,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Text(
            value,
            style: TextStyle(
              color: color,
              fontSize: 16,
              fontWeight: FontWeight.w800,
            ),
          ),
        ],
      ),
    );
  }
}

class _AdviceRow extends StatelessWidget {
  const _AdviceRow({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Icon(
          Icons.check_circle_rounded,
          size: 17,
          color: AppColors.success,
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Text(
            text,
            style: const TextStyle(
              color: AppColors.textPrimary,
              fontSize: 12.5,
              height: 1.45,
            ),
          ),
        ),
      ],
    );
  }
}
