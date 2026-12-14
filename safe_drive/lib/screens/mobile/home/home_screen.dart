import 'package:material_ui/material_ui.dart';
import 'package:safe_drive/app/app_routes.dart';
import 'package:safe_drive/core/constants/app_colors.dart';
import 'package:safe_drive/core/constants/app_constants.dart';
import 'package:safe_drive/core/constants/clay_style.dart';
import 'package:safe_drive/core/constants/sample_data.dart';
import 'package:safe_drive/core/exceptions/app_exception.dart';
import 'package:safe_drive/core/localization/app_localizations.dart';
import 'package:safe_drive/core/utils/date_time_utils.dart';
import 'package:safe_drive/layouts/mobile_layout.dart';
import 'package:safe_drive/models/road_hazard_model.dart';
import 'package:safe_drive/models/user_model.dart';
import 'package:safe_drive/services/safe_drive_repository.dart';
import 'package:safe_drive/widgets/common/app_button.dart';
import 'package:safe_drive/widgets/common/app_card.dart';
import 'package:safe_drive/widgets/common/info_banner.dart';
import 'package:safe_drive/widgets/common/section_header.dart';
import 'package:safe_drive/widgets/mobile/hazard_list_item.dart';
import 'package:safe_drive/widgets/mobile/quick_action_card.dart';

