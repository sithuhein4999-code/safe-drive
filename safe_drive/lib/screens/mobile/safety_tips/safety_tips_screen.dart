import 'package:material_ui/material_ui.dart';
import 'package:safe_drive/core/constants/app_colors.dart';
import 'package:safe_drive/core/constants/app_constants.dart';
import 'package:safe_drive/core/constants/clay_style.dart';
import 'package:safe_drive/core/constants/sample_data.dart';
import 'package:safe_drive/core/exceptions/app_exception.dart';
import 'package:safe_drive/core/localization/app_localizations.dart';
import 'package:safe_drive/layouts/mobile_layout.dart';
import 'package:safe_drive/services/safe_drive_repository.dart';
import 'package:safe_drive/widgets/common/app_button.dart';
import 'package:safe_drive/widgets/common/app_card.dart';
import 'package:safe_drive/widgets/common/section_header.dart';
import 'package:safe_drive/widgets/common/status_badge.dart';

/// Categorized road-safety tips for Taungoo drivers and public users.
class SafetyTipsScreen extends StatefulWidget {
  const SafetyTipsScreen({super.key});

  @override
  State<SafetyTipsScreen> createState() => _SafetyTipsScreenState();
}

class _SafetyTipsScreenState extends State<SafetyTipsScreen> {
  String _selectedCategory = 'All';
  List<SafetyTipRecord> _guides = SampleData.safetyTipGuides;

  @override
  void initState() {
    super.initState();
    _loadLiveTips();
  }

  Future<void> _loadLiveTips() async {
    try {
      final live = await SafeDriveRepository.instance.fetchSafetyTips();
      if (!mounted || live.isEmpty) {
        return;
      }
      setState(() => _guides = live);
    } on AppException {
      // Keep sample tips when backend is offline.
    }
  }

  static const List<String> _categories = [
    'All',
    'City Driving',
    'Monsoon & Rain',
    'Night Safety',
    'Motorcycles',
    'Emergency',
  ];

  List<SafetyTipRecord> get _filteredTips {
    if (_selectedCategory == 'All') {
      return _guides;
    }
    return _guides
        .where((tip) => tip.category == _selectedCategory)
        .toList(growable: false);
  }

  IconData _iconForCategory(String category) {
    return switch (category) {
      'City Driving' => Icons.directions_car_outlined,
      'Monsoon & Rain' => Icons.water_drop_outlined,
      'Night Safety' => Icons.nightlight_outlined,
      'Motorcycles' => Icons.two_wheeler_outlined,
      'Emergency' => Icons.health_and_safety_outlined,
      _ => Icons.lightbulb_outline_rounded,
    };
  }

  Color _colorForCategory(String category) {
    return switch (category) {
      'City Driving' => AppColors.info,
      'Monsoon & Rain' => AppColors.teal,
      'Night Safety' => AppColors.purple,
      'Motorcycles' => AppColors.warning,
      'Emergency' => AppColors.danger,
      _ => AppColors.primary,
    };
  }

  StatusTone _toneForCategory(String category) {
    return switch (category) {
      'City Driving' => StatusTone.info,
      'Monsoon & Rain' => StatusTone.success,
      'Night Safety' => StatusTone.neutral,
      'Motorcycles' => StatusTone.warning,
      'Emergency' => StatusTone.danger,
      _ => StatusTone.info,
    };
  }

