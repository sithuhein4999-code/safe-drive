import 'package:material_ui/material_ui.dart';
import 'package:safe_drive/core/constants/app_colors.dart';
import 'package:safe_drive/core/constants/app_constants.dart';
import 'package:safe_drive/core/constants/sample_data.dart';
import 'package:safe_drive/core/exceptions/app_exception.dart';
import 'package:safe_drive/core/localization/app_localizations.dart';
import 'package:safe_drive/core/utils/date_time_utils.dart';
import 'package:safe_drive/core/utils/model_style.dart';
import 'package:safe_drive/core/utils/validators.dart';
import 'package:safe_drive/layouts/admin_layout.dart';
import 'package:safe_drive/models/user_model.dart';
import 'package:safe_drive/models/vehicle_model.dart';
import 'package:safe_drive/services/safe_drive_repository.dart';
import 'package:safe_drive/widgets/admin/admin_data_table_card.dart';
import 'package:safe_drive/widgets/admin/admin_page_header.dart';
import 'package:safe_drive/widgets/admin/admin_responsive_card_grid.dart';
import 'package:safe_drive/widgets/admin/admin_stat_card.dart';
import 'package:safe_drive/widgets/common/app_card.dart';
import 'package:safe_drive/widgets/common/app_text_field.dart';
import 'package:safe_drive/widgets/common/info_banner.dart';
import 'package:safe_drive/widgets/common/status_badge.dart';

/// Administrator vehicle registry using shared VehicleModel data.
class VehicleManagementScreen extends StatefulWidget {
  const VehicleManagementScreen({super.key});

  @override
  State<VehicleManagementScreen> createState() =>
      _VehicleManagementScreenState();
}

class _VehicleManagementScreenState extends State<VehicleManagementScreen> {
  final _searchController = TextEditingController();
  String _statusFilter = 'all';
  List<VehicleModel> _vehicles = SampleData.vehicles;
  List<UserModel> _owners = SampleData.users;
  bool _isLive = false;

  @override
  void initState() {
    super.initState();
    _loadVehicles();
  }

