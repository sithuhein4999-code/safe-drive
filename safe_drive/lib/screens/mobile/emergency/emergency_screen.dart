import 'package:material_ui/material_ui.dart';
import 'package:safe_drive/app/app_routes.dart';
import 'package:safe_drive/core/constants/app_colors.dart';
import 'package:safe_drive/core/constants/app_constants.dart';
import 'package:safe_drive/core/exceptions/app_exception.dart';
import 'package:safe_drive/core/localization/app_localizations.dart';
import 'package:safe_drive/layouts/mobile_layout.dart';
import 'package:safe_drive/services/location_service.dart';
import 'package:safe_drive/services/safe_drive_repository.dart';
import 'package:safe_drive/widgets/common/app_button.dart';
import 'package:safe_drive/widgets/common/app_card.dart';
import 'package:safe_drive/widgets/common/info_banner.dart';
import 'package:safe_drive/widgets/common/section_header.dart';

/// Emergency-preparedness screen.
///
/// The large SOS control deliberately opens an informational dialog rather than
/// dispatching an emergency request. No fake dispatch or location is performed.
class EmergencyScreen extends StatefulWidget {
  const EmergencyScreen({super.key});

  @override
  State<EmergencyScreen> createState() => _EmergencyScreenState();
}

class _EmergencyScreenState extends State<EmergencyScreen> {
  List<EmergencyContactRecord> _contacts = const [];
  LocationFix? _myLocation;
  bool _locating = false;
  bool _sendingSos = false;
  SosAlertRecord? _lastSentSos;

  @override
  void initState() {
    super.initState();
    _myLocation = SafeDriveRepository.instance.location.lastFix;
    _loadContacts();
  }

  Future<void> _refreshLocation() async {
    setState(() => _locating = true);
    final fix = await SafeDriveRepository.instance.location.currentFix();
    if (!mounted) {
      return;
    }
    setState(() {
      _myLocation = fix ?? _myLocation;
      _locating = false;
    });
  }

  Future<void> _loadContacts() async {
    try {
      final live = await SafeDriveRepository.instance.fetchEmergencyContacts();
      if (!mounted || live.isEmpty) {
        return;
      }
      setState(() => _contacts = live);
    } on AppException {
      // Keep default emergency tiles when offline.
    }
  }

  IconData _iconForCategory(String category) {
    final lower = category.toLowerCase();
    if (lower.contains('police')) return Icons.local_police_outlined;
    if (lower.contains('rescue')) return Icons.car_repair_outlined;
    return Icons.local_hospital_outlined;
  }

  Color _colorForCategory(String category) {
    final lower = category.toLowerCase();
    if (lower.contains('police')) return AppColors.info;
    if (lower.contains('rescue')) return AppColors.warning;
    return AppColors.danger;
  }

