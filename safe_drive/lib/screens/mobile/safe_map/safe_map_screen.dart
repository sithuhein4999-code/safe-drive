import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:material_ui/material_ui.dart';
import 'package:safe_drive/core/constants/app_colors.dart';
import 'package:safe_drive/core/constants/clay_style.dart';
import 'package:safe_drive/core/constants/sample_data.dart';
import 'package:safe_drive/core/exceptions/app_exception.dart';
import 'package:safe_drive/core/localization/app_localizations.dart';
import 'package:safe_drive/core/utils/model_style.dart';
import 'package:safe_drive/layouts/mobile_layout.dart';
import 'package:safe_drive/models/road_hazard_model.dart';
import 'package:safe_drive/services/location_service.dart';
import 'package:safe_drive/services/safe_drive_repository.dart';
import 'package:safe_drive/widgets/common/app_button.dart';
import 'package:safe_drive/widgets/common/app_card.dart';
import 'package:safe_drive/widgets/common/empty_state.dart';
import 'package:safe_drive/widgets/common/info_banner.dart';
import 'package:safe_drive/widgets/common/section_header.dart';
import 'package:safe_drive/widgets/common/status_badge.dart';
import 'package:safe_drive/widgets/mobile/hazard_list_item.dart';

/// Free real interactive map (OpenStreetMap + Satellite) centered on Taungoo.
/// Requires zero API keys and works natively on Chrome Web, Android and iOS.
class SafeMapScreen extends StatefulWidget {
  const SafeMapScreen({super.key});

  @override
  State<SafeMapScreen> createState() => _SafeMapScreenState();
}

class _SafeMapScreenState extends State<SafeMapScreen> {
  static const LatLng _taungooCenter = LatLng(18.9429, 96.4341);

  static const List<LatLng> _fallbackTaungooSpots = [
    LatLng(18.9445, 96.4320), // Bago Road, near Central Market
    LatLng(18.9570, 96.4455), // Taungoo Bypass
    LatLng(18.9388, 96.4368), // Shwe Oo Daung Road
    LatLng(18.9482, 96.4275), // Kandawgyi Road
    LatLng(18.9340, 96.4295), // Thiri Road
  ];

  final MapController _mapController = MapController();
  bool _satellite = false;
  double _zoom = 13.5;
  HazardType? _selectedType;
  List<RoadHazardModel> _hazards = SampleData.hazards;
  LocationFix? _myLocation;
  bool _locating = false;
  bool _isLive = false;

  static const List<HazardType> _filterTypes = [
    HazardType.pothole,
    HazardType.flooding,
    HazardType.roadwork,
    HazardType.fallenTree,
  ];

