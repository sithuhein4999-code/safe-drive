import 'package:material_ui/material_ui.dart';
import 'package:safe_drive/core/constants/app_colors.dart';
import 'package:safe_drive/core/constants/app_constants.dart';
import 'package:safe_drive/core/constants/clay_style.dart';
import 'package:safe_drive/core/constants/sample_data.dart';
import 'package:safe_drive/core/exceptions/app_exception.dart';
import 'package:safe_drive/core/localization/app_localizations.dart';
import 'package:safe_drive/layouts/mobile_layout.dart';
import 'package:safe_drive/services/location_service.dart';
import 'package:safe_drive/services/safe_drive_repository.dart';
import 'package:safe_drive/widgets/common/app_button.dart';
import 'package:safe_drive/widgets/common/app_card.dart';
import 'package:safe_drive/widgets/common/app_text_field.dart';
import 'package:safe_drive/widgets/common/empty_state.dart';
import 'package:safe_drive/widgets/common/info_banner.dart';
import 'package:safe_drive/widgets/common/section_header.dart';
import 'package:safe_drive/widgets/common/status_badge.dart';

/// Directory preview of Taungoo hospitals and emergency clinics.
///
/// No live GPS distance or direct phone dialling is performed in this preview.
class NearbyHospitalsScreen extends StatefulWidget {
  const NearbyHospitalsScreen({super.key});

  @override
  State<NearbyHospitalsScreen> createState() => _NearbyHospitalsScreenState();
}

class _NearbyHospitalsScreenState extends State<NearbyHospitalsScreen> {
  final TextEditingController _searchController = TextEditingController();
  String _selectedFilter = 'All';
  List<HospitalRecord> _hospitals = SampleData.nearbyHospitals;
  bool _isLive = false;
  LocationFix? _myLocation;
  bool _locating = false;

  // Approximate Taungoo coordinates for distance calculation when GPS is active
  static const Map<String, (double, double)> _hospitalCoords = {
    'HSP-01': (18.9429, 96.4341),
    'HSP-02': (18.9385, 96.4310),
    'HSP-03': (18.9462, 96.4285),
    'HSP-04': (18.9510, 96.4412),
    'HSP-05': (18.9620, 96.4490),
  };

  @override
  void initState() {
    super.initState();
    _myLocation = SafeDriveRepository.instance.location.lastFix;
    _loadLiveHospitals();
  }

