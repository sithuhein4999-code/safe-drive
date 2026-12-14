import 'package:material_ui/material_ui.dart';
import 'package:safe_drive/core/constants/app_colors.dart';
import 'package:safe_drive/core/constants/app_constants.dart';
import 'package:safe_drive/core/constants/sample_data.dart';
import 'package:safe_drive/core/exceptions/app_exception.dart';
import 'package:safe_drive/core/localization/app_localizations.dart';
import 'package:safe_drive/core/utils/validators.dart';
import 'package:safe_drive/layouts/mobile_layout.dart';
import 'package:safe_drive/models/road_hazard_model.dart';
import 'package:safe_drive/services/location_service.dart';
import 'package:safe_drive/services/safe_drive_repository.dart';
import 'package:safe_drive/widgets/common/app_button.dart';
import 'package:safe_drive/widgets/common/app_card.dart';
import 'package:safe_drive/widgets/common/app_text_field.dart';
import 'package:safe_drive/widgets/common/empty_state.dart';
import 'package:safe_drive/widgets/common/info_banner.dart';
import 'package:safe_drive/widgets/common/section_header.dart';
import 'package:safe_drive/widgets/common/status_badge.dart';
import 'package:safe_drive/widgets/mobile/hazard_list_item.dart';

/// Public hazard reporting and sample hazard feed.
class RoadHazardScreen extends StatefulWidget {
  const RoadHazardScreen({super.key});

  @override
  State<RoadHazardScreen> createState() => _RoadHazardScreenState();
}

class _RoadHazardScreenState extends State<RoadHazardScreen> {
  HazardType? _selectedType;
  List<RoadHazardModel> _hazards = SampleData.hazards;
  bool _isLive = false;

  @override
  void initState() {
    super.initState();
    _loadHazards();
  }

  Future<void> _loadHazards() async {
    try {
      final live = await SafeDriveRepository.instance.fetchHazards();
      if (!mounted || live.isEmpty) {
        return;
      }
      setState(() {
        _hazards = live;
        _isLive = true;
      });
    } on AppException {
      // Keep sample data when backend is not running.
    }
  }

  List<RoadHazardModel> get _filteredHazards {
    if (_selectedType == null) {
      return _hazards;
    }
    return _hazards
        .where((hazard) => hazard.type == _selectedType)
        .toList(growable: false);
  }

  Future<void> _openReportSheet() async {
    final created = await showModalBottomSheet<RoadHazardModel>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => const _ReportHazardSheet(),
    );

    if (created != null && mounted) {
      setState(() {
        _hazards = [created, ..._hazards];
        _isLive = true;
      });
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            content: Text('Hazard ${created.id} submitted to Safe Drive API.'),
          ),
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    final hazards = _filteredHazards;