  @override
  void initState() {
    super.initState();
    _myLocation = SafeDriveRepository.instance.location.lastFix;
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
      // Keep sample hazards when offline.
    }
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
    if (fix != null) {
      _zoom = 15.5;
      _mapController.move(LatLng(fix.latitude, fix.longitude), _zoom);
    } else {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            content: Text(
              AppStrings.t(
                'Location permission denied or unavailable.',
                'တည်နေရာ (GPS) ခွင့်ပြုချက် မရရှိပါ။',
              ),
            ),
          ),
        );
    }
  }

  Future<void> _setPinAt(LatLng point) async {
    setState(() => _locating = true);
    final fix = await SafeDriveRepository.instance.location.setManualLocation(
      point.latitude,
      point.longitude,
    );
    if (!mounted) {
      return;
    }
    setState(() {
      _myLocation = fix;
      _locating = false;
    });
  }

  void _zoomBy(double delta) {
    final nextZoom = (_zoom + delta).clamp(5.0, 18.0);
    setState(() => _zoom = nextZoom);
    _mapController.move(_mapController.camera.center, nextZoom);
  }

  List<RoadHazardModel> get _filteredHazards {
    if (_selectedType == null) {
      return _hazards;
    }
    return _hazards
        .where((hazard) => hazard.type == _selectedType)
        .toList(growable: false);
  }

  List<Marker> _buildMarkers(List<RoadHazardModel> hazards) {
    final markers = <Marker>[];

    for (var i = 0; i < hazards.length; i++) {
      final hazard = hazards[i];
      final pos = (hazard.latitude != null && hazard.longitude != null)
          ? LatLng(hazard.latitude!, hazard.longitude!)
          : _fallbackTaungooSpots[i % _fallbackTaungooSpots.length];
      final color = ModelStyle.hazardSeverityColor(hazard.severity);

      markers.add(
        Marker(
          point: pos,
          width: 44,
          height: 44,
          child: GestureDetector(
            onTap: () => showHazardDetailsSheet(context, hazard),
            child: Tooltip(
              message: '${hazard.type.label} • ${hazard.location}',
              child: Container(
                decoration: ClayStyle.tinted(
                  color: color,
                  radius: 999,
                  depth: 0.75,
                ),
                child: Icon(
                  ModelStyle.hazardIcon(hazard.type),
                  color: Colors.white,
                  size: 20,
                ),
              ),
            ),
          ),
        ),
      );
    }

    if (_myLocation != null) {
      markers.add(
        Marker(
          point: LatLng(_myLocation!.latitude, _myLocation!.longitude),
          width: 44,
          height: 44,
          child: Tooltip(
            message: _myLocation!.displayLocation,
            child: Container(
              decoration: BoxDecoration(
                color: AppColors.info.withValues(alpha: 0.25),
                shape: BoxShape.circle,
              ),
              child: Center(
                child: Container(
                  width: 18,
                  height: 18,
                  decoration: BoxDecoration(
                    color: AppColors.info,
                    shape: BoxShape.circle,
                    border: Border.all(color: Colors.white, width: 3),
                    boxShadow: const [
                      BoxShadow(
                        color: Color(0x400B2A4A),
                        blurRadius: 6,
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      );
    }

    return markers;
  }

  @override
  Widget build(BuildContext context) {
    final hazards = _filteredHazards;
    final markers = _buildMarkers(hazards);

    return MobileLayout(
      title: AppStrings.t('Safe Map', 'ဘေးကင်းမြေပုံ'),
      subtitle: AppStrings.t(
        'Live Taungoo map • OpenStreetMap',
        'တောင်ငူ မြေပုံအစစ် • OpenStreetMap',
      ),
      selectedIndex: 1,
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 28),
        children: [
          InfoBanner(
            title: _myLocation != null
                ? (_myLocation!.isApproximate
                    ? AppStrings.t(
                        'Approximate Wi-Fi location — tap map to adjust',
                        'Wi-Fi ခန့်မှန်းတည်နေရာ — မြေပုံပေါ်နှိပ်၍ ချိန်ညှိနိုင်သည်',
                      )
                    : AppStrings.t(
                        'Location pinned',
                        'သင့်တည်နေရာ သတ်မှတ်ပြီးပါပြီ',
                      ))
                : AppStrings.t(
                    'Interactive live map ready',
                    'မြေပုံအစစ် ချိတ်ဆက်ပြီးပါပြီ',
                  ),
            message: _myLocation != null
                ? AppStrings.t(
                    'Location: ${_myLocation!.displayLocation} • Tap anywhere '
                    'on the map to move your pin.',
                    'တည်နေရာ: ${_myLocation!.displayLocation} • မြေပုံပေါ်ရှိ မိမိနေရာအတိအကျကို နှိပ်၍ ရွှေ့နိုင်သည်။',
                  )
                : AppStrings.t(
                    'Tap "Locate my device" or tap directly on your exact '
                    'location on the map.',
                    '"ကျွန်ုပ်၏ တည်နေရာရှာမည်" ကိုနှိပ်ပါ သို့မဟုတ် မြေပုံပေါ်တွင် မိမိနေရာကို တိုက်ရိုက်နှိပ်ရွေးပါ။',
                  ),
            tone: _myLocation == null
                ? BannerTone.info
                : _myLocation!.isApproximate
                    ? BannerTone.warning
                    : BannerTone.success,
            icon: Icons.map_outlined,
          ),
          const SizedBox(height: 12),
          AppButton(
            label: AppStrings.t('Locate my device', 'ကျွန်ုပ်၏ တည်နေရာရှာမည်'),
            icon: Icons.my_location_rounded,
            variant: AppButtonVariant.secondary,
            isFullWidth: true,
            isLoading: _locating,
            onPressed: _locateMe,
          ),
          const SizedBox(height: 16),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                ChoiceChip(
                  label: Text(AppStrings.t('All hazards', 'အားလုံး')),
                  selected: _selectedType == null,
                  showCheckmark: false,
                  onSelected: (_) => setState(() => _selectedType = null),
                ),
                for (final type in _filterTypes) ...[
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
          AppCard(
            padding: EdgeInsets.zero,
            radius: 24,
            child: SizedBox(
              height: 370,
              child: Stack(
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(24),
                    child: FlutterMap(
                      mapController: _mapController,
                      options: MapOptions(
                        initialCenter: _myLocation != null
                            ? LatLng(
                                _myLocation!.latitude,
                                _myLocation!.longitude,
                              )
                            : _taungooCenter,
                        initialZoom: _zoom,
                        minZoom: 5,
                        maxZoom: 18,
                        onTap: (_, point) => _setPinAt(point),
                      ),
                      children: [
                        TileLayer(
                          urlTemplate: _satellite
                              ? 'https://server.arcgisonline.com/ArcGIS/rest/services/World_Imagery/MapServer/tile/{z}/{y}/{x}'
                              : 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                          userAgentPackageName: 'com.safedrive.safe_drive',
                        ),
                        MarkerLayer(markers: markers),
                      ],
                    ),
                  ),
                  Positioned(
                    top: 12,
                    right: 12,
                    child: Material(
                      color: Colors.transparent,
                      child: InkWell(
                        onTap: () => setState(() => _satellite = !_satellite),
                        borderRadius: BorderRadius.circular(999),
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 7,
                          ),
                          decoration: ClayStyle.surface(
                            color: AppColors.surface,
                            radius: 999,
                            depth: 0.7,
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(
                                Icons.layers_outlined,
                                size: 15,
                                color: AppColors.primary,
                              ),
                              const SizedBox(width: 6),
                              Text(
                                _satellite ? 'SATELLITE' : 'STREET MAP',
                                style: const TextStyle(
                                  color: AppColors.primary,
                                  fontSize: 10.5,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                  Positioned(
                    right: 12,
                    bottom: 12,
                    child: Column(
                      children: [
                        _MapZoomButton(
                          icon: Icons.add_rounded,
                          onTap: () => _zoomBy(1),
                        ),
                        const SizedBox(height: 8),
                        _MapZoomButton(
                          icon: Icons.remove_rounded,
                          onTap: () => _zoomBy(-1),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 20),
          SectionHeader(
            title: AppStrings.t(
              'Reported hazards on map',
              'မြေပုံပေါ်ရှိ လမ်းအန္တရာယ်များ',
            ),
            subtitle: _isLive
                ? AppStrings.t(
                    'Live hazards from database',
                    'Database မှ တိုက်ရိုက်အချက်အလက်များ',
                  )
                : AppStrings.t(
                    'Tap any hazard pin to inspect details',
                    'အသေးစိတ်ကြည့်ရန် pin ကို နှိပ်ပါ',
                  ),
            trailing: StatusBadge(
              label: '${hazards.length}',
              tone: _isLive ? StatusTone.success : StatusTone.info,
              showDot: _isLive,
            ),
          ),
          const SizedBox(height: 12),
          if (hazards.isEmpty)
            AppCard(
              child: EmptyState(
                icon: Icons.check_circle_outline_rounded,
                title: AppStrings.t('No matching hazards', 'အန္တရာယ် မရှိပါ'),
                message: AppStrings.t(
                  'No hazards match this filter right now.',
                  'ရွေးချယ်ထားသော အမျိုးအစားတွင် လမ်းအန္တရာယ် မရှိပါ။',
                ),
              ),
            )
          else
            for (var i = 0; i < hazards.length; i++) ...[
              HazardListItem(hazard: hazards[i]),
              if (i != hazards.length - 1) const SizedBox(height: 10),
            ],
        ],
      ),
    );
  }
}

class _MapZoomButton extends StatelessWidget {
  const _MapZoomButton({required this.icon, required this.onTap});

  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Container(
          width: 36,
          height: 36,
          decoration: ClayStyle.surface(
            color: AppColors.surface,
            radius: 12,
            depth: 0.7,
          ),
          child: Icon(icon, size: 19, color: AppColors.primary),
        ),
      ),
    );
  }
}