/// Driver/public-user home dashboard.
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  List<RoadHazardModel> _hazards = SampleData.hazards;
  String? _liveTip;
  bool _isLive = false;

  @override
  void initState() {
    super.initState();
    _loadLiveData();
  }

  Future<void> _loadLiveData() async {
    try {
      final hazards = await SafeDriveRepository.instance.fetchHazards();
      final tips = await SafeDriveRepository.instance.fetchSafetyTips();
      if (!mounted) {
        return;
      }
      setState(() {
        if (hazards.isNotEmpty) {
          _hazards = hazards;
        }
        if (tips.isNotEmpty) {
          _liveTip = tips[DateTime.now().day % tips.length].summary;
        }
        _isLive = true;
      });
    } on AppException {
      // Keep sample data when backend is offline.
    }
  }

  @override
  Widget build(BuildContext context) {
    final user =
        SafeDriveRepository.instance.auth.currentUser ?? SampleData.currentUser;
    final isPublicUser = user.role == UserRole.publicUser;
    final firstName = user.fullName.split(' ').first;
    final tip = _liveTip ??
        SampleData.safetyTips[DateTime.now().day % SampleData.safetyTips.length];
    final nearbyHazards = _hazards.take(2).toList(growable: false);

    return MobileLayout(
      title: AppConstants.appName,
      subtitle: isPublicUser
          ? AppStrings.t(
              'Taungoo • Community road safety',
              'တောင်ငူ • ပြည်သူ့လမ်းဘေးကင်းရေး',
            )
          : AppStrings.t(
              'Taungoo • Smart road safety',
              'တောင်ငူ • ယာဉ်အန္တရာယ်ကင်းရှင်းရေး',
            ),
      selectedIndex: 0,
      actions: [
        IconButton(
          tooltip: 'Emergency',
          onPressed: () {
            Navigator.of(context).pushNamed(AppRoutes.emergency);
          },
          icon: const Icon(
            Icons.emergency_outlined,
            color: AppColors.danger,
            size: 21,
          ),
        ),
      ],
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 28),
        children: [
          _HomeHero(
            greeting: DateTimeUtils.greeting(),
            firstName: firstName,
          ),
          const SizedBox(height: 16),
          InfoBanner(
            title: _isLive
                ? AppStrings.t(
                    'Connected to Safe Drive API',
                    'Safe Drive စနစ်နှင့် ချိတ်ဆက်ပြီးပါပြီ',
                  )
                : AppStrings.t('Preview environment', 'စမ်းသပ်ပတ်ဝန်းကျင်'),
            message: _isLive
                ? AppStrings.t(
                    'Road hazards, announcements and your account are synced '
                    'live with the Safe Drive database.',
                    'လမ်းအန္တရာယ်များ၊ ကြေညာချက်များနှင့် သင့်အကောင့်ကို database နှင့် တိုက်ရိုက်ချိတ်ဆက်ထားပါသည်။',
                  )
                : AppStrings.t(
                    'Live road data is not connected yet. The records below are '
                    'samples for reviewing the Safe Drive interface.',
                    'Live API မချိတ်ရသေးသဖြင့် အောက်ပါအချက်အလက်များမှာ စမ်းသပ်ဒေတာများ ဖြစ်ပါသည်။',
                  ),
            tone: _isLive ? BannerTone.success : BannerTone.info,
            icon: _isLive
                ? Icons.cloud_done_outlined
                : Icons.science_outlined,
          ),
          const SizedBox(height: 22),
          SectionHeader(
            title: AppStrings.t('Quick actions', 'အမြန်လုပ်ဆောင်ချက်များ'),
            subtitle: AppStrings.t(
              'Everything you need for a safer journey',
              'ဘေးကင်းသော ခရီးစဉ်အတွက် လိုအပ်သမျှ',
            ),
          ),
          const SizedBox(height: 12),
          LayoutBuilder(
            builder: (context, constraints) {
              final columns = constraints.maxWidth >= 560 ? 3 : 2;
              const spacing = 12.0;
              final itemWidth =
                  (constraints.maxWidth - spacing * (columns - 1)) / columns;

              final actions = [
                QuickActionCard(
                  icon: Icons.car_crash_outlined,
                  label: AppStrings.t('Report accident', 'မတော်တဆမှု တင်ပြ'),
                  description: AppStrings.t(
                    'Capture collision details',
                    'ယာဉ်တိုက်မှု အသေးစိတ် တင်ပြရန်',
                  ),
                  accentColor: AppColors.danger,
                  onTap: () => Navigator.of(context)
                      .pushNamed(AppRoutes.accidentReport),
                ),
                QuickActionCard(
                  icon: Icons.construction_rounded,
                  label: AppStrings.t('Road hazard', 'လမ်းအန္တရာယ်'),
                  description: AppStrings.t(
                    'Report unsafe road conditions',
                    'လမ်းပျက်စီး/အန္တရာယ် တင်ပြရန်',
                  ),
                  accentColor: AppColors.warning,
                  onTap: () => Navigator.of(context)
                      .pushNamed(AppRoutes.roadHazard),
                ),
                QuickActionCard(
                  icon: Icons.map_outlined,
                  label: AppStrings.t('Safe Map', 'ဘေးကင်းမြေပုံ'),
                  description: AppStrings.t(
                    'View dangerous roads',
                    'အန္တရာယ်ရှိလမ်းများ ကြည့်ရန်',
                  ),
                  accentColor: AppColors.info,
                  onTap: () =>
                      Navigator.of(context).pushNamed(AppRoutes.safeMap),
                ),
                if (!isPublicUser) ...[
                  QuickActionCard(
                    icon: Icons.speed_rounded,
                    label: AppStrings.t('Speed monitor', 'အမြန်နှုန်းတိုင်း'),
                    description: AppStrings.t(
                      'Understand speed awareness',
                      'အမြန်နှုန်းကန့်သတ်ချက် စစ်ရန်',
                    ),
                    accentColor: AppColors.teal,
                    onTap: () => Navigator.of(context)
                        .pushNamed(AppRoutes.speedMonitor),
                  ),
                  QuickActionCard(
                    icon: Icons.route_outlined,
                    label: AppStrings.t('Driving history', 'ခရီးစဉ်မှတ်တမ်း'),
                    description: AppStrings.t(
                      'Review logged trip summaries',
                      'မောင်းနှင်ခဲ့သော ခရီးစဉ်များ',
                    ),
                    accentColor: AppColors.purple,
                    onTap: () => Navigator.of(context)
                        .pushNamed(AppRoutes.drivingHistory),
                  ),
                  QuickActionCard(
                    icon: Icons.verified_outlined,
                    label: AppStrings.t('Safety score', 'ဘေးကင်းရေးရမှတ်'),
                    description: AppStrings.t(
                      'View your driving rating',
                      'သင့်မောင်းနှင်မှု ရမှတ်ကြည့်ရန်',
                    ),
                    accentColor: AppColors.success,
                    onTap: () =>
                        Navigator.of(context).pushNamed(AppRoutes.safetyScore),
                  ),
                ],
                QuickActionCard(
                  icon: Icons.emergency_outlined,
                  label: AppStrings.t('Emergency', 'အရေးပေါ် SOS'),
                  description: AppStrings.t(
                    'Prepare before you need help',
                    'အရေးပေါ် အကူအညီ လမ်းညွှန်',
                  ),
                  accentColor: AppColors.danger,
                  onTap: () =>
                      Navigator.of(context).pushNamed(AppRoutes.emergency),
                ),
                QuickActionCard(
                  icon: Icons.local_hospital_outlined,
                  label: AppStrings.t('Nearby hospitals', 'အနီးဆုံးဆေးရုံ'),
                  description: AppStrings.t(
                    'Taungoo medical directory',
                    'တောင်ငူ ဆေးရုံ/ဆေးခန်းများ',
                  ),
                  accentColor: AppColors.success,
                  onTap: () => Navigator.of(context)
                      .pushNamed(AppRoutes.nearbyHospitals),
                ),
                QuickActionCard(
                  icon: Icons.campaign_outlined,
                  label: AppStrings.t('Announcements', 'ကြေညာချက်များ'),
                  description: AppStrings.t(
                    'Taungoo traffic updates',
                    'ယာဉ်ကြောဆိုင်ရာ သတင်းများ',
                  ),
                  accentColor: AppColors.secondaryDark,
                  onTap: () => Navigator.of(context)
                      .pushNamed(AppRoutes.trafficAnnouncements),
                ),
              ];

              return Wrap(
                spacing: spacing,
                runSpacing: spacing,
                children: [
                  for (final action in actions)
                    SizedBox(
                      width: itemWidth,
                      height: 126,
                      child: action,
                    ),
                ],
              );
            },
          ),
          const SizedBox(height: 24),
          SectionHeader(
            title: AppStrings.t(
              'Road conditions nearby',
              'အနီးနားရှိ လမ်းအခြေအနေများ',
            ),
            subtitle: AppStrings.t(
              'Recent reported hazards',
              'လတ်တလော တင်ပြထားသော လမ်းအန္တရာယ်များ',
            ),
            trailing: TextButton(
              onPressed: () =>
                  Navigator.of(context).pushNamed(AppRoutes.roadHazard),
              child: Text(AppStrings.t('View all', 'အားလုံးကြည့်')),
            ),
          ),
          const SizedBox(height: 10),
          for (var index = 0; index < nearbyHazards.length; index++) ...[
            HazardListItem(hazard: nearbyHazards[index]),
            if (index != nearbyHazards.length - 1)
              const SizedBox(height: 10),
          ],
          const SizedBox(height: 24),
          SectionHeader(
            title: AppStrings.t('Safety reminder', 'ဘေးကင်းရေး သတိပေးချက်'),
            subtitle: AppStrings.t(
              'A small habit can prevent a serious crash',
              'အလေ့အကျင့်ကောင်းတစ်ခုက မတော်တဆမှုကို ကာကွယ်နိုင်သည်',
            ),
            trailing: TextButton(
              onPressed: () =>
                  Navigator.of(context).pushNamed(AppRoutes.safetyTips),
              child: Text(AppStrings.t('View all', 'အားလုံးကြည့်')),
            ),
          ),
          const SizedBox(height: 10),
          AppCard(
            onTap: () =>
                Navigator.of(context).pushNamed(AppRoutes.safetyTips),
            color: AppColors.primary,
            borderColor: AppColors.primary,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 42,
                  height: 42,
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Icon(
                    Icons.lightbulb_outline_rounded,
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
                        'Today\'s tip',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        tip,
                        style: TextStyle(
                          color: Colors.white.withValues(alpha: 0.72),
                          fontSize: 11.5,
                          height: 1.5,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          AppButton(
            label: 'View your profile',
            icon: Icons.person_outline_rounded,
            variant: AppButtonVariant.outline,
            isFullWidth: true,
            onPressed: () =>
                Navigator.of(context).pushNamed(AppRoutes.profile),
          ),
          const SizedBox(height: 20),
          const Text(
            'Safe Drive is being prepared for Taungoo, Bago Region. '
            'Emergency dispatch and live GPS are not enabled in this preview.',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: AppColors.textMuted,
              fontSize: 9.5,
              height: 1.5,
            ),
          ),
        ],
      ),
    );
  }
}

