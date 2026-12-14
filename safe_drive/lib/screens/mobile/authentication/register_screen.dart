import 'dart:typed_data';

import 'package:image_picker/image_picker.dart';
import 'package:material_ui/material_ui.dart';
import 'package:safe_drive/app/app_routes.dart';
import 'package:safe_drive/core/constants/app_colors.dart';
import 'package:safe_drive/core/constants/app_constants.dart';
import 'package:safe_drive/core/constants/clay_style.dart';
import 'package:safe_drive/core/exceptions/app_exception.dart';
import 'package:safe_drive/core/localization/app_localizations.dart';
import 'package:safe_drive/core/utils/validators.dart';
import 'package:safe_drive/models/user_model.dart';
import 'package:safe_drive/models/vehicle_model.dart';
import 'package:safe_drive/services/safe_drive_repository.dart';
import 'package:safe_drive/widgets/common/app_button.dart';
import 'package:safe_drive/widgets/common/app_card.dart';
import 'package:safe_drive/widgets/common/app_logo.dart';
import 'package:safe_drive/widgets/common/app_text_field.dart';
import 'package:safe_drive/widgets/common/info_banner.dart';

/// Registration form scaffold. The API call is intentionally not wired yet.
class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _formKey = GlobalKey<FormState>();
  final _fullNameController = TextEditingController();
  final _emailController = TextEditingController();
  final _phoneController = TextEditingController();
  final _addressController = TextEditingController();
  final _driverLicenseController = TextEditingController();
  final _emergencyContactController = TextEditingController();
  final _vehicleNumberController = TextEditingController();
  final _vehicleLicenseController = TextEditingController();
  final _vehicleMakeController = TextEditingController();
  final _vehicleModelController = TextEditingController();
  final _vehicleColorController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();
  final _imagePicker = ImagePicker();
  Uint8List? _driverFrontBytes;
  String? _driverFrontFileName;
  Uint8List? _driverBackBytes;
  String? _driverBackFileName;
  Uint8List? _vehicleFrontBytes;
  String? _vehicleFrontFileName;
  Uint8List? _vehicleBackBytes;
  String? _vehicleBackFileName;
  UserRole _selectedRole = UserRole.driver;
  VehicleType _selectedVehicleType = VehicleType.car;
  bool _acceptedTerms = false;
  bool _isLoading = false;

  Future<void> _pickImage(String slot) async {
    try {
      final picked = await _imagePicker.pickImage(
        source: ImageSource.gallery,
      );
      if (picked == null) {
        return;
      }
      final bytes = await picked.readAsBytes();
      if (!mounted) {
        return;
      }
      setState(() {
        switch (slot) {
          case 'driver_front':
            _driverFrontBytes = bytes;
            _driverFrontFileName = picked.name;
          case 'driver_back':
            _driverBackBytes = bytes;
            _driverBackFileName = picked.name;
          case 'vehicle_front':
            _vehicleFrontBytes = bytes;
            _vehicleFrontFileName = picked.name;
          case 'vehicle_back':
            _vehicleBackBytes = bytes;
            _vehicleBackFileName = picked.name;
        }
      });
    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(
            SnackBar(
              content: Text(
                AppStrings.t(
                  'Unable to select image ($error). If you just added the plugin, stop and re-run flutter run.',
                  'ဓာတ်ပုံရွေး၍မရပါ ($error)။ Flutter ကို ပိတ်ပြီး flutter run ပြန်ဖွင့်ပေးပါ။',
                ),
              ),
            ),
          );
      }
    }
  }

  @override
  void dispose() {
    _fullNameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    _addressController.dispose();
    _driverLicenseController.dispose();
    _emergencyContactController.dispose();
    _vehicleNumberController.dispose();
    _vehicleLicenseController.dispose();
    _vehicleMakeController.dispose();
    _vehicleModelController.dispose();
    _vehicleColorController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  Future<void> _createAccount() async {
    if (!(_formKey.currentState?.validate() ?? false) || _isLoading) {
      return;
    }
    if (!_acceptedTerms) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          const SnackBar(
            content: Text('Please accept the safety and privacy notice.'),
          ),
        );
      return;
    }

    final isDriver = _selectedRole == UserRole.driver;
    if (isDriver &&
        (_driverFrontBytes == null ||
            _driverBackBytes == null ||
            _vehicleFrontBytes == null ||
            _vehicleBackBytes == null)) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            content: Text(
              AppStrings.t(
                'Please upload Front & Back photos for both Driver Licence and Vehicle Licence.',
                'ယာဉ်မောင်းလိုင်စင်နှင့် ယာဉ်လိုင်စင် အရှေ့ဘက်/အနောက်ဘက် ဓာတ်ပုံ ၄ ပုံလုံး ထည့်သွင်းပါ။',
              ),
            ),
          ),
        );
      return;
    }

    setState(() => _isLoading = true);
    try {
      String? driverFrontUrl;
      String? driverBackUrl;
      String? vehicleFrontUrl;
      String? vehicleBackUrl;

      if (isDriver) {
        driverFrontUrl =
            await SafeDriveRepository.instance.uploadRegistrationPhoto(
          bytes: _driverFrontBytes!,
          filename: _driverFrontFileName ?? 'driver_license_front.jpg',
        );
        driverBackUrl =
            await SafeDriveRepository.instance.uploadRegistrationPhoto(
          bytes: _driverBackBytes!,
          filename: _driverBackFileName ?? 'driver_license_back.jpg',
        );
        vehicleFrontUrl =
            await SafeDriveRepository.instance.uploadRegistrationPhoto(
          bytes: _vehicleFrontBytes!,
          filename: _vehicleFrontFileName ?? 'vehicle_license_front.jpg',
        );
        vehicleBackUrl =
            await SafeDriveRepository.instance.uploadRegistrationPhoto(
          bytes: _vehicleBackBytes!,
          filename: _vehicleBackFileName ?? 'vehicle_license_back.jpg',
        );
      }

      final result = await SafeDriveRepository.instance.auth.register(
        fullName: _fullNameController.text.trim(),
        email: _emailController.text.trim(),
        phone: _phoneController.text.trim(),
        password: _passwordController.text,
        role: _selectedRole,
        address: _addressController.text.trim(),
        licenseNumber: isDriver ? _driverLicenseController.text.trim() : null,
        emergencyContact:
            isDriver ? _emergencyContactController.text.trim() : null,
        driverLicenseImageUrl: driverFrontUrl,
        driverLicenseBackImageUrl: driverBackUrl,
        vehicleNumber: isDriver ? _vehicleNumberController.text.trim() : null,
        vehicleLicenseNumber:
            isDriver ? _vehicleLicenseController.text.trim() : null,
        vehicleLicenseImageUrl: vehicleFrontUrl,
        vehicleLicenseBackImageUrl: vehicleBackUrl,
        vehicleType: isDriver ? _selectedVehicleType.apiValue : null,
        vehicleMake: isDriver ? _vehicleMakeController.text.trim() : null,
        vehicleModel: isDriver ? _vehicleModelController.text.trim() : null,
        vehicleColor: isDriver ? _vehicleColorController.text.trim() : null,
      );
      if (!mounted) {
        return;
      }

      if (result.pendingApproval) {
        await showDialog<void>(
          context: context,
          builder: (dialogContext) {
            return AlertDialog(
              icon: const Icon(
                Icons.hourglass_top_rounded,
                color: AppColors.warning,
                size: 30,
              ),
              title: Text(
                AppStrings.t(
                  'Waiting for Admin Approval',
                  'Admin အတည်ပြုချက် စောင့်ဆိုင်းနေပါသည်',
                ),
              ),
              content: Text(
                AppStrings.t(
                  'Your driver registration and licence photos have been '
                  'submitted. You can sign in once an administrator approves '
                  'your account.',
                  'သင့်ယာဉ်မောင်းမှတ်ပုံတင်နှင့် လိုင်စင်ဓာတ်ပုံများ ပေးပို့ပြီးပါပြီ။ စီမံခန့်ခွဲသူ (Admin) မှ အတည်ပြုပြီးသည်နှင့် အကောင့်ဝင်ရောက်နိုင်ပါမည်။',
                ),
              ),
              actions: [
                FilledButton(
                  onPressed: () => Navigator.of(dialogContext).pop(),
                  child: Text(AppStrings.t('OK', 'နားလည်ပါပြီ')),
                ),
              ],
            );
          },
        );
        if (mounted) {
          Navigator.of(context).pushNamedAndRemoveUntil(
            AppRoutes.login,
            (route) => false,
          );
        }
        return;
      }

      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            content: Text('Account created for ${result.user.fullName}.'),
          ),
        );
      Navigator.of(context).pushNamedAndRemoveUntil(
        AppRoutes.home,
        (route) => false,
      );
    } on AppException catch (error) {
      if (!mounted) {
        return;
      }
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(error.message)));
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text(AppStrings.t('Create account', 'အကောင့်အသစ် ဖွင့်ရန်')),
        bottom: const PreferredSize(
          preferredSize: Size.fromHeight(1),
          child: Divider(height: 1),
        ),
      ),
      body: SafeArea(
        top: false,
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(AppSpacing.lg),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 520),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const AppLogo(size: 42, subtitle: 'JOIN THE PILOT'),
                  const SizedBox(height: 22),
                  Text(
                    AppStrings.t(
                      'Create your Safe Drive account',
                      'Safe Drive အကောင့်အသစ် ဖန်တီးပါ',
                    ),
                    style: const TextStyle(
                      color: AppColors.textPrimary,
                      fontSize: 23,
                      fontWeight: FontWeight.w800,
                      letterSpacing: -0.6,
                      height: 1.25,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    AppStrings.t(
                      'Drivers and public users can report hazards and keep '
                      'emergency details ready.',
                      'ယာဉ်မောင်းများနှင့် ပြည်သူများသည် လမ်းအန္တရာယ်များ တင်ပြနိုင်ပြီး အရေးပေါ်အချက်အလက်များ အသင့်ထားနိုင်ပါသည်။',
                    ),
                    style: const TextStyle(
                      color: AppColors.textSecondary,
                      fontSize: 12.5,
                      height: 1.5,
                    ),
                  ),
                  const SizedBox(height: 18),
                  AppCard(
                    padding: const EdgeInsets.all(AppSpacing.lg),
                    child: Form(
                      key: _formKey,
                      child: Column(
                        children: [
                          DropdownButtonFormField<UserRole>(
                            initialValue: _selectedRole,
                            decoration: InputDecoration(
                              labelText: AppStrings.t(
                                'Account type',
                                'အကောင့်အမျိုးအစား',
                              ),
                              prefixIcon:
                                  const Icon(Icons.badge_outlined, size: 20),
                            ),
                            items: [
                              DropdownMenuItem(
                                value: UserRole.driver,
                                child: Text(UserRole.driver.label),
                              ),
                              DropdownMenuItem(
                                value: UserRole.publicUser,
                                child: Text(UserRole.publicUser.label),
                              ),
                            ],
                            onChanged: (value) {
                              if (value != null) {
                                setState(() => _selectedRole = value);
                              }
                            },
                          ),
                          const SizedBox(height: 13),
                          AppTextField(
                            controller: _fullNameController,
                            label: 'Full name',
                            hint: 'Your full name',
                            prefixIcon: Icons.person_outline_rounded,
                            textInputAction: TextInputAction.next,
                            textCapitalization: TextCapitalization.words,
                            autofillHints: const [AutofillHints.name],
                            validator: (value) => Validators.requiredField(
                              value,
                              fieldName: 'Full name',
                              minLength: 2,
                            ),
                          ),
                          const SizedBox(height: 13),
                          AppTextField(
                            controller: _emailController,
                            label: 'Email address',
                            hint: 'you@example.com',
                            prefixIcon: Icons.mail_outline_rounded,
                            keyboardType: TextInputType.emailAddress,
                            textInputAction: TextInputAction.next,
                            autofillHints: const [AutofillHints.email],
                            validator: Validators.email,
                          ),
                          const SizedBox(height: 13),
                          AppTextField(
                            controller: _phoneController,
                            label: AppStrings.t('Phone number', 'ဖုန်းနံပါတ်'),
                            hint: '+95 9 ...',
                            prefixIcon: Icons.phone_outlined,
                            keyboardType: TextInputType.phone,
                            textInputAction: TextInputAction.next,
                            autofillHints: const [AutofillHints.telephoneNumber],
                            validator: Validators.phone,
                          ),
                          const SizedBox(height: 13),
                          AppTextField(
                            controller: _addressController,
                            label: AppStrings.t(
                              'Location / Address',
                              'နေရပ်လိပ်စာ / မြို့နယ်',
                            ),
                            hint: AppStrings.t(
                              'e.g. Kandawgyi Road, Taungoo',
                              'ဥပမာ - ကန်တော်ကြီးလမ်း၊ တောင်ငူ',
                            ),
                            prefixIcon: Icons.place_outlined,
                            textInputAction: TextInputAction.next,
                            validator: _selectedRole == UserRole.driver
                                ? (value) => Validators.requiredField(
                                      value,
                                      fieldName: 'Location',
                                      minLength: 3,
                                    )
                                : null,
                          ),
                          if (_selectedRole == UserRole.driver) ...[
                            const SizedBox(height: 18),
                            Align(
                              alignment: Alignment.centerLeft,
                              child: Text(
                                AppStrings.t(
                                  'DRIVER & VEHICLE DETAILS',
                                  'ယာဉ်မောင်းနှင့် ယာဉ်အချက်အလက်များ',
                                ),
                                style: const TextStyle(
                                  color: AppColors.primary,
                                  fontSize: 11,
                                  fontWeight: FontWeight.w800,
                                  letterSpacing: 0.7,
                                ),
                              ),
                            ),
                            const SizedBox(height: 12),
                            AppTextField(
                              controller: _driverLicenseController,
                              label: AppStrings.t(
                                'Driver licence number',
                                'ယာဉ်မောင်းလိုင်စင်နံပါတ်',
                              ),
                              hint: 'e.g. BGO-DRV-008412',
                              prefixIcon: Icons.credit_card_outlined,
                              textInputAction: TextInputAction.next,
                              validator: (value) => Validators.requiredField(
                                value,
                                fieldName: 'Driver licence',
                                minLength: 4,
                              ),
                            ),
                            const SizedBox(height: 13),
                            AppTextField(
                              controller: _vehicleNumberController,
                              label: AppStrings.t(
                                'Vehicle number (Plate)',
                                'ယာဉ်နံပါတ် (ကား/ဆိုင်ကယ်နံပါတ်)',
                              ),
                              hint: 'e.g. BGO-4K-7821',
                              prefixIcon: Icons.pin_outlined,
                              textCapitalization: TextCapitalization.characters,
                              textInputAction: TextInputAction.next,
                              validator: (value) => Validators.requiredField(
                                value,
                                fieldName: 'Vehicle number',
                                minLength: 4,
                              ),
                            ),
                            const SizedBox(height: 13),
                            AppTextField(
                              controller: _vehicleLicenseController,
                              label: AppStrings.t(
                                'Vehicle licence / Wheel tax no.',
                                'ယာဉ်လိုင်စင် / ဝှီးတက်နံပါတ်',
                              ),
                              hint: 'e.g. VEH-LIC-2026-001',
                              prefixIcon: Icons.assignment_outlined,
                              textInputAction: TextInputAction.next,
                              validator: (value) => Validators.requiredField(
                                value,
                                fieldName: 'Vehicle licence',
                                minLength: 4,
                              ),
                            ),
                            const SizedBox(height: 13),
                            DropdownButtonFormField<VehicleType>(
                              initialValue: _selectedVehicleType,
                              decoration: InputDecoration(
                                labelText: AppStrings.t(
                                  'Vehicle type',
                                  'ယာဉ်အမျိုးအစား',
                                ),
                                prefixIcon: const Icon(
                                  Icons.directions_car_outlined,
                                  size: 20,
                                ),
                              ),
                              items: [
                                for (final type in VehicleType.values)
                                  DropdownMenuItem(
                                    value: type,
                                    child: Text(type.label),
                                  ),
                              ],
                              onChanged: (value) {
                                if (value != null) {
                                  setState(() => _selectedVehicleType = value);
                                }
                              },
                            ),
                            const SizedBox(height: 13),
                            Row(
                              children: [
                                Expanded(
                                  child: AppTextField(
                                    controller: _vehicleMakeController,
                                    label: AppStrings.t(
                                      'Make',
                                      'အမှတ်တံဆိပ်',
                                    ),
                                    hint: 'Toyota / Honda',
                                    textInputAction: TextInputAction.next,
                                    validator: (value) =>
                                        Validators.requiredField(
                                      value,
                                      fieldName: 'Make',
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: AppTextField(
                                    controller: _vehicleModelController,
                                    label: AppStrings.t('Model', 'မော်ဒယ်'),
                                    hint: 'Vitz / Click',
                                    textInputAction: TextInputAction.next,
                                    validator: (value) =>
                                        Validators.requiredField(
                                      value,
                                      fieldName: 'Model',
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 13),
                            Row(
                              children: [
                                Expanded(
                                  child: AppTextField(
                                    controller: _vehicleColorController,
                                    label: AppStrings.t('Colour', 'အရောင်'),
                                    hint: 'Silver / Blue',
                                    textInputAction: TextInputAction.next,
                                  ),
                                ),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: AppTextField(
                                    controller: _emergencyContactController,
                                    label: AppStrings.t(
                                      'Emergency contact',
                                      'အရေးပေါ် ဖုန်းနံပါတ်',
                                    ),
                                    hint: '+95 9 ...',
                                    keyboardType: TextInputType.phone,
                                    textInputAction: TextInputAction.next,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 13),
                            _LicensePhotoPicker(
                              label: AppStrings.t(
                                'Driver licence (Front) *',
                                'ယာဉ်မောင်းလိုင်စင် (အရှေ့ဘက်) *',
                              ),
                              hint: AppStrings.t(
                                'Upload front side of driver licence',
                                'ယာဉ်မောင်းလိုင်စင် အရှေ့ဘက်ဓာတ်ပုံ',
                              ),
                              bytes: _driverFrontBytes,
                              fileName: _driverFrontFileName,
                              onPick: () => _pickImage('driver_front'),
                              onClear: () => setState(() {
                                _driverFrontBytes = null;
                                _driverFrontFileName = null;
                              }),
                            ),
                            const SizedBox(height: 11),
                            _LicensePhotoPicker(
                              label: AppStrings.t(
                                'Driver licence (Back) *',
                                'ယာဉ်မောင်းလိုင်စင် (အနောက်ဘက်) *',
                              ),
                              hint: AppStrings.t(
                                'Upload back side of driver licence',
                                'ယာဉ်မောင်းလိုင်စင် အနောက်ဘက်ဓာတ်ပုံ',
                              ),
                              bytes: _driverBackBytes,
                              fileName: _driverBackFileName,
                              onPick: () => _pickImage('driver_back'),
                              onClear: () => setState(() {
                                _driverBackBytes = null;
                                _driverBackFileName = null;
                              }),
                            ),
                            const SizedBox(height: 11),
                            _LicensePhotoPicker(
                              label: AppStrings.t(
                                'Vehicle licence (Front) *',
                                'ယာဉ်လိုင်စင် / ဝှီးတက် (အရှေ့ဘက်) *',
                              ),
                              hint: AppStrings.t(
                                'Upload front side of vehicle licence',
                                'ယာဉ်လိုင်စင် အရှေ့ဘက်ဓာတ်ပုံ',
                              ),
                              bytes: _vehicleFrontBytes,
                              fileName: _vehicleFrontFileName,
                              onPick: () => _pickImage('vehicle_front'),
                              onClear: () => setState(() {
                                _vehicleFrontBytes = null;
                                _vehicleFrontFileName = null;
                              }),
                            ),
                            const SizedBox(height: 11),
                            _LicensePhotoPicker(
                              label: AppStrings.t(
                                'Vehicle licence (Back) *',
                                'ယာဉ်လိုင်စင် / ဝှီးတက် (အနောက်ဘက်) *',
                              ),
                              hint: AppStrings.t(
                                'Upload back side of vehicle licence',
                                'ယာဉ်လိုင်စင် အနောက်ဘက်ဓာတ်ပုံ',
                              ),
                              bytes: _vehicleBackBytes,
                              fileName: _vehicleBackFileName,
                              onPick: () => _pickImage('vehicle_back'),
                              onClear: () => setState(() {
                                _vehicleBackBytes = null;
                                _vehicleBackFileName = null;
                              }),
                            ),
                          ],
                          const SizedBox(height: 13),
                          AppTextField(
                            controller: _passwordController,
                            label: 'Password',
                            hint: 'At least 8 characters',
                            prefixIcon: Icons.lock_outline_rounded,
                            obscureText: true,
                            textInputAction: TextInputAction.next,
                            autofillHints: const [AutofillHints.newPassword],
                            validator: Validators.password,
                          ),
                          const SizedBox(height: 13),
                          AppTextField(
                            controller: _confirmPasswordController,
                            label: 'Confirm password',
                            hint: 'Repeat your password',
                            prefixIcon: Icons.lock_reset_rounded,
                            obscureText: true,
                            textInputAction: TextInputAction.done,
                            validator: (value) => Validators.confirmPassword(
                              value,
                              _passwordController.text,
                            ),
                          ),
                          const SizedBox(height: 14),
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              SizedBox(
                                width: 24,
                                height: 24,
                                child: Checkbox(
                                  value: _acceptedTerms,
                                  onChanged: (value) {
                                    setState(
                                      () => _acceptedTerms = value ?? false,
                                    );
                                  },
                                  materialTapTargetSize:
                                      MaterialTapTargetSize.shrinkWrap,
                                  visualDensity: VisualDensity.compact,
                                ),
                              ),
                              const SizedBox(width: 10),
                              const Expanded(
                                child: Text(
                                  'I agree to the Safe Drive safety notice and '
                                  'privacy terms for the Taungoo pilot.',
                                  style: TextStyle(
                                    color: AppColors.textSecondary,
                                    fontSize: 11.5,
                                    height: 1.5,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 18),
                          AppButton(
                            label: AppStrings.t(
                              'Create account',
                              'အကောင့်ဖွင့်မည်',
                            ),
                            icon: Icons.person_add_alt_1_outlined,
                            isFullWidth: true,
                            isLoading: _isLoading,
                            onPressed: _createAccount,
                          ),
                          const SizedBox(height: 12),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              const Text(
                                'Already registered?',
                                style: TextStyle(
                                  color: AppColors.textSecondary,
                                  fontSize: 12,
                                ),
                              ),
                              TextButton(
                                onPressed: () => Navigator.of(context).pop(),
                                child: const Text('Sign in'),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  InfoBanner(
                    title: AppStrings.t(
                      'Connected to Safe Drive API',
                      'Safe Drive စနစ်နှင့် ချိတ်ဆက်ပြီး',
                    ),
                    message: AppStrings.t(
                      'Account details, vehicle records and licence photos are '
                      'saved directly to the Safe Drive database.',
                      'အကောင့်အချက်အလက်၊ ယာဉ်အချက်အလက်နှင့် လိုင်စင်ဓာတ်ပုံများကို database ထဲသို့ တိုက်ရိုက်သိမ်းဆည်းပါမည်။',
                    ),
                    tone: BannerTone.success,
                    icon: Icons.cloud_done_outlined,
                  ),
                  const SizedBox(height: 12),
                  const Text(
                    AppConstants.serviceArea,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: AppColors.textMuted,
                      fontSize: 9.5,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _LicensePhotoPicker extends StatelessWidget {
  const _LicensePhotoPicker({
    required this.label,
    required this.hint,
    required this.bytes,
    required this.fileName,
    required this.onPick,
    required this.onClear,
  });

  final String label;
  final String hint;
  final Uint8List? bytes;
  final String? fileName;
  final VoidCallback onPick;
  final VoidCallback onClear;

  @override
  Widget build(BuildContext context) {
    final hasImage = bytes != null;
    return Material(
      color: Colors.transparent,
      borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
      child: InkWell(
        onTap: onPick,
        borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.all(14),
          decoration: ClayStyle.recessed(
            color: hasImage ? AppColors.successSoft : AppColors.surfaceMuted,
            radius: AppSpacing.radiusMd,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    width: 40,
                    height: 40,
                    decoration: ClayStyle.iconWell(
                      accentColor:
                          hasImage ? AppColors.success : AppColors.primaryLight,
                      radius: 12,
                    ),
                    child: Icon(
                      hasImage
                          ? Icons.check_circle_outline_rounded
                          : Icons.add_a_photo_outlined,
                      size: 20,
                      color:
                          hasImage ? AppColors.success : AppColors.primaryLight,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          label,
                          style: const TextStyle(
                            color: AppColors.textPrimary,
                            fontSize: 13,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          hasImage ? (fileName ?? 'Image selected') : hint,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            color: hasImage
                                ? AppColors.success
                                : AppColors.textSecondary,
                            fontSize: 11.5,
                            fontWeight:
                                hasImage ? FontWeight.w600 : FontWeight.w400,
                          ),
                        ),
                      ],
                    ),
                  ),
                  if (hasImage)
                    IconButton(
                      tooltip: 'Remove image',
                      onPressed: onClear,
                      icon: const Icon(
                        Icons.close_rounded,
                        size: 18,
                        color: AppColors.danger,
                      ),
                    )
                  else
                    OutlinedButton(
                      onPressed: onPick,
                      style: OutlinedButton.styleFrom(
                        minimumSize: const Size(0, 34),
                        padding: const EdgeInsets.symmetric(horizontal: 10),
                      ),
                      child: Text(
                        AppStrings.t('Browse', 'ရွေးမည်'),
                        style: const TextStyle(fontSize: 11.5),
                      ),
                    ),
                ],
              ),
              if (hasImage) ...[
                const SizedBox(height: 12),
                ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: Image.memory(
                    bytes!,
                    height: 130,
                    width: double.infinity,
                    fit: BoxFit.cover,
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