  Future<void> _locateMe() async {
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

  double? _distanceTo(HospitalRecord hospital) {
    final fix = _myLocation;
    if (fix == null) {
      return null;
    }
    final coords = _hospitalCoords[hospital.id] ?? (18.9429, 96.4341);
    return fix.distanceKmTo(coords.$1, coords.$2);
  }

  Future<void> _loadLiveHospitals() async {
    try {
      final live = await SafeDriveRepository.instance.fetchHospitals();
      if (!mounted || live.isEmpty) {
        return;
      }
      setState(() {
        _hospitals = live;
        _isLive = true;
      });
    } on AppException {
      // Keep sample directory when backend is offline.
    }
  }

  static const List<String> _filters = [
    'All',
    '24/7 Emergency',
    'General',
    'Clinic',
  ];

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  List<HospitalRecord> get _filteredHospitals {
    final query = _searchController.text.trim().toLowerCase();
    return _hospitals.where((hospital) {
      final matchesFilter = _selectedFilter == 'All' ||
          hospital.category == _selectedFilter;
      final matchesQuery = query.isEmpty ||
          hospital.name.toLowerCase().contains(query) ||
          hospital.address.toLowerCase().contains(query) ||
          hospital.services.any((s) => s.toLowerCase().contains(query));
      return matchesFilter && matchesQuery;
    }).toList(growable: false);
  }

  void _showPreviewNotice(BuildContext context, String action) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(
            '$action will be enabled once live GPS and verified Taungoo '
            'medical contacts are connected.',
          ),
        ),
      );
  }

  void _showHospitalDetails(HospitalRecord hospital) {
    final accent =
        hospital.isEmergencyReady ? AppColors.danger : AppColors.teal;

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
                        width: 48,
                        height: 48,
                        decoration: ClayStyle.iconWell(
                          accentColor: accent,
                          radius: 16,
                        ),
                        child: Icon(
                          Icons.local_hospital_rounded,
                          color: accent,
                          size: 24,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              hospital.name,
                              style: const TextStyle(
                                color: AppColors.textPrimary,
                                fontSize: 17,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                            const SizedBox(height: 5),
                            StatusBadge(
                              label: hospital.category,
                              tone: hospital.isEmergencyReady
                                  ? StatusTone.danger
                                  : StatusTone.info,
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  _InfoRow(
                    icon: Icons.place_outlined,
                    label: 'Address',
                    value: hospital.address,
                  ),
                  const SizedBox(height: 10),
                  _InfoRow(
                    icon: Icons.schedule_rounded,
                    label: 'Hours',
                    value: hospital.hours,
                  ),
                  const SizedBox(height: 14),
                  const Text(
                    'AVAILABLE SERVICES',
                    style: TextStyle(
                      color: AppColors.textMuted,
                      fontSize: 10.5,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 0.7,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      for (final service in hospital.services)
                        StatusBadge(
                          label: service,
                          tone: StatusTone.neutral,
                          showDot: false,
                        ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  InfoBanner(
                    message: hospital.note,
                    tone: BannerTone.warning,
                    icon: Icons.info_outline_rounded,
                  ),
                  const SizedBox(height: 18),
                  Row(
                    children: [
                      Expanded(
                        child: AppButton(
                          label: 'Directions',
                          icon: Icons.directions_outlined,
                          variant: AppButtonVariant.secondary,
                          onPressed: () {
                            Navigator.of(sheetContext).pop();
                            _showPreviewNotice(context, 'Hospital directions');
                          },
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: AppButton(
                          label: 'Contact',
                          icon: Icons.call_outlined,
                          variant: AppButtonVariant.primary,
                          onPressed: () {
                            Navigator.of(sheetContext).pop();
                            _showPreviewNotice(context, 'Direct calling');
                          },
                        ),
                      ),
                    ],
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
    final hospitals = _filteredHospitals;

    return MobileLayout(
      title: AppStrings.t('Nearby Hospitals', 'အနီးဆုံး ဆေးရုံများ'),
      subtitle: AppStrings.t(
        'Taungoo medical directory preview',
        'တောင်ငူ ဆေးရုံနှင့် ဆေးခန်းလမ်းညွှန်',
      ),
      showBackButton: true,
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 28),
        children: [
          InfoBanner(
            title: _isLive
                ? AppStrings.t(
                    'Connected to Safe Drive database',
                    'Database နှင့် ချိတ်ဆက်ပြီး',
                  )
                : AppStrings.t(
                    'Sample hospital directory',
                    'နမူနာ ဆေးရုံလမ်းညွှန်',
                  ),
            message: _isLive
                ? AppStrings.t(
                    'Loaded Taungoo medical facilities directly from '
                    'SafeDrive.Api.',
                    'တောင်ငူမြို့နယ်ရှိ ဆေးရုံနှင့် ဆေးခန်းများကို database မှ တိုက်ရိုက်ပြသနေပါသည်။',
                  )
                : AppStrings.t(
                    'Live GPS distance and verified emergency phone numbers '
                    'are not connected in this preview.',
                    'API မချိတ်ရသေးသဖြင့် နမူနာစာရင်းကို ပြသနေပါသည်။',
                  ),
            tone: _isLive ? BannerTone.success : BannerTone.warning,
            icon: _isLive
                ? Icons.cloud_done_outlined
                : Icons.local_hospital_outlined,
          ),
          const SizedBox(height: 12),
          AppButton(
            label: _myLocation != null
                ? AppStrings.t(
                    '${_myLocation!.displayLocation} • Refresh',
                    '${_myLocation!.displayLocation} • ပြန်ရှာမည်',
                  )
                : AppStrings.t(
                    'Use my GPS to calculate distance',
                    'ကျွန်ုပ်၏ GPS ဖြင့် အကွာအဝေး တွက်မည်',
                  ),
            icon: Icons.my_location_rounded,
            variant: AppButtonVariant.secondary,
            isFullWidth: true,
            isLoading: _locating,
            onPressed: _locateMe,
          ),
          const SizedBox(height: 14),
          AppTextField(
            controller: _searchController,
            hint: 'Search hospital, road or service...',
            prefixIcon: Icons.search_rounded,
            onChanged: (_) => setState(() {}),
            suffixIcon: _searchController.text.isEmpty
                ? null
                : IconButton(
                    onPressed: () {
                      _searchController.clear();
                      setState(() {});
                    },
                    tooltip: 'Clear search',
                    icon: const Icon(Icons.close_rounded, size: 18),
                  ),
          ),
          const SizedBox(height: 12),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                for (var index = 0; index < _filters.length; index++) ...[
                  if (index > 0) const SizedBox(width: 8),
                  ChoiceChip(
                    label: Text(_filters[index]),
                    selected: _selectedFilter == _filters[index],
                    showCheckmark: false,
                    onSelected: (_) {
                      setState(() => _selectedFilter = _filters[index]);
                    },
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(height: 18),
          SectionHeader(
            title: AppStrings.t(
              'Medical facilities in Taungoo',
              'တောင်ငူမြို့နယ်ရှိ ဆေးရုံ/ဆေးခန်းများ',
            ),
            subtitle: AppStrings.t(
              '${hospitals.length} sample listings',
              'စုစုပေါင်း ${hospitals.length} ခု',
            ),
          ),
          const SizedBox(height: 12),
          if (hospitals.isEmpty)
            AppCard(
              child: EmptyState(
                icon: Icons.local_hospital_outlined,
                title: 'No matching facilities',
                message:
                    'Try clearing your search or selecting another category.',
                action: AppButton(
                  label: 'Reset filters',
                  variant: AppButtonVariant.secondary,
                  onPressed: () {
                    _searchController.clear();
                    setState(() => _selectedFilter = 'All');
                  },
                ),
              ),
            )
          else
            for (var index = 0; index < hospitals.length; index++) ...[
              _HospitalCard(
                hospital: hospitals[index],
                distanceKm: _distanceTo(hospitals[index]),
                onTap: () => _showHospitalDetails(hospitals[index]),
              ),
              if (index != hospitals.length - 1) const SizedBox(height: 12),
            ],
        ],
      ),
    );
  }
}

class _HospitalCard extends StatelessWidget {
  const _HospitalCard({
    required this.hospital,
    required this.onTap,
    this.distanceKm,
  });

  final HospitalRecord hospital;
  final VoidCallback onTap;
  final double? distanceKm;

  @override
  Widget build(BuildContext context) {
    final accent =
        hospital.isEmergencyReady ? AppColors.danger : AppColors.teal;

    return AppCard(
      onTap: onTap,
      padding: const EdgeInsets.all(15),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 46,
            height: 46,
            decoration: ClayStyle.iconWell(accentColor: accent, radius: 15),
            child: Icon(
              Icons.local_hospital_rounded,
              color: accent,
              size: 22,
            ),
          ),
          const SizedBox(width: 13),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Text(
                        hospital.name,
                        style: const TextStyle(
                          color: AppColors.textPrimary,
                          fontSize: 14.5,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    StatusBadge(
                      label: hospital.isEmergencyReady ? '24/7' : 'Clinic',
                      tone: hospital.isEmergencyReady
                          ? StatusTone.danger
                          : StatusTone.info,
                      showDot: hospital.isEmergencyReady,
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  hospital.address,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: 12,
                    height: 1.4,
                  ),
                ),
                const SizedBox(height: 6),
                Row(
                  children: [
                    const Icon(
                      Icons.schedule_rounded,
                      size: 13,
                      color: AppColors.textMuted,
                    ),
                    const SizedBox(width: 4),
                    Expanded(
                      child: Text(
                        distanceKm != null
                            ? '${distanceKm!.toStringAsFixed(1)} km away • ${hospital.hours}'
                            : hospital.hours,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: AppColors.textMuted,
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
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

class _InfoRow extends StatelessWidget {
  const _InfoRow({
    required this.icon,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 17, color: AppColors.textSecondary),
        const SizedBox(width: 10),
        SizedBox(
          width: 68,
          child: Text(
            label,
            style: const TextStyle(
              color: AppColors.textMuted,
              fontSize: 12,
            ),
          ),
        ),
        Expanded(
          child: Text(
            value,
            style: const TextStyle(
              color: AppColors.textPrimary,
              fontSize: 12.5,
              fontWeight: FontWeight.w600,
              height: 1.4,
            ),
          ),
        ),
      ],
    );
  }
}
