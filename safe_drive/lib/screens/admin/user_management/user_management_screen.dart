import 'package:material_ui/material_ui.dart';
import 'package:safe_drive/core/constants/api_constants.dart';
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
import 'package:safe_drive/services/safe_drive_repository.dart';
import 'package:safe_drive/widgets/admin/admin_data_table_card.dart';
import 'package:safe_drive/widgets/admin/admin_page_header.dart';
import 'package:safe_drive/widgets/admin/admin_responsive_card_grid.dart';
import 'package:safe_drive/widgets/admin/admin_stat_card.dart';
import 'package:safe_drive/widgets/common/app_card.dart';
import 'package:safe_drive/widgets/common/app_text_field.dart';
import 'package:safe_drive/widgets/common/info_banner.dart';
import 'package:safe_drive/widgets/common/status_badge.dart';

/// Administrator user directory with client-side sample filtering.
class UserManagementScreen extends StatefulWidget {
  const UserManagementScreen({super.key});

  @override
  State<UserManagementScreen> createState() => _UserManagementScreenState();
}

class _UserManagementScreenState extends State<UserManagementScreen> {
  final _searchController = TextEditingController();
  String _roleFilter = 'all';
  List<UserModel> _users = SampleData.users;
  bool _isLive = false;

  @override
  void initState() {
    super.initState();
    _loadUsers();
  }