  void _showTipDetails(SafetyTipRecord tip) {
    final accent = _colorForCategory(tip.category);

    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (sheetContext) {
        return Container(
          decoration: const BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
          ),
          padding: EdgeInsets.only(
            left: AppSpacing.lg,
            right: AppSpacing.lg,
            top: AppSpacing.sm,
            bottom:
                MediaQuery.viewInsetsOf(sheetContext).bottom + AppSpacing.lg,
          ),
          child: SafeArea(
            top: false,
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Center(
                    child: Container(
                      width: 40,
                      height: 4,
                      decoration: BoxDecoration(
                        color: AppColors.border,
                        borderRadius: BorderRadius.circular(999),
                      ),
                    ),
                  ),
                  const SizedBox(height: 18),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        width: 46,
                        height: 46,
                        decoration: ClayStyle.iconWell(
                          accentColor: accent,
                          radius: 15,
                        ),
                        child: Icon(
                          _iconForCategory(tip.category),
                          color: accent,
                          size: 22,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            StatusBadge(
                              label: tip.category,
                              tone: _toneForCategory(tip.category),
                              showDot: false,
                            ),
                            const SizedBox(height: 6),
                            Text(
                              tip.title,
                              style: const TextStyle(
                                color: AppColors.textPrimary,
                                fontSize: 17,
                                fontWeight: FontWeight.w800,
                                height: 1.25,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  Text(
                    tip.summary,
                    style: const TextStyle(
                      color: AppColors.textSecondary,
                      fontSize: 13.5,
                      height: 1.55,
                    ),
                  ),
                  const SizedBox(height: 18),
                  const Text(
                    'KEY SAFETY CHECKLIST',
                    style: TextStyle(
                      color: AppColors.textMuted,
                      fontSize: 10.5,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 0.8,
                    ),
                  ),
                  const SizedBox(height: 10),
                  for (final step in tip.checklist) ...[
                    Container(
                      margin: const EdgeInsets.only(bottom: 8),
                      padding: const EdgeInsets.all(12),
                      decoration: ClayStyle.recessed(radius: 14),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Icon(
                            Icons.check_circle_rounded,
                            size: 18,
                            color: accent,
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              step,
                              style: const TextStyle(
                                color: AppColors.textPrimary,
                                fontSize: 13,
                                height: 1.45,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                  const SizedBox(height: 12),
                  AppButton(
                    label: 'Got it',
                    isFullWidth: true,
                    onPressed: () => Navigator.of(sheetContext).pop(),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final tips = _filteredTips;

    return MobileLayout(
      title: AppStrings.t('Road Safety Tips', 'လမ်းဘေးကင်းရေး လမ်းညွှန်'),
      subtitle: AppStrings.t(
        'Taungoo safe driving guide',
        'တောင်ငူ ဘေးကင်းစွာ မောင်းနှင်နည်း',
      ),
      showBackButton: true,
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 28),
        children: [
          Container(
            padding: const EdgeInsets.all(20),
            decoration: ClayStyle.darkSurface(
              radius: AppSpacing.radiusXl,
              depth: 1.0,
            ),
            child: Row(
              children: [
                Container(
                  width: 52,
                  height: 52,
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.14),
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(
                      color: Colors.white.withValues(alpha: 0.24),
                    ),
                  ),
                  child: const Icon(
                    Icons.lightbulb_rounded,
                    color: AppColors.secondary,
                    size: 26,
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        AppStrings.t(
                          'Drive smarter in Taungoo',
                          'တောင်ငူတွင် ဘေးကင်းစွာ မောင်းနှင်ပါ',
                        ),
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 17,
                          fontWeight: FontWeight.w800,
                          letterSpacing: -0.3,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '${SampleData.safetyTipGuides.length} practical guides '
                        'for city junctions, monsoon roads and night travel.',
                        style: TextStyle(
                          color: Colors.white.withValues(alpha: 0.72),
                          fontSize: 12,
                          height: 1.45,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 18),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                for (var index = 0; index < _categories.length; index++) ...[
                  if (index > 0) const SizedBox(width: 8),
                  ChoiceChip(
                    label: Text(_categories[index]),
                    selected: _selectedCategory == _categories[index],
                    showCheckmark: false,
                    onSelected: (_) {
                      setState(() => _selectedCategory = _categories[index]);
                    },
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(height: 18),
          SectionHeader(
            title: _selectedCategory == 'All'
                ? 'All safety guides'
                : _selectedCategory,
            subtitle: '${tips.length} practical recommendations',
          ),
          const SizedBox(height: 12),
          for (var index = 0; index < tips.length; index++) ...[
            _TipCard(
              tip: tips[index],
              icon: _iconForCategory(tips[index].category),
              accentColor: _colorForCategory(tips[index].category),
              tone: _toneForCategory(tips[index].category),
              onTap: () => _showTipDetails(tips[index]),
            ),
            if (index != tips.length - 1) const SizedBox(height: 12),
          ],
        ],
      ),
    );
  }
}

class _TipCard extends StatelessWidget {
  const _TipCard({
    required this.tip,
    required this.icon,
    required this.accentColor,
    required this.tone,
    required this.onTap,
  });

  final SafetyTipRecord tip;
  final IconData icon;
  final Color accentColor;
  final StatusTone tone;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      onTap: onTap,
      padding: const EdgeInsets.all(16),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: ClayStyle.iconWell(accentColor: accentColor, radius: 14),
            child: Icon(icon, color: accentColor, size: 21),
          ),
          const SizedBox(width: 13),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    StatusBadge(
                      label: tip.category,
                      tone: tone,
                      showDot: false,
                    ),
                    const Spacer(),
                    const Icon(
                      Icons.chevron_right_rounded,
                      size: 18,
                      color: AppColors.textMuted,
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  tip.title,
                  style: const TextStyle(
                    color: AppColors.textPrimary,
                    fontSize: 14.5,
                    fontWeight: FontWeight.w800,
                    height: 1.3,
                  ),
                ),
                const SizedBox(height: 5),
                Text(
                  tip.summary,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: 12.5,
                    height: 1.45,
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