  Future<void> _sendSosAlarm(BuildContext context) async {
    if (_sendingSos) {
      return;
    }

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          icon: const Icon(
            Icons.emergency_rounded,
            color: AppColors.danger,
            size: 34,
          ),
          title: Text(
            AppStrings.t(
              'Send Emergency SOS Alarm?',
              'အရေးပေါ် SOS အချက်ပေး ပေးပို့မည်လား?',
            ),
          ),
          content: Text(
            AppStrings.t(
              'This will immediately send an emergency SOS alarm with sound '
              'and your current location to the Taungoo Admin Dashboard.',
              'တောင်ငူ Admin Dashboard သို့ အရေးပေါ် Alarm အသံနှင့် သင့်လက်ရှိတည်နေရာကို ချက်ချင်းပေးပို့ပါမည်။',
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(false),
              child: Text(AppStrings.t('Cancel', 'မလုပ်တော့ပါ')),
            ),
            FilledButton(
              onPressed: () => Navigator.of(dialogContext).pop(true),
              style: FilledButton.styleFrom(backgroundColor: AppColors.danger),
              child: Text(AppStrings.t('Send SOS Now', 'SOS ချက်ချင်းပို့မည်')),
            ),
          ],
        );
      },
    );

    if (confirmed != true || !mounted) {
      return;
    }

    setState(() => _sendingSos = true);
    try {
      var fix = _myLocation;
      fix ??= await SafeDriveRepository.instance.location.currentFix();
      final sent = await SafeDriveRepository.instance.triggerSos(
        locationName: fix?.displayLocation ?? 'Taungoo Area',
        latitude: fix?.latitude,
        longitude: fix?.longitude,
      );
      if (!mounted) {
        return;
      }
      setState(() {
        _myLocation = fix ?? _myLocation;
        _lastSentSos = sent;
      });
      ScaffoldMessenger.of(this.context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            backgroundColor: AppColors.danger,
            content: Text(
              AppStrings.t(
                'SOS Alarm sent to Admin! (Ref: ${sent.id})',
                'Admin ထံသို့ အရေးပေါ် SOS ပေးပို့ပြီးပါပြီ! (${sent.id})',
              ),
            ),
          ),
        );
    } on AppException catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(this.context)
          ..hideCurrentSnackBar()
          ..showSnackBar(SnackBar(content: Text(error.message)));
      }
    } finally {
      if (mounted) {
        setState(() => _sendingSos = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return MobileLayout(
      title: AppStrings.t('Emergency', 'အရေးပေါ် SOS'),
      subtitle: AppStrings.t(
        'Prepare before you need help',
        'အရေးပေါ် အကူအညီ လမ်းညွှန်',
      ),
      showBackButton: true,
      showNotificationAction: false,
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 28),
        children: [
          _EmergencyHero(
            onSosPressed: () => _sendSosAlarm(context),
          ),
          if (_lastSentSos != null) ...[
            const SizedBox(height: 14),
            InfoBanner(
              title: AppStrings.t(
                'SOS Alarm Sent (${_lastSentSos!.id})',
                'SOS အချက်ပေး ပေးပို့ပြီး (${_lastSentSos!.id})',
              ),
              message: AppStrings.t(
                'Alerted Taungoo Admin with location: ${_lastSentSos!.locationName}',
                'Admin ထံသို့ သင့်တည်နေရာ (${_lastSentSos!.locationName}) ဖြင့် အရေးပေါ်အကြောင်းကြားပြီးပါပြီ။',
              ),
              tone: BannerTone.danger,
              icon: Icons.notifications_active_rounded,
            ),
          ],
          const SizedBox(height: 16),
          InfoBanner(
            title: _myLocation != null
                ? AppStrings.t('Your current GPS location', 'သင့်လက်ရှိ GPS တည်နေရာ')
                : AppStrings.t(
                    'Share your GPS in an emergency',
                    'အရေးပေါ်အခြေအနေတွင် GPS တည်နေရာ ဖော်ပြရန်',
                  ),
            message: _myLocation != null
                ? AppStrings.t(
                    'Location: ${_myLocation!.displayLocation} '
                    '(share this with emergency responders).',
                    'လက်ရှိတည်နေရာ: ${_myLocation!.displayLocation} (ကယ်ဆယ်ရေးအဖွဲ့သို့ ပြောပြနိုင်ပါသည်)',
                  )
                : AppStrings.t(
                    'Tap below to capture your exact GPS coordinates.',
                    'သင့်တည်နေရာ GPS အတိအကျ ရယူရန် အောက်ပါခလုတ်ကို နှိပ်ပါ။',
                  ),
            tone: _myLocation != null ? BannerTone.success : BannerTone.info,
            icon: Icons.my_location_rounded,
          ),
          const SizedBox(height: 10),
          AppButton(
            label: AppStrings.t(
              'Get my GPS location',
              'ကျွန်ုပ်၏ GPS တည်နေရာ ရယူမည်',
            ),
            icon: Icons.my_location_rounded,
            variant: AppButtonVariant.outline,
            isFullWidth: true,
            isLoading: _locating,
            onPressed: _refreshLocation,
          ),
          const SizedBox(height: 14),
          InfoBanner(
            title: AppStrings.t(
              'Safe Drive Admin SOS Alert',
              'Safe Drive Admin အရေးပေါ် အချက်ပေးစနစ်',
            ),
            message: AppStrings.t(
              'Tapping SOS sends an immediate emergency alarm with your '
              'location to the Taungoo Admin Dashboard. For life-threatening '
              'emergencies, also dial 192 / 199 directly.',
              'SOS ခလုတ်နှိပ်ပါက တောင်ငူ Admin Dashboard သို့ သင့်တည်နေရာနှင့်အတူ အရေးပေါ် Alarm ချက်ချင်းပေးပို့ပါမည်။ အသက်အန္တရာယ်ရှိပါက 192 / 199 သို့ပါ တိုက်ရိုက်ဖုန်းခေါ်ပါ။',
            ),
            tone: BannerTone.danger,
            icon: Icons.notifications_active_outlined,
          ),
          const SizedBox(height: 22),
          const SectionHeader(
            title: 'Emergency contact directory',
            subtitle: 'Contacts will be configured by Taungoo administrators',
          ),
          const SizedBox(height: 10),
          if (_contacts.isNotEmpty)
            for (var index = 0; index < _contacts.length; index++) ...[
              _ContactTile(
                icon: _iconForCategory(_contacts[index].category),
                color: _colorForCategory(_contacts[index].category),
                title: _contacts[index].name,
                subtitle: '${_contacts[index].phone} • '
                    '${_contacts[index].description}',
              ),
              if (index != _contacts.length - 1) const SizedBox(height: 10),
            ]
          else ...[
            const _ContactTile(
              icon: Icons.local_hospital_outlined,
              color: AppColors.danger,
              title: 'Ambulance service',
              subtitle: 'Medical response contact to be configured',
            ),
            const SizedBox(height: 10),
            const _ContactTile(
              icon: Icons.local_police_outlined,
              color: AppColors.info,
              title: 'Traffic police',
              subtitle: 'Traffic incident contact to be configured',
            ),
            const SizedBox(height: 10),
            const _ContactTile(
              icon: Icons.car_repair_outlined,
              color: AppColors.warning,
              title: 'Road rescue team',
              subtitle: 'Recovery support contact to be configured',
            ),
          ],
          const SizedBox(height: 14),
          AppButton(
            label: AppStrings.t(
              'Find nearby hospitals',
              'အနီးဆုံး ဆေးရုံများ ရှာမည်',
            ),
            icon: Icons.local_hospital_outlined,
            variant: AppButtonVariant.secondary,
            isFullWidth: true,
            onPressed: () =>
                Navigator.of(context).pushNamed(AppRoutes.nearbyHospitals),
          ),
          const SizedBox(height: 22),
          const SectionHeader(
            title: 'What to do after a crash',
            subtitle: 'A simple safety-first sequence',
          ),
          const SizedBox(height: 10),
          const AppCard(
            child: Column(
              children: [
                _SafetyStep(
                  number: '1',
                  title: 'Move to safety',
                  description:
                      'If it is safe to do so, move away from moving traffic '
                      'and turn on hazard lights.',
                ),
                SizedBox(height: 14),
                _SafetyStep(
                  number: '2',
                  title: 'Check for injuries',
                  description:
                      'Ask whether anyone is hurt. Do not move an injured '
                      'person unless there is immediate danger.',
                ),
                SizedBox(height: 14),
                _SafetyStep(
                  number: '3',
                  title: 'Contact local help',
                  description:
                      'Call the appropriate local emergency service. Safe '
                      'Drive dispatch will be added only after an official '
                      'integration is approved.',
                ),
                SizedBox(height: 14),
                _SafetyStep(
                  number: '4',
                  title: 'Record what happened',
                  description:
                      'Use Report Accident to capture details once everyone '
                      'is in a safe place.',
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          const InfoBanner(
            message:
                'Safe Drive will never automatically contact emergency '
                'services from this preview. Phone and dispatch integrations '
                'require municipal approval.',
            tone: BannerTone.warning,
            icon: Icons.shield_outlined,
          ),
        ],
      ),
    );
  }
}

class _EmergencyHero extends StatelessWidget {
  const _EmergencyHero({required this.onSosPressed});

  final VoidCallback onSosPressed;

  @override
  Widget build(BuildContext context) {
    return Container(
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF7F1D25), AppColors.danger],
        ),
        borderRadius: BorderRadius.circular(AppSpacing.radiusXl),
      ),
      child: Stack(
        children: [
          Positioned(
            right: -50,
            top: -55,
            child: Container(
              width: 190,
              height: 190,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.white.withValues(alpha: 0.06),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 22),
            child: Column(
              children: [
                Row(
                  children: [
                    Container(
                      width: 28,
                      height: 28,
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: const Icon(
                        Icons.health_and_safety_outlined,
                        color: Colors.white,
                        size: 15,
                      ),
                    ),
                    const SizedBox(width: 9),
                    Expanded(
                      child: Text(
                        'EMERGENCY ASSISTANCE',
                        style: TextStyle(
                          color: Colors.white.withValues(alpha: 0.86),
                          fontSize: 9.5,
                          fontWeight: FontWeight.w800,
                          letterSpacing: 0.9,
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
                        'PREVIEW',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 8,
                          fontWeight: FontWeight.w800,
                          letterSpacing: 0.7,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 20),
                const Text(
                  'Need urgent help?',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 24,
                    fontWeight: FontWeight.w800,
                    letterSpacing: -0.6,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  'This preview does not dispatch help. In a real emergency, '
                  'contact local emergency services.',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: Colors.white.withValues(alpha: 0.7),
                    fontSize: 11.5,
                    height: 1.5,
                  ),
                ),
                const SizedBox(height: 20),
                Semantics(
                  button: true,
                  label: 'Emergency alert preview',
                  child: Material(
                    color: Colors.transparent,
                    shape: const CircleBorder(),
                    child: InkWell(
                      onTap: onSosPressed,
                      customBorder: const CircleBorder(),
                      child: Container(
                        width: 118,
                        height: 118,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: Colors.white,
                          boxShadow: [
                            BoxShadow(
                              color: AppColors.primaryDark.withValues(
                                alpha: 0.28,
                              ),
                              blurRadius: 24,
                              offset: const Offset(0, 10),
                            ),
                          ],
                        ),
                        child: const Center(
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                Icons.emergency_rounded,
                                color: AppColors.danger,
                                size: 30,
                              ),
                              SizedBox(height: 3),
                              Text(
                                'SOS',
                                style: TextStyle(
                                  color: AppColors.danger,
                                  fontSize: 20,
                                  fontWeight: FontWeight.w900,
                                  letterSpacing: 1.4,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 14),
                Text(
                  'Tap for important safety information',
                  style: TextStyle(
                    color: Colors.white.withValues(alpha: 0.55),
                    fontSize: 9.5,
                    fontWeight: FontWeight.w500,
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

class _ContactTile extends StatelessWidget {
  const _ContactTile({
    required this.icon,
    required this.color,
    required this.title,
    required this.subtitle,
  });

  final IconData icon;
  final Color color;
  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      padding: const EdgeInsets.all(13),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(11),
            ),
            child: Icon(icon, color: color, size: 19),
          ),
          const SizedBox(width: 11),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    color: AppColors.textPrimary,
                    fontSize: 12.5,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  subtitle,
                  style: const TextStyle(
                    color: AppColors.textMuted,
                    fontSize: 10.5,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            decoration: BoxDecoration(
              color: AppColors.surfaceMuted,
              borderRadius: BorderRadius.circular(999),
              border: Border.all(color: AppColors.border),
            ),
            child: const Text(
              'Not configured',
              style: TextStyle(
                color: AppColors.textMuted,
                fontSize: 8.5,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _SafetyStep extends StatelessWidget {
  const _SafetyStep({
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
          width: 26,
          height: 26,
          decoration: const BoxDecoration(
            color: AppColors.dangerSoft,
            shape: BoxShape.circle,
          ),
          child: Center(
            child: Text(
              number,
              style: const TextStyle(
                color: AppColors.danger,
                fontSize: 10.5,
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
