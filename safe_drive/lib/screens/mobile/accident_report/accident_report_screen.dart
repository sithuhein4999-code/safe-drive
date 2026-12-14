import 'package:material_ui/material_ui.dart';
import 'package:safe_drive/core/constants/app_colors.dart';
import 'package:safe_drive/core/constants/app_constants.dart';
import 'package:safe_drive/core/constants/sample_data.dart';
import 'package:safe_drive/core/exceptions/app_exception.dart';
import 'package:safe_drive/core/localization/app_localizations.dart';
import 'package:safe_drive/core/utils/date_time_utils.dart';
import 'package:safe_drive/core/utils/validators.dart';
import 'package:safe_drive/layouts/mobile_layout.dart';
import 'package:safe_drive/models/accident_model.dart';
import 'package:safe_drive/models/user_model.dart';
import 'package:safe_drive/services/location_service.dart';
import 'package:safe_drive/services/safe_drive_repository.dart';
import 'package:safe_drive/widgets/common/app_button.dart';
import 'package:safe_drive/widgets/common/app_card.dart';
import 'package:safe_drive/widgets/common/app_text_field.dart';
import 'package:safe_drive/widgets/common/info_banner.dart';
import 'package:safe_drive/widgets/common/section_header.dart';

/// Accident reporting form preview.
///
/// The form validates locally and never transmits or auto-detects an incident.
class AccidentReportScreen extends StatefulWidget {
  const AccidentReportScreen({super.key});

  @override
  State<AccidentReportScreen> createState() => _AccidentReportScreenState();
}

class _AccidentReportScreenState extends State<AccidentReportScreen> {
  final _formKey = GlobalKey<FormState>();
  final _locationController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _injuriesController = TextEditingController(text: '0');
  final _vehiclesController = TextEditingController(text: '1');
  AccidentSeverity _severity = AccidentSeverity.moderate;
  DateTime _occurredAt = DateTime.now();
  bool _isSubmitting = false;
  bool _capturingGps = false;
  LocationFix? _capturedFix;
  List<AccidentModel> _recentReports = const [];

  @override
  void initState() {
    super.initState();
    _capturedFix = SafeDriveRepository.instance.location.lastFix;
    _loadRecentReports();
  }