  Future<void> _loadUsers({bool notify = false}) async {
    try {
      final live = await SafeDriveRepository.instance.fetchUsers();
      if (!mounted) {
        return;
      }
      setState(() {
        _users = live;
        _isLive = true;
      });
      if (notify) {
        _showNote('Loaded ${live.length} user(s) from database.');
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

  List<UserModel> get _filteredUsers {
    final query = _searchController.text.trim().toLowerCase();
    return _users.where((user) {
      final matchesRole = _roleFilter == 'all' ||
          user.role.apiValue == _roleFilter;
      final matchesSearch = query.isEmpty ||
          user.fullName.toLowerCase().contains(query) ||
          user.email.toLowerCase().contains(query) ||
          user.phone.toLowerCase().contains(query);
      return matchesRole && matchesSearch;
    }).toList(growable: false);
  }

  void _showNote(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> _showAddUserDialog() async {
    final formKey = GlobalKey<FormState>();
    final nameCtrl = TextEditingController();
    final emailCtrl = TextEditingController();
    final phoneCtrl = TextEditingController();
    final passCtrl = TextEditingController();
    final addressCtrl = TextEditingController();
    final licenseCtrl = TextEditingController();
    var role = UserRole.driver;
    var saving = false;

    final created = await showDialog<UserModel>(
      context: context,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              title: const Text('Add a user'),
              content: SizedBox(
                width: 440,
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
                          controller: emailCtrl,
                          label: 'Email',
                          prefixIcon: Icons.mail_outline_rounded,
                          keyboardType: TextInputType.emailAddress,
                          validator: Validators.email,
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
                          controller: passCtrl,
                          label: 'Password (8+ chars)',
                          prefixIcon: Icons.lock_outline_rounded,
                          obscureText: true,
                          validator: Validators.password,
                        ),
                        const SizedBox(height: 10),
                        DropdownButtonFormField<UserRole>(
                          initialValue: role,
                          decoration: const InputDecoration(
                            labelText: 'Role',
                            prefixIcon: Icon(Icons.badge_outlined, size: 20),
                          ),
                          items: [
                            for (final r in UserRole.values)
                              DropdownMenuItem(value: r, child: Text(r.label)),
                          ],
                          onChanged: (v) {
                            if (v != null) {
                              setDialogState(() => role = v);
                            }
                          },
                        ),
                        const SizedBox(height: 10),
                        AppTextField(
                          controller: addressCtrl,
                          label: 'Address (optional)',
                          prefixIcon: Icons.place_outlined,
                        ),
                        const SizedBox(height: 10),
                        AppTextField(
                          controller: licenseCtrl,
                          label: 'Licence number (optional)',
                          prefixIcon: Icons.credit_card_outlined,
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
                            final user =
                                await SafeDriveRepository.instance.createUser(
                              fullName: nameCtrl.text,
                              email: emailCtrl.text,
                              phone: phoneCtrl.text,
                              password: passCtrl.text,
                              role: role,
                              address: addressCtrl.text,
                              licenseNumber: licenseCtrl.text,
                            );
                            if (dialogContext.mounted) {
                              Navigator.of(dialogContext).pop(user);
                            }
                          } on AppException catch (error) {
                            setDialogState(() => saving = false);
                            _showNote(error.message);
                          }
                        },
                  child: Text(saving ? 'Saving...' : 'Create user'),
                ),
              ],
            );
          },
        );
      },
    );

    nameCtrl.dispose();
    emailCtrl.dispose();
    phoneCtrl.dispose();
    passCtrl.dispose();
    addressCtrl.dispose();
    licenseCtrl.dispose();

    if (created != null && mounted) {
      setState(() {
        _users = [created, ..._users];
        _isLive = true;
      });
      _showNote('Created user "${created.fullName}" in database.');
    }
  }

  Future<void> _setUserStatus(UserModel user, AccountStatus nextStatus) async {
    try {
      final updated = await SafeDriveRepository.instance
          .updateUserStatus(user.id, nextStatus);
      if (!mounted) {
        return;
      }
      setState(() {
        _users = _users
            .map((item) => item.id == updated.id ? updated : item)
            .toList(growable: false);
        _isLive = true;
      });
      _showNote('${updated.fullName} is now ${updated.status.label}.');
    } on AppException catch (error) {
      if (mounted) {
        _showNote(error.message);
      }
    }
  }

  String _resolveImageUrl(String path) {
    if (path.startsWith('http://') || path.startsWith('https://')) {
      return path;
    }
    final base = ApiConstants.baseUrl.replaceFirst(RegExp(r'/api/?$'), '');
    return '$base$path';
  }

  void _showUserDetails(UserModel user) {
    showDialog<void>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: Row(
            children: [
              _InitialAvatar(user: user, size: 38),
              const SizedBox(width: 11),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      user.fullName,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      user.id,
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
                  _DetailLine(label: 'Email', value: user.email),
                  _DetailLine(label: 'Phone', value: user.phone),
                  _DetailLine(label: 'Role', value: user.role.label),
                  _DetailLine(label: 'Status', value: user.status.label),
                  _DetailLine(label: 'Address', value: user.address),
                  _DetailLine(
                    label: 'Licence',
                    value: user.licenseNumber.isEmpty
                        ? 'Not recorded'
                        : user.licenseNumber,
                  ),
                  _DetailLine(
                    label: 'Joined',
                    value: DateTimeUtils.formatDate(user.createdAt),
                  ),
                  if (user.driverLicenseImageUrl.isNotEmpty ||
                      user.driverLicenseBackImageUrl.isNotEmpty) ...[
                    const SizedBox(height: 12),
                    Text(
                      AppStrings.t(
                        'Driver Licence Photos',
                        'ယာဉ်မောင်းလိုင်စင် ဓာတ်ပုံများ',
                      ),
                      style: const TextStyle(
                        color: AppColors.textPrimary,
                        fontSize: 12.5,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        if (user.driverLicenseImageUrl.isNotEmpty)
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  AppStrings.t('Front', 'အရှေ့ဘက်'),
                                  style: const TextStyle(
                                    color: AppColors.textMuted,
                                    fontSize: 10.5,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                ClipRRect(
                                  borderRadius: BorderRadius.circular(10),
                                  child: Image.network(
                                    _resolveImageUrl(
                                      user.driverLicenseImageUrl,
                                    ),
                                    height: 110,
                                    width: double.infinity,
                                    fit: BoxFit.cover,
                                    errorBuilder: (_, _, _) => const SizedBox(
                                      height: 60,
                                      child: Center(
                                        child: Icon(Icons.broken_image_outlined),
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        if (user.driverLicenseImageUrl.isNotEmpty &&
                            user.driverLicenseBackImageUrl.isNotEmpty)
                          const SizedBox(width: 10),
                        if (user.driverLicenseBackImageUrl.isNotEmpty)
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  AppStrings.t('Back', 'အနောက်ဘက်'),
                                  style: const TextStyle(
                                    color: AppColors.textMuted,
                                    fontSize: 10.5,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                ClipRRect(
                                  borderRadius: BorderRadius.circular(10),
                                  child: Image.network(
                                    _resolveImageUrl(
                                      user.driverLicenseBackImageUrl,
                                    ),
                                    height: 110,
                                    width: double.infinity,
                                    fit: BoxFit.cover,
                                    errorBuilder: (_, _, _) => const SizedBox(
                                      height: 60,
                                      child: Center(
                                        child: Icon(Icons.broken_image_outlined),
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                      ],
                    ),
                  ],
                  const SizedBox(height: 12),
                  const InfoBanner(
                    message:
                        'Account status changes are saved directly to the '
                        'Safe Drive database.',
                    tone: BannerTone.neutral,
                    icon: Icons.admin_panel_settings_outlined,
                  ),
                ],
              ),
            ),
          ),
          actions: [
            if (_isLive && user.status == AccountStatus.pending) ...[
              OutlinedButton(
                onPressed: () {
                  Navigator.of(dialogContext).pop();
                  _setUserStatus(user, AccountStatus.rejected);
                },
                style: OutlinedButton.styleFrom(
                  foregroundColor: AppColors.danger,
                ),
                child: Text(AppStrings.t('Reject', 'ငြင်းပယ်မည်')),
              ),
              FilledButton(
                onPressed: () {
                  Navigator.of(dialogContext).pop();
                  _setUserStatus(user, AccountStatus.active);
                },
                child: Text(AppStrings.t('Approve', 'အတည်ပြုမည်')),
              ),
            ] else if (_isLive) ...[
              OutlinedButton(
                onPressed: () {
                  Navigator.of(dialogContext).pop();
                  _setUserStatus(
                    user,
                    user.status == AccountStatus.active
                        ? AccountStatus.suspended
                        : AccountStatus.active,
                  );
                },
                child: Text(
                  user.status == AccountStatus.active
                      ? AppStrings.t('Suspend account', 'ယာယီပိတ်မည်')
                      : AppStrings.t('Activate account', 'ပြန်ဖွင့်မည်'),
                ),
              ),
            ],
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(),
              child: Text(AppStrings.t('Close', 'ပိတ်မည်')),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final filteredUsers = _filteredUsers;
    final totalUsers = _users.length;
    final activeUsers =
        _users.where((u) => u.status == AccountStatus.active).length;
    final pendingUsers =
        _users.where((u) => u.status == AccountStatus.pending).length;

    return AdminLayout(
      title: 'Users',
      body: ListView(
        padding: const EdgeInsets.fromLTRB(24, 24, 24, 32),
        children: [
          AdminPageHeader(
            eyebrow: AppStrings.t('Operations', 'လုပ်ငန်းဆောင်ရွက်မှု'),
            title: AppStrings.t('User management', 'အသုံးပြုသူများ စီမံခန့်ခွဲမှု'),
            subtitle: AppStrings.t(
              'Manage driver, public-user, administrator and responder '
              'accounts for the Taungoo pilot.',
              'တောင်ငူ Safe Drive ရှိ ယာဉ်မောင်း၊ ပြည်သူနှင့် စီမံခန့်ခွဲသူ အကောင့်များကို စီမံရန်။',
            ),
            actions: [
              OutlinedButton.icon(
                onPressed: () => _loadUsers(notify: true),
                icon: const Icon(Icons.refresh_rounded, size: 17),
                label: Text(AppStrings.t('Refresh', 'ပြန်စစ်')),
              ),
              FilledButton.icon(
                onPressed: _showAddUserDialog,
                icon: const Icon(Icons.person_add_alt_1_outlined, size: 17),
                label: Text(AppStrings.t('Add user', 'အသုံးပြုသူထည့်')),
              ),
            ],
          ),
          const SizedBox(height: 18),
          InfoBanner(
            title: _isLive
                ? 'Connected to Safe Drive database'
                : 'Preview sample data',
            message: _isLive
                ? 'Showing live accounts from SafeDrive.Api. Adding users and '
                    'updating statuses save directly to the database.'
                : 'Sign in as Administrator while SafeDrive.Api is running to '
                    'load and manage live database records.',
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
                title: AppStrings.t('Total users', 'စုစုပေါင်း အသုံးပြုသူ'),
                value: '$totalUsers',
                icon: Icons.group_outlined,
                accentColor: AppColors.info,
                helper: _isLive
                    ? AppStrings.t('in database', 'Database ထဲတွင်')
                    : AppStrings.t('sample records', 'နမူနာဒေတာ'),
              ),
              AdminStatCard(
                title: AppStrings.t('Active accounts', 'အသုံးပြုနေသော အကောင့်'),
                value: '$activeUsers',
                icon: Icons.verified_user_outlined,
                accentColor: AppColors.success,
                helper: AppStrings.t('verified & active', 'အတည်ပြုပြီး'),
              ),
              AdminStatCard(
                title: AppStrings.t('Pending approvals', 'အတည်ပြုရန် ကျန်'),
                value: '$pendingUsers',
                icon: Icons.hourglass_empty_rounded,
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
                final searchField = TextField(
                  controller: _searchController,
                  onChanged: (_) => setState(() {}),
                  style: const TextStyle(fontSize: 13),
                  decoration: InputDecoration(
                    hintText: 'Search name, email or phone',
                    prefixIcon: const Icon(
                      Icons.search_rounded,
                      size: 19,
                    ),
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

                final roleDropdown = _FilterDropdown(
                  icon: Icons.badge_outlined,
                  value: _roleFilter,
                  items: const {
                    'all': 'All roles',
                    'driver': 'Drivers',
                    'public_user': 'Public users',
                    'admin': 'Administrators',
                    'emergency_responder': 'Responders',
                  },
                  onChanged: (value) {
                    if (value != null) {
                      setState(() => _roleFilter = value);
                    }
                  },
                );

                if (constraints.maxWidth < 640) {
                  return Column(
                    children: [
                      searchField,
                      const SizedBox(height: 10),
                      roleDropdown,
                    ],
                  );
                }

                return Row(
                  children: [
                    Expanded(flex: 2, child: searchField),
                    const SizedBox(width: 10),
                    Expanded(child: roleDropdown),
                  ],
                );
              },
            ),
          ),
          const SizedBox(height: 16),
          AdminDataTableCard(
            title: 'User directory',
            subtitle:
                '${filteredUsers.length} ${_isLive ? 'database' : 'sample'} record'
                '${filteredUsers.length == 1 ? '' : 's'} shown',
            minWidth: 980,
            emptyTitle: 'No matching users',
            emptyMessage:
                'Try a different name, email or role filter.',
            columns: const [
              DataColumn(label: Text('User')),
              DataColumn(label: Text('Role')),
              DataColumn(label: Text('Phone')),
              DataColumn(label: Text('Status')),
              DataColumn(label: Text('Joined')),
              DataColumn(label: Text('')),
            ],
            rows: [
              for (final user in filteredUsers)
                DataRow(
                  cells: [
                    DataCell(
                      SizedBox(
                        width: 220,
                        child: Row(
                          children: [
                            _InitialAvatar(user: user),
                            const SizedBox(width: 9),
                            Expanded(
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    user.fullName,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(
                                      color: AppColors.textPrimary,
                                      fontSize: 12,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    user.email,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(
                                      color: AppColors.textMuted,
                                      fontSize: 10,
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
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: ModelStyle.roleColor(user.role)
                              .withValues(alpha: 0.09),
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Text(
                          user.role.label,
                          style: TextStyle(
                            color: ModelStyle.roleColor(user.role),
                            fontSize: 10,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ),
                    DataCell(Text(user.phone)),
                    DataCell(
                      StatusBadge(
                        label: user.status.label,
                        tone: accountStatusTone(user.status),
                      ),
                    ),
                    DataCell(Text(DateTimeUtils.formatDate(user.createdAt))),
                    DataCell(
                      IconButton(
                        onPressed: () => _showUserDetails(user),
                        tooltip: 'View user',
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
                    'Showing ${filteredUsers.length} of '
                    '${SampleData.users.length} sample users',
                    style: const TextStyle(
                      color: AppColors.textMuted,
                      fontSize: 10.5,
                    ),
                  ),
                ),
                TextButton(
                  onPressed: () => _showNote(
                    'Pagination will be server-driven with the users API.',
                  ),
                  child: const Text('Pagination preview'),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _FilterDropdown extends StatelessWidget {
  const _FilterDropdown({
    required this.icon,
    required this.value,
    required this.items,
    required this.onChanged,
  });

  final IconData icon;
  final String value;
  final Map<String, String> items;
  final ValueChanged<String?> onChanged;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 49,
      padding: const EdgeInsets.symmetric(horizontal: 12),
      decoration: BoxDecoration(
        color: AppColors.surfaceMuted,
        borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        children: [
          Icon(icon, size: 18, color: AppColors.textSecondary),
          const SizedBox(width: 8),
          Expanded(
            child: DropdownButtonHideUnderline(
              child: DropdownButton<String>(
                value: value,
                isExpanded: true,
                isDense: true,
                borderRadius: BorderRadius.circular(12),
                icon: const Icon(Icons.expand_more_rounded, size: 18),
                style: const TextStyle(
                  color: AppColors.textPrimary,
                  fontSize: 12.5,
                  fontWeight: FontWeight.w500,
                ),
                items: [
                  for (final entry in items.entries)
                    DropdownMenuItem(
                      value: entry.key,
                      child: Text(entry.value),
                    ),
                ],
                onChanged: onChanged,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _InitialAvatar extends StatelessWidget {
  const _InitialAvatar({required this.user, this.size = 32});

  final UserModel user;
  final double size;

  @override
  Widget build(BuildContext context) {
    final color = ModelStyle.roleColor(user.role);
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.11),
        borderRadius: BorderRadius.circular(size * 0.3),
      ),
      child: Center(
        child: Text(
          user.initials,
          style: TextStyle(
            color: color,
            fontSize: size * 0.32,
            fontWeight: FontWeight.w800,
          ),
        ),
      ),
    );
  }
}

class _DetailLine extends StatelessWidget {
  const _DetailLine({required this.label, required this.value});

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
            width: 74,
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