    return MobileLayout(
      title: AppStrings.t('Road Hazards', 'လမ်းအန္တရာယ်များ'),
      subtitle: AppStrings.t(
        'Report and review road conditions',
        'လမ်းအခြေအနေ တင်ပြခြင်းနှင့် စစ်ဆေးခြင်း',
      ),
      selectedIndex: 3,
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 28),
        children: [
          InfoBanner(
            title: _isLive
                ? AppStrings.t(
                    'Connected to Safe Drive database',
                    'Safe Drive database နှင့် ချိတ်ဆက်ပြီး',
                  )
                : AppStrings.t(
                    'Help protect other road users',
                    'လမ်းအသုံးပြုသူများကို ကူညီကာကွယ်ပါ',
                  ),
            message: _isLive
                ? AppStrings.t(
                    'Hazard reports are saved directly to the database and '
                    'reviewed by Taungoo administrators.',
                    'တင်ပြသော လမ်းအန္တရာယ်များကို database ထဲသို့ တိုက်ရိုက်သိမ်းဆည်းပြီး Admin များမှ စစ်ဆေးပေးပါမည်။',
                  )
                : AppStrings.t(
                    'Sign in while SafeDrive.Api is running to submit live '
                    'road hazard reports.',
                    'Live တင်ပြနိုင်ရန် SafeDrive.Api ဖွင့်၍ ဝင်ရောက်ပါ။',
                  ),
            tone: _isLive ? BannerTone.success : BannerTone.info,
            icon: _isLive
                ? Icons.cloud_done_outlined
                : Icons.campaign_outlined,
          ),
          const SizedBox(height: 14),
          AppButton(
            label: AppStrings.t(
              'Report a road hazard',
              'လမ်းအန္တရာယ် အသစ်တင်ပြမည်',
            ),
            icon: Icons.add_alert_outlined,
            isFullWidth: true,
            onPressed: _openReportSheet,
          ),
          const SizedBox(height: 22),
          SectionHeader(
            title: 'Hazard reports',
            subtitle: _isLive
                ? 'Live records from Safe Drive API'
                : 'Sample records (start API for live data)',
            trailing: StatusBadge(
              label: '${hazards.length}',
              tone: _isLive ? StatusTone.success : StatusTone.info,
              showDot: _isLive,
            ),
          ),
          const SizedBox(height: 12),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                ChoiceChip(
                  label: const Text('All'),
                  selected: _selectedType == null,
                  showCheckmark: false,
                  onSelected: (_) => setState(() => _selectedType = null),
                ),
                for (final type in HazardType.values) ...[
                  const SizedBox(width: 8),
                  ChoiceChip(
                    label: Text(type.label),
                    selected: _selectedType == type,
                    showCheckmark: false,
                    onSelected: (selected) {
                      setState(() {
                        _selectedType = selected ? type : null;
                      });
                    },
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(height: 14),
          if (hazards.isEmpty)
            const EmptyState(
              icon: Icons.check_circle_outline_rounded,
              title: 'No hazards for this filter',
              message:
                  'No sample obstruction matches the selected category.',
            )
          else
            for (var index = 0; index < hazards.length; index++) ...[
              HazardListItem(hazard: hazards[index]),
              if (index != hazards.length - 1) const SizedBox(height: 10),
            ],
          const SizedBox(height: 22),
          const SectionHeader(
            title: 'Reporting tips',
            subtitle: 'Clear reports help the response team act faster',
          ),
          const SizedBox(height: 10),
          const AppCard(
            child: Column(
              children: [
                _TipRow(
                  icon: Icons.place_outlined,
                  text:
                      'Mention a landmark, road name and direction of travel.',
                ),
                SizedBox(height: 12),
                _TipRow(
                  icon: Icons.photo_camera_outlined,
                  text:
                      'Only capture photos from a safe place. Never photograph '
                      'while driving.',
                ),
                SizedBox(height: 12),
                _TipRow(
                  icon: Icons.verified_outlined,
                  text:
                      'Reports become verified after administrator review in '
                      'the future live system.',
                ),
              ],
            ),
          ),
          const SizedBox(height: 18),
          const InfoBanner(
            message:
                'Live hazard positions, photos and status updates will come '
                'from the ASP.NET Core API and MySQL database.',
            tone: BannerTone.neutral,
            icon: Icons.storage_outlined,
          ),
        ],
      ),
    );
  }
}

class _TipRow extends StatelessWidget {
  const _TipRow({required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 17, color: AppColors.info),
        const SizedBox(width: 9),
        Expanded(
          child: Text(
            text,
            style: const TextStyle(
              color: AppColors.textSecondary,
              fontSize: 11.5,
              height: 1.5,
            ),
          ),
        ),
      ],
    );
  }
}

class _ReportHazardSheet extends StatefulWidget {
  const _ReportHazardSheet();

  @override
  State<_ReportHazardSheet> createState() => _ReportHazardSheetState();
}

class _ReportHazardSheetState extends State<_ReportHazardSheet> {
  final _formKey = GlobalKey<FormState>();
  final _locationController = TextEditingController();
  final _descriptionController = TextEditingController();
  HazardType _type = HazardType.pothole;
  HazardSeverity _severity = HazardSeverity.medium;
  bool _isSubmitting = false;
  bool _capturingGps = false;
  LocationFix? _gpsFix;

  @override
  void initState() {
    super.initState();
    _gpsFix = SafeDriveRepository.instance.location.lastFix;
  }

  Future<void> _captureGps() async {
    setState(() => _capturingGps = true);
    final fix = await SafeDriveRepository.instance.location.currentFix();
    if (!mounted) {
      return;
    }
    setState(() {
      _gpsFix = fix ?? _gpsFix;
      _capturingGps = false;
    });
    if (fix != null) {
      _locationController.text = fix.displayLocation;
    }
  }