  Future<void> _captureGps() async {
    setState(() => _capturingGps = true);
    final fix = await SafeDriveRepository.instance.location.currentFix();
    if (!mounted) {
      return;
    }
    setState(() {
      _capturedFix = fix ?? _capturedFix;
      _capturingGps = false;
    });
    if (fix != null) {
      _locationController.text = fix.displayLocation;
    } else {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            content: Text(
              AppStrings.t(
                'Unable to capture GPS location. Check location permissions.',
                'GPS တည်နေရာ ရယူ၍မရပါ။ Location ခွင့်ပြုချက် စစ်ဆေးပါ။',
              ),
            ),
          ),
        );
    }
  }

  Future<void> _loadRecentReports() async {
    try {
      final live = await SafeDriveRepository.instance.fetchAccidents();
      if (!mounted) {
        return;
      }
      setState(() => _recentReports = live);
    } on AppException {
      // Offline preview.
    }
  }

  @override
  void dispose() {
    _locationController.dispose();
    _descriptionController.dispose();
    _injuriesController.dispose();
    _vehiclesController.dispose();
    super.dispose();
  }

  Future<void> _pickDateTime() async {
    final date = await showDatePicker(
      context: context,
      initialDate: _occurredAt,
      firstDate: DateTime(2020),
      lastDate: DateTime.now(),
      helpText: 'When did the incident happen?',
    );
    if (date == null || !mounted) {
      return;
    }

    final time = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(_occurredAt),
      helpText: 'Select the incident time',
    );
    if (time == null || !mounted) {
      return;
    }

    setState(() {
      _occurredAt = DateTime(
        date.year,
        date.month,
        date.day,
        time.hour,
        time.minute,
      );
    });
  }

  Future<void> _submitReport() async {
    FocusScope.of(context).unfocus();
    if (!(_formKey.currentState?.validate() ?? false) || _isSubmitting) {
      return;
    }

    setState(() => _isSubmitting = true);
    try {
      final created = await SafeDriveRepository.instance.submitAccident(
        occurredAt: _occurredAt,
        location: _locationController.text.trim(),
        severity: _severity,
        description: _descriptionController.text.trim(),
        injuries: int.tryParse(_injuriesController.text.trim()) ?? 0,
        vehiclesInvolved: int.tryParse(_vehiclesController.text.trim()) ?? 1,
        latitude: _capturedFix?.latitude,
        longitude: _capturedFix?.longitude,
      );
      if (!mounted) {
        return;
      }
      _locationController.clear();
      _descriptionController.clear();
      _injuriesController.text = '0';
      _vehiclesController.text = '1';
      setState(() => _recentReports = [created, ..._recentReports]);
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            content: Text('Accident report ${created.id} submitted to API.'),
          ),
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
        setState(() => _isSubmitting = false);
      }
    }
  }

  void _showPhotoNote() {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        const SnackBar(
          content: Text(
            'Photo attachments will use the device camera or gallery once '
            'media storage is connected.',
          ),
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    final liveUser = SafeDriveRepository.instance.auth.currentUser;
    final reporter = liveUser ?? SampleData.currentUser;
    final isSignedIn = liveUser != null;

    return MobileLayout(
      title: AppStrings.t('Report Accident', 'မတော်တဆမှု တင်ပြရန်'),
      subtitle: isSignedIn
          ? AppStrings.t(
              'Connected to Safe Drive database',
              'Safe Drive database နှင့် ချိတ်ဆက်ပြီး',
            )
          : AppStrings.t(
              'Capture facts safely • Preview only',
              'အချက်အလက်များ တိကျစွာ တင်ပြပါ',
            ),
      selectedIndex: 2,
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 28),
          children: [
            const InfoBanner(
              title: 'Safety comes first',
              message:
                  'If anyone is injured or the road is unsafe, move to a safe '
                  'place and contact local emergency services. Safe Drive does '
                  'not dispatch help.',
              tone: BannerTone.danger,
              icon: Icons.health_and_safety_outlined,
            ),
            const SizedBox(height: 18),
            AppCard(
              child: Row(
                children: [
                  Container(
                    width: 38,
                    height: 38,
                    decoration: BoxDecoration(
                      color: AppColors.infoSoft,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: const Icon(
                      Icons.person_outline_rounded,
                      color: AppColors.info,
                      size: 19,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          AppStrings.t('Reporting as', 'တင်ပြသူ'),
                          style: const TextStyle(
                            color: AppColors.textMuted,
                            fontSize: 9.5,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          reporter.fullName,
                          style: const TextStyle(
                            color: AppColors.textPrimary,
                            fontSize: 12.5,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: isSignedIn
                          ? AppColors.successSoft
                          : AppColors.warningSoft,
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: Text(
                      isSignedIn ? reporter.role.label : 'SAMPLE USER',
                      style: TextStyle(
                        color:
                            isSignedIn ? AppColors.success : AppColors.warning,
                        fontSize: 8.5,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 0.4,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 22),
            const SectionHeader(
              title: 'Incident details',
              subtitle: 'Provide the facts you can confirm',
            ),
            const SizedBox(height: 10),
            AppCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  AppTextField(
                    controller: _locationController,
                    label: 'Location',
                    hint: 'Road, landmark or nearby junction',
                    prefixIcon: Icons.place_outlined,
                    textInputAction: TextInputAction.next,
                    validator: (value) => Validators.requiredField(
                      value,
                      fieldName: 'Location',
                      minLength: 4,
                    ),
                  ),
                  const SizedBox(height: 13),
                  InkWell(
                    onTap: _pickDateTime,
                    borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 13,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.surfaceMuted,
                        borderRadius:
                            BorderRadius.circular(AppSpacing.radiusMd),
                        border: Border.all(color: AppColors.border),
                      ),
                      child: Row(
                        children: [
                          const Icon(
                            Icons.schedule_rounded,
                            size: 19,
                            color: AppColors.textSecondary,
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text(
                                  'Date and time',
                                  style: TextStyle(
                                    color: AppColors.textMuted,
                                    fontSize: 9.5,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  DateTimeUtils.formatDateTime(_occurredAt),
                                  style: const TextStyle(
                                    color: AppColors.textPrimary,
                                    fontSize: 12.5,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const Icon(
                            Icons.edit_calendar_outlined,
                            size: 18,
                            color: AppColors.info,
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 13),
                  DropdownButtonFormField<AccidentSeverity>(
                    initialValue: _severity,
                    decoration: const InputDecoration(
                      labelText: 'Severity',
                      prefixIcon:
                          Icon(Icons.warning_amber_rounded, size: 20),
                    ),
                    items: [
                      for (final severity in AccidentSeverity.values)
                        DropdownMenuItem(
                          value: severity,
                          child: Text(severity.label),
                        ),
                    ],
                    onChanged: (value) {
                      if (value != null) {
                        setState(() => _severity = value);
                      }
                    },
                  ),
                  const SizedBox(height: 13),
                  AppTextField(
                    controller: _descriptionController,
                    label: 'What happened?',
                    hint: 'Describe the incident, weather and road conditions.',
                    maxLines: 4,
                    minLines: 3,
                    textInputAction: TextInputAction.newline,
                    validator: (value) => Validators.requiredField(
                      value,
                      fieldName: 'Description',
                      minLength: 10,
                    ),
                  ),
                  const SizedBox(height: 13),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: AppTextField(
                          controller: _injuriesController,
                          label: 'Injured',
                          hint: '0',
                          keyboardType: TextInputType.number,
                          prefixIcon: Icons.badge_outlined,
                          validator: (value) =>
                              Validators.positiveNumber(value, allowZero: true),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: AppTextField(
                          controller: _vehiclesController,
                          label: 'Vehicles',
                          hint: '1',
                          keyboardType: TextInputType.number,
                          prefixIcon: Icons.directions_car_outlined,
                          validator: (value) =>
                              Validators.positiveNumber(value, allowZero: true),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),
            const SectionHeader(
              title: 'Evidence',
              subtitle: 'Media upload will be connected with the API',
            ),
            const SizedBox(height: 10),
            AppCard(
              onTap: _showPhotoNote,
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(vertical: 18),
                decoration: BoxDecoration(
                  color: AppColors.surfaceMuted,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: AppColors.border),
                ),
                child: Column(
                  children: [
                    Container(
                      width: 42,
                      height: 42,
                      decoration: BoxDecoration(
                        color: AppColors.infoSoft,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Icon(
                        Icons.add_photo_alternate_outlined,
                        color: AppColors.info,
                        size: 21,
                      ),
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      'Attach photos',
                      style: TextStyle(
                        color: AppColors.textPrimary,
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 3),
                    const Text(
                      'Optional • camera or gallery integration pending',
                      style: TextStyle(
                        color: AppColors.textMuted,
                        fontSize: 9.5,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
            InfoBanner(
              title: _capturedFix != null
                  ? AppStrings.t('GPS attached', 'GPS တည်နေရာ ထည့်ပြီး')
                  : AppStrings.t('Device GPS location', 'Device GPS တည်နေရာ'),
              message: _capturedFix != null
                  ? AppStrings.t(
                      'Location: ${_capturedFix!.displayLocation} '
                      '(attached to your report).',
                      'တည်နေရာ: ${_capturedFix!.displayLocation} (တင်ပြချက်နှင့်အတူ သိမ်းဆည်းမည်)',
                    )
                  : AppStrings.t(
                      'Tap below to attach your current device GPS '
                      'coordinates to this accident report.',
                      'သင့်လက်ရှိ GPS တည်နေရာကို ထည့်သွင်းရန် အောက်ပါခလုတ်ကို နှိပ်ပါ။',
                    ),
              tone:
                  _capturedFix != null ? BannerTone.success : BannerTone.info,
              icon: Icons.my_location_outlined,
            ),
            const SizedBox(height: 10),
            AppButton(
              label: AppStrings.t(
                'Capture GPS location',
                'လက်ရှိ GPS တည်နေရာ ဖမ်းယူမည်',
              ),
              icon: Icons.my_location_rounded,
              variant: AppButtonVariant.secondary,
              isFullWidth: true,
              isLoading: _capturingGps,
              onPressed: _captureGps,
            ),
            const SizedBox(height: 14),
            AppButton(
              label: AppStrings.t('Submit report', 'တင်ပြချက် ပေးပို့မည်'),
              icon: Icons.send_outlined,
              isFullWidth: true,
              isLoading: _isSubmitting,
              onPressed: _submitReport,
            ),
            if (_recentReports.isNotEmpty) ...[
              const SizedBox(height: 22),
              SectionHeader(
                title: AppStrings.t(
                  'Recent database reports',
                  'Database ထဲရှိ လတ်တလော တင်ပြချက်များ',
                ),
                subtitle: AppStrings.t(
                  '${_recentReports.length} submitted report(s)',
                  'စုစုပေါင်း ${_recentReports.length} ခု',
                ),
              ),
              const SizedBox(height: 10),
              for (final report in _recentReports.take(3)) ...[
                AppCard(
                  padding: const EdgeInsets.all(14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Text(
                            report.id,
                            style: const TextStyle(
                              color: AppColors.primary,
                              fontSize: 12,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          const Spacer(),
                          Text(
                            '${report.severity.label} • ${report.status.label}',
                            style: const TextStyle(
                              color: AppColors.textSecondary,
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Text(
                        report.location,
                        style: const TextStyle(
                          color: AppColors.textPrimary,
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        DateTimeUtils.formatDateTime(report.occurredAt),
                        style: const TextStyle(
                          color: AppColors.textMuted,
                          fontSize: 11,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 10),
              ],
            ],
            const SizedBox(height: 12),
            const Text(
              '${AppConstants.appName} will review reports through the '
              'administrator dashboard once the backend is live.',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: AppColors.textMuted,
                fontSize: 9.5,
                height: 1.5,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
