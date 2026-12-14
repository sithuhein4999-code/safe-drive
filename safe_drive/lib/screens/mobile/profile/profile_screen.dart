import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:safe_drive/app/app_routes.dart';
import 'package:safe_drive/core/constants/app_colors.dart';
import 'package:safe_drive/core/constants/app_constants.dart';
import 'package:safe_drive/core/constants/sample_data.dart';
import 'package:safe_drive/core/exceptions/app_exception.dart';
import 'package:safe_drive/core/localization/app_localizations.dart';
import 'package:safe_drive/core/utils/validators.dart';
import 'package:safe_drive/layouts/mobile_layout.dart';
import 'package:safe_drive/models/user_model.dart';
import 'package:safe_drive/models/vehicle_model.dart';
import 'package:safe_drive/services/safe_drive_repository.dart';
import 'package:safe_drive/widgets/common/app_button.dart';
import 'package:safe_drive/widgets/common/app_card.dart';
import 'package:safe_drive/widgets/common/app_text_field.dart';
import 'package:safe_drive/widgets/common/info_banner.dart';
import 'package:safe_drive/widgets/common/section_header.dart';
import 'package:safe_drive/widgets/common/status_badge.dart';

/// Driver profile and preview preferences.
class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  bool _pushNotifications = true;
  bool _hazardAlerts = true;
  bool _tripReminders = false;
  List<VehicleModel> _myVehicles = [SampleData.currentVehicle];
  bool _isLive = false;

  UserModel get _user =>
      SafeDriveRepository.instance.auth.currentUser ?? SampleData.currentUser;

  @override
  void initState() {
    super.initState();
    _loadVehicles();
  }

  Future<void> _loadVehicles() async {
    try {
      final live = await SafeDriveRepository.instance.fetchVehicles();
      if (!mounted) {
        return;
      }
      setState(() {
        if (live.isNotEmpty) {
          _myVehicles = live;
        }
        _isLive = true;
      });
    } on AppException {
      // Keep sample vehicle when offline.
    }
  }

  void _showPending(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> _editProfile() async {
    final formKey = GlobalKey<FormState>();
    final nameCtrl = TextEditingController(text: _user.fullName);
    final phoneCtrl = TextEditingController(text: _user.phone);
    final addressCtrl = TextEditingController(text: _user.address);
    final licenseCtrl = TextEditingController(text: _user.licenseNumber);
    var saving = false;

    final updated = await showDialog<UserModel>(
      context: context,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              title: const Text('Edit profile'),
              content: SizedBox(
                width: 400,
                child: SingleChildScrollView(
                  child: Form(
                    key: formKey,
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        AppTextField(
                          controller: nameCtrl,
                          label: 'Full name',
                          prefixIcon: Icons.person_outline_rounded,
                          validator: (v) =>
                              Validators.requiredField(v, fieldName: 'Name'),
                        ),
                        const SizedBox(height: 10),
                        AppTextField(
                          controller: phoneCtrl,
                          label: 'Phone',
                          prefixIcon: Icons.phone_outlined,
                          validator: Validators.phone,
                        ),
                        const SizedBox(height: 10),
                        AppTextField(
                          controller: addressCtrl,
                          label: 'Address',
                          prefixIcon: Icons.place_outlined,
                        ),
                        if (_user.role != UserRole.publicUser) ...[
                          const SizedBox(height: 10),
                          AppTextField(
                            controller: licenseCtrl,
                            label: 'Licence number',
                            prefixIcon: Icons.badge_outlined,
                          ),
                        ],
                      ],
                    ),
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
                            final saved = await SafeDriveRepository.instance
                                .updateMyProfile(
                              fullName: nameCtrl.text,
                              phone: phoneCtrl.text,
                              address: addressCtrl.text,
                              licenseNumber: licenseCtrl.text,
                            );
                            if (dialogContext.mounted) {
                              Navigator.of(dialogContext).pop(saved);
                            }
                          } on AppException catch (error) {
                            setDialogState(() => saving = false);
                            _showPending(error.message);
                          }
                        },
                  child: Text(saving ? 'Saving...' : 'Save changes'),
                ),
              ],
            );
          },
        );
      },
    );

    nameCtrl.dispose();
    phoneCtrl.dispose();
    addressCtrl.dispose();
    licenseCtrl.dispose();

    if (updated != null && mounted) {
      setState(() => _isLive = true);
      _showPending('Profile updated in database.');
    }
  }

  Future<void> _registerVehicle() async {
    final formKey = GlobalKey<FormState>();
    final plateCtrl = TextEditingController();
    final makeCtrl = TextEditingController();
    final modelCtrl = TextEditingController();
    final yearCtrl = TextEditingController(text: '${DateTime.now().year}');
    final colorCtrl = TextEditingController();
    var type = VehicleType.car;
    var saving = false;

    final created = await showDialog<VehicleModel>(
      context: context,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              title: const Text('Register vehicle'),
              content: SizedBox(
                width: 400,
                child: SingleChildScrollView(
                  child: Form(
                    key: formKey,
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        AppTextField(
                          controller: plateCtrl,
                          label: 'Plate number (e.g. BGO-4K-9910)',
                          prefixIcon: Icons.pin_outlined,
                          validator: (v) =>
                              Validators.requiredField(v, fieldName: 'Plate'),
                        ),
                        const SizedBox(height: 10),
                        AppTextField(
                          controller: makeCtrl,
                          label: 'Make (e.g. Toyota, Honda)',
                          prefixIcon: Icons.directions_car_outlined,
                          validator: (v) =>
                              Validators.requiredField(v, fieldName: 'Make'),
                        ),
                        const SizedBox(height: 10),
                        AppTextField(
                          controller: modelCtrl,
                          label: 'Model (e.g. Vitz, Click)',
                          prefixIcon: Icons.commute_outlined,
                          validator: (v) =>
                              Validators.requiredField(v, fieldName: 'Model'),
                        ),
                        const SizedBox(height: 10),
                        Row(
                          children: [
                            Expanded(
                              child: AppTextField(
                                controller: yearCtrl,
                                label: 'Year',
                                keyboardType: TextInputType.number,
                                validator: Validators.positiveNumber,
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: AppTextField(
                                controller: colorCtrl,
                                label: 'Colour',
                                validator: (v) => Validators.requiredField(
                                  v,
                                  fieldName: 'Colour',
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 10),
                        DropdownButtonFormField<VehicleType>(
                          initialValue: type,
                          decoration: const InputDecoration(
                            labelText: 'Vehicle type',
                            prefixIcon: Icon(Icons.category_outlined, size: 20),
                          ),
                          items: [
                            for (final t in VehicleType.values)
                              DropdownMenuItem(value: t, child: Text(t.label)),
                          ],
                          onChanged: (v) {
                            if (v != null) {
                              setDialogState(() => type = v);
                            }
                          },
                        ),
                      ],
                    ),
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
                            final v = await SafeDriveRepository.instance
                                .createVehicle(
                              registrationNumber: plateCtrl.text,
                              make: makeCtrl.text,
                              model: modelCtrl.text,
                              year: int.tryParse(yearCtrl.text.trim()) ??
                                  DateTime.now().year,
                              type: type,
                              color: colorCtrl.text,
                            );
                            if (dialogContext.mounted) {
                              Navigator.of(dialogContext).pop(v);
                            }
                          } on AppException catch (error) {
                            setDialogState(() => saving = false);
                            _showPending(error.message);
                          }
                        },
                  child: Text(saving ? 'Saving...' : 'Register'),
                ),
              ],
            );
          },
        );
      },
    );

    plateCtrl.dispose();
    makeCtrl.dispose();
    modelCtrl.dispose();
    yearCtrl.dispose();
    colorCtrl.dispose();

    if (created != null && mounted) {
      setState(() {
        _myVehicles = [created, ..._myVehicles];
        _isLive = true;
      });
      _showPending('Vehicle ${created.registrationNumber} registered!');
    }
  }

  Future<void> _deleteVehicle(VehicleModel vehicle) async {
    try {
      await SafeDriveRepository.instance.deleteVehicle(vehicle.id);
      if (!mounted) {
        return;
      }
      setState(() {
        _myVehicles = _myVehicles
            .where((v) => v.id != vehicle.id)
            .toList(growable: false);
        if (_myVehicles.isEmpty) {
          _myVehicles = [SampleData.currentVehicle];
        }
      });
      _showPending('Removed ${vehicle.registrationNumber} from database.');
    } on AppException catch (error) {
      if (mounted) {
        _showPending(error.message);
      }
    }
  }

  Future<void> _signOut() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Sign out?'),
          content: const Text(
            'You will be signed out of your Safe Drive account and returned to '
            'the sign-in screen.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(false),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () => Navigator.of(dialogContext).pop(true),
              child: const Text('Sign out'),
            ),
          ],
        );
      },
    );

    if (confirmed == true && mounted) {
      await SafeDriveRepository.instance.auth.logout();
      if (!mounted) {
        return;
      }
      Navigator.of(context).pushNamedAndRemoveUntil(
        AppRoutes.login,
        (route) => false,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final user = _user;
    final isPublicUser = user.role == UserRole.publicUser;

    return MobileLayout(
      title: AppStrings.t('My Profile', 'ကျွန်ုပ်၏ ပရိုဖိုင်'),
      subtitle: isPublicUser
          ? AppStrings.t(
              'Account and safety preferences',
              'အကောင့်နှင့် ဆက်တင်များ',
            )
          : AppStrings.t(
              'Account, vehicle and preferences',
              'အကောင့်၊ ယာဉ်နှင့် ဆက်တင်များ',
            ),
      selectedIndex: 4,
      showNotificationAction: false,
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 28),
        children: [
          _ProfileHero(
            user: user,
            onEdit: _editProfile,
          ),
          const SizedBox(height: 16),
          InfoBanner(
            title: _isLive || SafeDriveRepository.instance.auth.isAuthenticated
                ? 'Signed in to Safe Drive API'
                : 'Preview account',
            message: _isLive || SafeDriveRepository.instance.auth.isAuthenticated
                ? 'Signed in as ${user.fullName}. Profile edits and vehicle '
                    'registrations save directly to the database.'
                : 'You are reviewing the interface as ${user.fullName}. Sign '
                    'in while SafeDrive.Api is running to save changes.',
            tone: _isLive || SafeDriveRepository.instance.auth.isAuthenticated
                ? BannerTone.success
                : BannerTone.info,
            icon: _isLive || SafeDriveRepository.instance.auth.isAuthenticated
                ? Icons.cloud_done_outlined
                : Icons.person_outline_rounded,
          ),
          const SizedBox(height: 22),
          SectionHeader(
            title: AppStrings.t('Account information', 'အကောင့်အချက်အလက်'),
            subtitle: AppStrings.t(
              'Managed by Safe Drive API',
              'Safe Drive စနစ်တွင် သိမ်းဆည်းထားသည်',
            ),
          ),
          const SizedBox(height: 10),
          AppCard(
            padding: const EdgeInsets.fromLTRB(16, 6, 16, 6),
            child: Column(
              children: [
                _ProfileRow(
                  icon: Icons.mail_outline_rounded,
                  label: 'Email',
                  value: user.email,
                ),
                const Divider(height: 1),
                _ProfileRow(
                  icon: Icons.phone_outlined,
                  label: 'Phone',
                  value: user.phone,
                ),
                const Divider(height: 1),
                _ProfileRow(
                  icon: Icons.place_outlined,
                  label: 'Address',
                  value: user.address,
                ),
                if (!isPublicUser) ...[
                  const Divider(height: 1),
                  _ProfileRow(
                    icon: Icons.badge_outlined,
                    label: 'Licence',
                    value: user.licenseNumber.isEmpty
                        ? 'Not recorded'
                        : user.licenseNumber,
                  ),
                ],
              ],
            ),
          ),
          if (!isPublicUser) ...[
            const SizedBox(height: 22),
            SectionHeader(
              title: AppStrings.t('My vehicle', 'ကျွန်ုပ်၏ ယာဉ်'),
              subtitle: AppStrings.t(
                '${_myVehicles.length} registered vehicle(s)',
                'မှတ်ပုံတင်ထားသော ယာဉ် ${_myVehicles.length} စီး',
              ),
              trailing: TextButton(
                onPressed: _registerVehicle,
                child: Text(AppStrings.t('Add vehicle', 'ယာဉ်အသစ်ထည့်')),
              ),
            ),
            const SizedBox(height: 10),
            for (var index = 0; index < _myVehicles.length; index++) ...[
              AppCard(
                child: Row(
                  children: [
                    Container(
                      width: 44,
                      height: 44,
                      decoration: BoxDecoration(
                        color: AppColors.infoSoft,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Icon(
                        Icons.directions_car_outlined,
                        color: AppColors.info,
                        size: 21,
                      ),
                    ),
                    const SizedBox(width: 11),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            _myVehicles[index].displayName,
                            style: const TextStyle(
                              color: AppColors.textPrimary,
                              fontSize: 13.5,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const SizedBox(height: 3),
                          Text(
                            '${_myVehicles[index].registrationNumber} • '
                            '${_myVehicles[index].type.label} • '
                            '${_myVehicles[index].color}',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              color: AppColors.textMuted,
                              fontSize: 10.5,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    StatusBadge(
                      label: _myVehicles[index].status.label,
                      tone: vehicleStatusTone(_myVehicles[index].status),
                    ),
                    if (_isLive)
                      IconButton(
                        tooltip: 'Remove vehicle',
                        onPressed: () => _deleteVehicle(_myVehicles[index]),
                        icon: const Icon(
                          Icons.delete_outline_rounded,
                          size: 19,
                          color: AppColors.danger,
                        ),
                      ),
                  ],
                ),
              ),
              if (index != _myVehicles.length - 1) const SizedBox(height: 10),
            ],
          ],
          const SizedBox(height: 22),
          const SectionHeader(
            title: 'Preferences',
            subtitle: 'Local preview toggles',
          ),
          const SizedBox(height: 10),
          AppCard(
            padding: const EdgeInsets.all(6),
            child: Column(
              children: [
                _PreferenceSwitch(
                  icon: Icons.notifications_none_rounded,
                  title: 'Push notifications',
                  subtitle: 'Safety and account updates',
                  value: _pushNotifications,
                  onChanged: (value) {
                    setState(() => _pushNotifications = value);
                  },
                ),
                const Divider(height: 1, indent: 54),
                _PreferenceSwitch(
                  icon: Icons.construction_outlined,
                  title: 'Hazard alerts',
                  subtitle: 'Nearby verified road hazards',
                  value: _hazardAlerts,
                  onChanged: (value) {
                    setState(() => _hazardAlerts = value);
                  },
                ),
                const Divider(height: 1, indent: 54),
                _PreferenceSwitch(
                  icon: Icons.route_outlined,
                  title: 'Trip reminders',
                  subtitle: 'Pre-drive safety reminders',
                  value: _tripReminders,
                  onChanged: (value) {
                    setState(() => _tripReminders = value);
                  },
                ),
              ],
            ),
          ),
          const SizedBox(height: 22),
          const SectionHeader(
            title: 'About Safe Drive',
            subtitle: 'Project information',
          ),
          const SizedBox(height: 10),
          AppCard(
            child: Column(
              children: [
                _AboutRow(label: 'Version', value: AppConstants.appVersion),
                const SizedBox(height: 10),
                const _AboutRow(label: 'Service area', value: 'Taungoo'),
                const SizedBox(height: 10),
                const _AboutRow(label: 'Data source', value: 'API pending'),
                if (kIsWeb) ...[
                  const SizedBox(height: 14),
                  AppButton(
                    label: 'Open administrator dashboard',
                    icon: Icons.space_dashboard_outlined,
                    variant: AppButtonVariant.outline,
                    isFullWidth: true,
                    onPressed: () {
                      Navigator.of(context)
                          .pushNamed(AppRoutes.adminLogin);
                    },
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(height: 18),
          OutlinedButton.icon(
            onPressed: _signOut,
            style: OutlinedButton.styleFrom(
              foregroundColor: AppColors.danger,
              minimumSize: const Size(double.infinity, 48),
              side: BorderSide(
                color: AppColors.danger.withValues(alpha: 0.26),
              ),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
              ),
            ),
            icon: const Icon(Icons.logout_rounded, size: 18),
            label: const Text('Sign out'),
          ),
          const SizedBox(height: 16),
          const Text(
            '${AppConstants.appName} • ${AppConstants.projectTitle}',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: AppColors.textMuted,
              fontSize: 9,
              height: 1.5,
            ),
          ),
        ],
      ),
    );
  }
}

class _ProfileHero extends StatelessWidget {
  const _ProfileHero({required this.user, required this.onEdit});

  final UserModel user;
  final VoidCallback onEdit;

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
            right: -55,
            top: -65,
            child: Container(
              width: 190,
              height: 190,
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
                    Container(
                      width: 58,
                      height: 58,
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(
                          color: Colors.white.withValues(alpha: 0.18),
                        ),
                      ),
                      child: Center(
                        child: Text(
                          user.initials,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 18,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 13),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            user.fullName,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 18,
                              fontWeight: FontWeight.w800,
                              letterSpacing: -0.3,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Row(
                            children: [
                              if (user.isVerified) ...[
                                const Icon(
                                  Icons.verified_rounded,
                                  color: AppColors.secondary,
                                  size: 13,
                                ),
                                const SizedBox(width: 4),
                              ],
                              Text(
                                user.role.label,
                                style: TextStyle(
                                  color: Colors.white.withValues(alpha: 0.58),
                                  fontSize: 10.5,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    OutlinedButton.icon(
                      onPressed: onEdit,
                      style: OutlinedButton.styleFrom(
                        foregroundColor: Colors.white,
                        side: BorderSide(
                          color: Colors.white.withValues(alpha: 0.18),
                        ),
                        minimumSize: const Size(0, 38),
                        padding: const EdgeInsets.symmetric(horizontal: 12),
                      ),
                      icon: const Icon(Icons.edit_outlined, size: 15),
                      label: const Text('Edit profile'),
                    ),
                    const Spacer(),
                    Text(
                      'ID ${user.id}',
                      style: TextStyle(
                        color: Colors.white.withValues(alpha: 0.38),
                        fontSize: 9,
                        fontWeight: FontWeight.w500,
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

class _ProfileRow extends StatelessWidget {
  const _ProfileRow({
    required this.icon,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 17, color: AppColors.textSecondary),
          const SizedBox(width: 10),
          SizedBox(
            width: 64,
            child: Text(
              label,
              style: const TextStyle(
                color: AppColors.textMuted,
                fontSize: 10.5,
              ),
            ),
          ),
          Expanded(
            child: Text(
              value.isEmpty ? 'Not recorded' : value,
              textAlign: TextAlign.right,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                color: AppColors.textPrimary,
                fontSize: 11.5,
                fontWeight: FontWeight.w600,
                height: 1.4,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _PreferenceSwitch extends StatelessWidget {
  const _PreferenceSwitch({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.value,
    required this.onChanged,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      child: Row(
        children: [
          Icon(icon, size: 18, color: AppColors.textSecondary),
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
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  subtitle,
                  style: const TextStyle(
                    color: AppColors.textMuted,
                    fontSize: 9.5,
                  ),
                ),
              ],
            ),
          ),
          Switch(
            value: value,
            onChanged: onChanged,
          ),
        ],
      ),
    );
  }
}

class _AboutRow extends StatelessWidget {
  const _AboutRow({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Text(
            label,
            style: const TextStyle(
              color: AppColors.textSecondary,
              fontSize: 11.5,
            ),
          ),
        ),
        Text(
          value,
          style: const TextStyle(
            color: AppColors.textPrimary,
            fontSize: 11.5,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }
}