  @override
  void dispose() {
    _locationController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!(_formKey.currentState?.validate() ?? false) || _isSubmitting) {
      return;
    }
    setState(() => _isSubmitting = true);
    try {
      final created = await SafeDriveRepository.instance.submitHazard(
        type: _type,
        location: _locationController.text.trim(),
        severity: _severity,
        description: _descriptionController.text.trim(),
        latitude: _gpsFix?.latitude,
        longitude: _gpsFix?.longitude,
      );
      if (!mounted) {
        return;
      }
      Navigator.of(context).pop(created);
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

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.viewInsetsOf(context).bottom;

    return Container(
      decoration: const BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.vertical(top: Radius.circular(26)),
      ),
      padding: EdgeInsets.only(
        left: AppSpacing.lg,
        right: AppSpacing.lg,
        top: AppSpacing.sm,
        bottom: bottomInset + AppSpacing.lg,
      ),
      child: SafeArea(
        top: false,
        child: SingleChildScrollView(
          child: Form(
            key: _formKey,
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
                const SizedBox(height: 16),
                Row(
                  children: [
                    Container(
                      width: 38,
                      height: 38,
                      decoration: BoxDecoration(
                        color: AppColors.warningSoft,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: const Icon(
                        Icons.add_alert_outlined,
                        color: AppColors.warning,
                        size: 20,
                      ),
                    ),
                    const SizedBox(width: 10),
                    const Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Report a hazard',
                            style: TextStyle(
                              color: AppColors.textPrimary,
                              fontSize: 18,
                              fontWeight: FontWeight.w800,
                              letterSpacing: -0.3,
                            ),
                          ),
                          SizedBox(height: 2),
                          Text(
                            'Help other road users stay aware',
                            style: TextStyle(
                              color: AppColors.textSecondary,
                              fontSize: 10.5,
                            ),
                          ),
                        ],
                      ),
                    ),
                    IconButton(
                      onPressed: () => Navigator.of(context).pop(false),
                      tooltip: 'Close',
                      icon: const Icon(Icons.close_rounded, size: 20),
                    ),
                  ],
                ),
                const SizedBox(height: 18),
                DropdownButtonFormField<HazardType>(
                  initialValue: _type,
                  decoration: const InputDecoration(
                    labelText: 'Hazard type',
                    prefixIcon: Icon(Icons.construction_outlined, size: 20),
                  ),
                  items: [
                    for (final type in HazardType.values)
                      DropdownMenuItem(
                        value: type,
                        child: Text(type.label),
                      ),
                  ],
                  onChanged: (value) {
                    if (value != null) {
                      setState(() => _type = value);
                    }
                  },
                ),
                const SizedBox(height: 13),
                DropdownButtonFormField<HazardSeverity>(
                  initialValue: _severity,
                  decoration: const InputDecoration(
                    labelText: 'Severity',
                    prefixIcon: Icon(Icons.priority_high_rounded, size: 20),
                  ),
                  items: [
                    for (final severity in HazardSeverity.values)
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
                const SizedBox(height: 6),
                Align(
                  alignment: Alignment.centerLeft,
                  child: TextButton.icon(
                    onPressed: _capturingGps ? null : _captureGps,
                    icon: const Icon(Icons.my_location_rounded, size: 16),
                    label: Text(
                      _capturingGps
                          ? AppStrings.t('Getting GPS...', 'GPS ရယူနေသည်...')
                          : _gpsFix != null
                              ? _gpsFix!.displayLocation
                              : AppStrings.t(
                                  'Use current device GPS',
                                  'လက်ရှိ GPS တည်နေရာ သုံးမည်',
                                ),
                    ),
                  ),
                ),
                const SizedBox(height: 13),
                AppTextField(
                  controller: _descriptionController,
                  label: 'Description',
                  hint: 'What should other road users know?',
                  maxLines: 3,
                  minLines: 2,
                  textInputAction: TextInputAction.newline,
                  validator: (value) => Validators.requiredField(
                    value,
                    fieldName: 'Description',
                    minLength: 8,
                  ),
                ),
                const SizedBox(height: 14),
                const InfoBanner(
                  message:
                      'This validated form is a UI preview. No hazard is '
                      'published and no coordinates are captured.',
                  tone: BannerTone.warning,
                  icon: Icons.science_outlined,
                ),
                const SizedBox(height: 16),
                AppButton(
                  label: 'Submit hazard report',
                  icon: Icons.send_outlined,
                  isFullWidth: true,
                  onPressed: _submit,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