class _HomeHero extends StatelessWidget {
  const _HomeHero({required this.greeting, required this.firstName});

  final String greeting;
  final String firstName;

  @override
  Widget build(BuildContext context) {
    return Container(
      clipBehavior: Clip.antiAlias,
      decoration: ClayStyle.darkSurface(
        radius: AppSpacing.radiusXl,
        depth: 1.05,
      ),
      child: Stack(
        children: [
          Positioned(
            right: -44,
            top: -44,
            child: Container(
              width: 170,
              height: 170,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: AppColors.secondary.withValues(alpha: 0.13),
              ),
            ),
          ),
          Positioned(
            right: 20,
            bottom: 18,
            child: Icon(
              Icons.local_taxi_outlined,
              size: 110,
              color: Colors.white.withValues(alpha: 0.055),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 9,
                        vertical: 5,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.09),
                        borderRadius: BorderRadius.circular(999),
                        border: Border.all(
                          color: Colors.white.withValues(alpha: 0.11),
                        ),
                      ),
                      child: const Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.circle,
                            size: 6,
                            color: AppColors.secondary,
                          ),
                          SizedBox(width: 5),
                          Text(
                            'TAUNGOO PILOT',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 8.5,
                              fontWeight: FontWeight.w800,
                              letterSpacing: 0.8,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const Spacer(),
                    Text(
                      DateTimeUtils.formatDate(DateTime.now()),
                      style: TextStyle(
                        color: Colors.white.withValues(alpha: 0.46),
                        fontSize: 9.5,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 20),
                Text(
                  '$greeting, $firstName',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 24,
                    fontWeight: FontWeight.w800,
                    letterSpacing: -0.7,
                    height: 1.15,
                  ),
                ),
                const SizedBox(height: 7),
                Text(
                  'Stay aware. Report what you see. Help keep Taungoo roads '
                  'safer for everyone.',
                  style: TextStyle(
                    color: Colors.white.withValues(alpha: 0.66),
                    fontSize: 12,
                    height: 1.5,
                  ),
                ),
                const SizedBox(height: 18),
                Row(
                  children: [
                    const Icon(
                      Icons.place_outlined,
                      color: AppColors.secondary,
                      size: 15,
                    ),
                    const SizedBox(width: 5),
                    Flexible(
                      child: Text(
                        AppConstants.serviceArea,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: Colors.white.withValues(alpha: 0.66),
                          fontSize: 10.5,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