  Future<void> _loadVehicles({bool notify = false}) async {
    try {
      final live = await SafeDriveRepository.instance.fetchVehicles();
      List<UserModel> owners = _owners;
      try {
        owners = await SafeDriveRepository.instance.fetchUsers();
      } on AppException {
        // Optional owner list lookup.
      }
      if (!mounted) {
        return;
      }
      setState(() {
        _vehicles = live;
        _owners = owners;
        _isLive = true;
      });
      if (notify) {
        _showNote('Loaded ${live.length} vehicle(s) from database.');
      }
    } on AppException catch (error) {
      if (notify && mounted) {
        _showNote(error.message);
      }
    }
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  List<VehicleModel> get _filteredVehicles {
    final query = _searchController.text.trim().toLowerCase();
    return _vehicles.where((vehicle) {
      final matchesStatus = _statusFilter == 'all' ||
          vehicle.status.name == _statusFilter;
      final matchesSearch = query.isEmpty ||
          vehicle.make.toLowerCase().contains(query) ||
          vehicle.model.toLowerCase().contains(query) ||
          vehicle.registrationNumber.toLowerCase().contains(query) ||
          vehicle.ownerName.toLowerCase().contains(query);
      return matchesStatus && matchesSearch;
    }).toList(growable: false);
  }

  void _showNote(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> _showAddVehicleDialog() async {
    final formKey = GlobalKey<FormState>();
    final plateCtrl = TextEditingController();
    final makeCtrl = TextEditingController();
    final modelCtrl = TextEditingController();
    final yearCtrl = TextEditingController(text: '${DateTime.now().year}');
    final colorCtrl = TextEditingController();
    var type = VehicleType.car;
    String? ownerId = _owners.isNotEmpty ? _owners.first.id : null;
    var saving = false;

    final created = await showDialog<VehicleModel>(
      context: context,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              title: const Text('Register a vehicle'),
              content: SizedBox(
                width: 440,
                child: SingleChildScrollView(
                  child: Form(
                    key: formKey,
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        AppTextField(
                          controller: plateCtrl,
                          label: 'Registration plate (e.g. BGO-4K-9910)',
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
                          label: 'Model (e.g. Vitz, Click 125i)',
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
                        if (_owners.isNotEmpty) ...[
                          const SizedBox(height: 10),
                          DropdownButtonFormField<String>(
                            initialValue: ownerId,
                            decoration: const InputDecoration(
                              labelText: 'Owner',
                              prefixIcon:
                                  Icon(Icons.person_outline_rounded, size: 20),
                            ),
                            items: [
                              for (final owner in _owners)
                                DropdownMenuItem(
                                  value: owner.id,
                                  child: Text(owner.fullName),
                                ),
                            ],
                            onChanged: (v) {
                              setDialogState(() => ownerId = v);
                            },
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
                            final vehicle = await SafeDriveRepository.instance
                                .createVehicle(
                              registrationNumber: plateCtrl.text,
                              make: makeCtrl.text,
                              model: modelCtrl.text,
                              year: int.tryParse(yearCtrl.text.trim()) ??
                                  DateTime.now().year,
                              type: type,
                              color: colorCtrl.text,
                              ownerId: ownerId,
                            );
                            if (dialogContext.mounted) {
                              Navigator.of(dialogContext).pop(vehicle);
                            }
                          } on AppException catch (error) {
                            setDialogState(() => saving = false);
                            _showNote(error.message);
                          }
                        },
                  child: Text(saving ? 'Saving...' : 'Register vehicle'),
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
        _vehicles = [created, ..._vehicles];
        _isLive = true;
      });
      _showNote('Registered ${created.registrationNumber} in database.');
    }
  }

  Future<void> _updateVehicleStatus(
    VehicleModel vehicle,
    VehicleStatus nextStatus,
  ) async {
    try {
      final updated = await SafeDriveRepository.instance
          .updateVehicleStatus(vehicle.id, nextStatus);
      if (!mounted) {
        return;
      }
      setState(() {
        _vehicles = _vehicles
            .map((v) => v.id == updated.id ? updated : v)
            .toList(growable: false);
        _isLive = true;
      });
      _showNote(
        '${updated.registrationNumber} marked ${updated.status.label}.',
      );
    } on AppException catch (error) {
      if (mounted) {
        _showNote(error.message);
      }
    }
  }

  Future<void> _deleteVehicle(VehicleModel vehicle) async {
    try {
      await SafeDriveRepository.instance.deleteVehicle(vehicle.id);
      if (!mounted) {
        return;
      }
      setState(() {
        _vehicles = _vehicles
            .where((v) => v.id != vehicle.id)
            .toList(growable: false);
      });
      _showNote('Removed ${vehicle.registrationNumber} from database.');
    } on AppException catch (error) {
      if (mounted) {
        _showNote(error.message);
      }
    }
  }

  void _showVehicleDetails(VehicleModel vehicle) {
    final color = ModelStyle.vehicleTypeColor(vehicle.type);
    showDialog<void>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: Row(
            children: [
              Container(
                width: 38,
                height: 38,
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.11),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(
                  ModelStyle.vehicleIcon(vehicle.type),
                  color: color,
                  size: 19,
                ),
              ),
              const SizedBox(width: 11),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      vehicle.displayName,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      vehicle.registrationNumber,
                      style: const TextStyle(
                        color: AppColors.textMuted,
                        fontSize: 10.5,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          content: SizedBox(
            width: 430,
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _VehicleDetail(label: 'Owner', value: vehicle.ownerName),
                  _VehicleDetail(label: 'Type', value: vehicle.type.label),
                  _VehicleDetail(label: 'Year', value: '${vehicle.year}'),
                  _VehicleDetail(label: 'Colour', value: vehicle.color),
                  _VehicleDetail(label: 'Status', value: vehicle.status.label),
                  _VehicleDetail(
                    label: 'Registered',
                    value: DateTimeUtils.formatDate(vehicle.createdAt),
                  ),
                  const SizedBox(height: 12),
                  const InfoBanner(
                    message:
                        'Approval, suspension and deletion save directly to '
                        'the Safe Drive database.',
                    tone: BannerTone.neutral,
                    icon: Icons.verified_user_outlined,
                  ),
                ],
              ),
            ),
          ),
          actions: [
            if (_isLive) ...[
              TextButton(
                onPressed: () {
                  Navigator.of(dialogContext).pop();
                  _deleteVehicle(vehicle);
                },
                style: TextButton.styleFrom(foregroundColor: AppColors.danger),
                child: const Text('Delete'),
              ),
              OutlinedButton(
                onPressed: () {
                  Navigator.of(dialogContext).pop();
                  _updateVehicleStatus(
                    vehicle,
                    vehicle.status == VehicleStatus.active
                        ? VehicleStatus.suspended
                        : VehicleStatus.active,
                  );
                },
                child: Text(
                  vehicle.status == VehicleStatus.active
                      ? 'Suspend'
                      : 'Approve',
                ),
              ),
            ],
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(),
              child: const Text('Close'),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final filteredVehicles = _filteredVehicles;
    final totalVehicles = _vehicles.length;
    final activeVehicles =
        _vehicles.where((v) => v.status == VehicleStatus.active).length;
    final pendingVehicles =
        _vehicles.where((v) => v.status == VehicleStatus.pending).length;

    return AdminLayout(
      title: 'Vehicles',
      body: ListView(
        padding: const EdgeInsets.fromLTRB(24, 24, 24, 32),
        children: [
          AdminPageHeader(
            eyebrow: AppStrings.t('Operations', 'လုပ်ငန်းဆောင်ရွက်မှု'),
            title: AppStrings.t('Vehicle management', 'ယာဉ်များ စီမံခန့်ခွဲမှု'),
            subtitle: AppStrings.t(
              'Review registered cars, motorcycles, buses and commercial '
              'vehicles in the pilot area.',
              'တောင်ငူမြို့နယ်ရှိ မှတ်ပုံတင်ယာဉ်များကို စစ်ဆေးစီမံရန်။',
            ),
            actions: [
              OutlinedButton.icon(
                onPressed: () => _loadVehicles(notify: true),
                icon: const Icon(Icons.refresh_rounded, size: 17),
                label: Text(AppStrings.t('Refresh', 'ပြန်စစ်')),
              ),
              FilledButton.icon(
                onPressed: _showAddVehicleDialog,
                icon: const Icon(Icons.add_road_rounded, size: 17),
                label: Text(AppStrings.t('Add vehicle', 'ယာဉ်အသစ်ထည့်')),
              ),
            ],
          ),
          const SizedBox(height: 18),
          InfoBanner(
            title: _isLive
                ? 'Connected to Safe Drive database'
                : 'Preview sample data',
            message: _isLive
                ? 'Showing live vehicle records from SafeDrive.Api. Adding, '
                    'approving, suspending and deleting save directly to the '
                    'database.'
                : 'Sign in as Administrator while SafeDrive.Api is running to '
                    'manage live vehicle records.',
            tone: _isLive ? BannerTone.success : BannerTone.warning,
            icon: _isLive
                ? Icons.cloud_done_outlined
                : Icons.science_outlined,
          ),
          const SizedBox(height: 18),
          AdminResponsiveCardGrid(
            childHeight: 158,
            children: [
              AdminStatCard(
                title: AppStrings.t('Registered vehicles', 'မှတ်ပုံတင် ယာဉ်များ'),
                value: '$totalVehicles',
                icon: Icons.directions_car_outlined,
                accentColor: AppColors.teal,
                helper: _isLive
                    ? AppStrings.t('in database', 'Database ထဲတွင်')
                    : AppStrings.t('sample records', 'နမူနာဒေတာ'),
              ),
              AdminStatCard(
                title: AppStrings.t('Active vehicles', 'အတည်ပြုပြီး ယာဉ်များ'),
                value: '$activeVehicles',
                icon: Icons.check_circle_outline_rounded,
                accentColor: AppColors.success,
                helper: AppStrings.t('eligible to drive', 'မောင်းနှင်ခွင့်ရှိ'),
              ),
              AdminStatCard(
                title: AppStrings.t('Pending verification', 'စစ်ဆေးရန် ကျန်'),
                value: '$pendingVehicles',
                icon: Icons.fact_check_outlined,
                accentColor: AppColors.warning,
                helper: AppStrings.t('needs review', 'စစ်ဆေးရန်လို'),
              ),
            ],
          ),
          const SizedBox(height: 16),
          AppCard(
            padding: const EdgeInsets.all(12),
            child: LayoutBuilder(
              builder: (context, constraints) {
                final search = TextField(
                  controller: _searchController,
                  onChanged: (_) => setState(() {}),
                  style: const TextStyle(fontSize: 13),
                  decoration: InputDecoration(
                    hintText: 'Search plate, owner, make or model',
                    prefixIcon: const Icon(Icons.search_rounded, size: 19),
                    suffixIcon: _searchController.text.isEmpty
                        ? null
                        : IconButton(
                            tooltip: 'Clear search',
                            onPressed: () {
                              _searchController.clear();
                              setState(() {});
                            },
                            icon: const Icon(Icons.close_rounded, size: 17),
                          ),
                  ),
                );

                final statusFilter = Container(
                  height: 49,
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  decoration: BoxDecoration(
                    color: AppColors.surfaceMuted,
                    borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
                    border: Border.all(color: AppColors.border),
                  ),
                  child: Row(
                    children: [
                      const Icon(
                        Icons.tune_rounded,
                        size: 18,
                        color: AppColors.textSecondary,
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: DropdownButtonHideUnderline(
                          child: DropdownButton<String>(
                            value: _statusFilter,
                            isDense: true,
                            isExpanded: true,
                            borderRadius: BorderRadius.circular(12),
                            icon:
                                const Icon(Icons.expand_more_rounded, size: 18),
                            style: const TextStyle(
                              color: AppColors.textPrimary,
                              fontSize: 12.5,
                              fontWeight: FontWeight.w500,
                            ),
                            items: const [
                              DropdownMenuItem(
                                value: 'all',
                                child: Text('All statuses'),
                              ),
                              DropdownMenuItem(
                                value: 'active',
                                child: Text('Active'),
                              ),
                              DropdownMenuItem(
                                value: 'pending',
                                child: Text('Pending'),
                              ),
                              DropdownMenuItem(
                                value: 'suspended',
                                child: Text('Suspended'),
                              ),
                            ],
                            onChanged: (value) {
                              if (value != null) {
                                setState(() => _statusFilter = value);
                              }
                            },
                          ),
                        ),
                      ),
                    ],
                  ),
                );

                if (constraints.maxWidth < 640) {
                  return Column(
                    children: [
                      search,
                      const SizedBox(height: 10),
                      statusFilter,
                    ],
                  );
                }

                return Row(
                  children: [
                    Expanded(flex: 2, child: search),
                    const SizedBox(width: 10),
                    Expanded(child: statusFilter),
                  ],
                );
              },
            ),
          ),
          const SizedBox(height: 16),
          AdminDataTableCard(
            title: 'Vehicle registry',
            subtitle:
                '${filteredVehicles.length} ${_isLive ? 'database' : 'sample'} record'
                '${filteredVehicles.length == 1 ? '' : 's'} shown',
            minWidth: 1000,
            emptyTitle: 'No matching vehicles',
            emptyMessage: 'Try another plate, owner or status filter.',
            columns: const [
              DataColumn(label: Text('Vehicle')),
              DataColumn(label: Text('Registration')),
              DataColumn(label: Text('Owner')),
              DataColumn(label: Text('Type')),
              DataColumn(label: Text('Status')),
              DataColumn(label: Text('Added')),
              DataColumn(label: Text('')),
            ],
            rows: [
              for (final vehicle in filteredVehicles)
                DataRow(
                  cells: [
                    DataCell(
                      SizedBox(
                        width: 190,
                        child: Row(
                          children: [
                            Container(
                              width: 30,
                              height: 30,
                              decoration: BoxDecoration(
                                color: ModelStyle.vehicleTypeColor(vehicle.type)
                                    .withValues(alpha: 0.1),
                                borderRadius: BorderRadius.circular(9),
                              ),
                              child: Icon(
                                ModelStyle.vehicleIcon(vehicle.type),
                                size: 16,
                                color: ModelStyle.vehicleTypeColor(
                                  vehicle.type,
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    vehicle.displayName,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(
                                      color: AppColors.textPrimary,
                                      fontSize: 11.5,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                  const SizedBox(height: 1),
                                  Text(
                                    '${vehicle.year} • ${vehicle.color}',
                                    style: const TextStyle(
                                      color: AppColors.textMuted,
                                      fontSize: 9.5,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    DataCell(
                      Text(
                        vehicle.registrationNumber,
                        style: const TextStyle(
                          color: AppColors.primary,
                          fontSize: 11.5,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    DataCell(
                      SizedBox(
                        width: 140,
                        child: Text(
                          vehicle.ownerName,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ),
                    DataCell(
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: ModelStyle.vehicleTypeColor(vehicle.type)
                              .withValues(alpha: 0.09),
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Text(
                          vehicle.type.label,
                          style: TextStyle(
                            color: ModelStyle.vehicleTypeColor(vehicle.type),
                            fontSize: 10,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ),
                    DataCell(
                      StatusBadge(
                        label: vehicle.status.label,
                        tone: vehicleStatusTone(vehicle.status),
                      ),
                    ),
                    DataCell(Text(DateTimeUtils.formatDate(vehicle.createdAt))),
                    DataCell(
                      IconButton(
                        onPressed: () => _showVehicleDetails(vehicle),
                        tooltip: 'View vehicle',
                        icon: const Icon(
                          Icons.visibility_outlined,
                          size: 18,
                        ),
                      ),
                    ),
                  ],
                ),
            ],
            footer: Row(
              children: [
                Expanded(
                  child: Text(
                    'Showing ${filteredVehicles.length} of '
                    '${SampleData.vehicles.length} sample vehicles',
                    style: const TextStyle(
                      color: AppColors.textMuted,
                      fontSize: 10.5,
                    ),
                  ),
                ),
                TextButton(
                  onPressed: () => _showNote(
                    'Vehicle history export will be provided by the reports '
                    'API.',
                  ),
                  child: const Text('Export registry'),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _VehicleDetail extends StatelessWidget {
  const _VehicleDetail({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 84,
            child: Text(
              label,
              style: const TextStyle(
                color: AppColors.textMuted,
                fontSize: 11.5,
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(
                color: AppColors.textPrimary,
                fontSize: 12,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
