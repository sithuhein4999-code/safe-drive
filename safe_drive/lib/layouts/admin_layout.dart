import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:safe_drive/app/app_routes.dart';
import 'package:safe_drive/core/constants/app_colors.dart';
import 'package:safe_drive/core/constants/clay_style.dart';
import 'package:safe_drive/core/constants/sample_data.dart';
import 'package:safe_drive/core/exceptions/app_exception.dart';
import 'package:safe_drive/core/localization/app_localizations.dart';
import 'package:safe_drive/core/responsive/responsive.dart';
import 'package:safe_drive/core/utils/date_time_utils.dart';
import 'package:safe_drive/services/alarm_sound.dart';
import 'package:safe_drive/services/safe_drive_repository.dart';
import 'package:safe_drive/widgets/admin/admin_sidebar.dart';

/// Responsive administrator shell with a fixed sidebar on desktop and a drawer
/// on smaller browser windows/tablets.
class AdminLayout extends StatefulWidget {
  const AdminLayout({
    super.key,
    required this.title,
    required this.body,
  });

  final String title;
  final Widget body;

  @override
  State<AdminLayout> createState() => _AdminLayoutState();
}

class _AdminLayoutState extends State<AdminLayout> {
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
  Timer? _sosPollTimer;
  List<SosAlertRecord> _activeSos = const [];
  final Set<String> _shownAlertIds = <String>{};
  bool _dialogOpen = false;

  @override
  void initState() {
    super.initState();
    if (SafeDriveRepository.instance.auth.isAuthenticated) {
      _pollActiveSos();
      _sosPollTimer = Timer.periodic(
        const Duration(seconds: 3),
        (_) => _pollActiveSos(),
      );
    }
  }

  @override
  void dispose() {
    _sosPollTimer?.cancel();
    AlarmSound.stopEmergencySiren();
    super.dispose();
  }

  Future<void> _pollActiveSos() async {
    try {
      final alerts = await SafeDriveRepository.instance.fetchActiveSosAlerts();
      if (!mounted) {
        return;
      }
      setState(() => _activeSos = alerts);
      if (alerts.isEmpty) {
        AlarmSound.stopEmergencySiren();
        return;
      }
      final newest = alerts.first;
      if (!_shownAlertIds.contains(newest.id) && !_dialogOpen) {
        _shownAlertIds.add(newest.id);
        _showLargeSosDialog(newest);
      }
    } on AppException {
      // Ignore transient network errors during background polling.
    }
  }

  Future<void> _acknowledgeSos(SosAlertRecord alert) async {
    AlarmSound.stopEmergencySiren();
    try {
      await SafeDriveRepository.instance.acknowledgeSosAlert(alert.id);
      if (!mounted) {
        return;
      }
      setState(() {
        _activeSos = _activeSos
            .where((item) => item.id != alert.id)
            .toList(growable: false);
      });
    } on AppException {
      // Handled gracefully.
    }
  }

  Future<void> _showLargeSosDialog(SosAlertRecord alert) async {
    _dialogOpen = true;
    AlarmSound.playEmergencySiren();

    await showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) {
        return AlertDialog(
          backgroundColor: const Color(0xFFFFF5F5),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(28),
            side: const BorderSide(color: AppColors.danger, width: 2.5),
          ),
          titlePadding: const EdgeInsets.fromLTRB(24, 24, 24, 8),
          contentPadding: const EdgeInsets.fromLTRB(24, 8, 24, 16),
          title: Row(
            children: [
              Container(
                width: 52,
                height: 52,
                decoration: ClayStyle.tinted(
                  color: AppColors.danger,
                  radius: 16,
                  depth: 0.9,
                ),
                child: const Icon(
                  Icons.emergency_rounded,
                  color: Colors.white,
                  size: 30,
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      AppStrings.t(
                        'EMERGENCY SOS ALARM',
                        'အရေးပေါ် SOS အချက်ပေး!',
                      ),
                      style: const TextStyle(
                        color: AppColors.danger,
                        fontSize: 20,
                        fontWeight: FontWeight.w900,
                        letterSpacing: 0.3,
                      ),
                    ),
                    Text(
                      'Reference: ${alert.id} • ${DateTimeUtils.formatTime(alert.triggeredAt)}',
                      style: const TextStyle(
                        color: AppColors.textSecondary,
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          content: SizedBox(
            width: 500,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 8),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(
                      color: AppColors.danger.withValues(alpha: 0.3),
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _SosInfoRow(
                        icon: Icons.person_rounded,
                        label: AppStrings.t('User', 'အမည်'),
                        value: '${alert.userName} (${alert.userRole})',
                      ),
                      const SizedBox(height: 10),
                      _SosInfoRow(
                        icon: Icons.phone_rounded,
                        label: AppStrings.t('Phone', 'ဖုန်း'),
                        value: alert.userPhone.isEmpty
                            ? 'Not recorded'
                            : alert.userPhone,
                      ),
                      const SizedBox(height: 10),
                      _SosInfoRow(
                        icon: Icons.place_rounded,
                        label: AppStrings.t('Location', 'တည်နေရာ'),
                        value: alert.locationName,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          actions: [
            OutlinedButton.icon(
              onPressed: AlarmSound.playEmergencySiren,
              icon: const Icon(Icons.volume_up_rounded, size: 18),
              label: Text(AppStrings.t('Replay Alarm', 'အသံပြန်ဖွင့်')),
            ),
            FilledButton.icon(
              onPressed: () {
                Navigator.of(dialogContext).pop();
                _acknowledgeSos(alert);
              },
              style: FilledButton.styleFrom(backgroundColor: AppColors.danger),
              icon: const Icon(Icons.check_circle_outline_rounded, size: 18),
              label: Text(
                AppStrings.t(
                  'Acknowledge & Silence Alarm',
                  'လက်ခံပြီး Alarm ပိတ်မည်',
                ),
              ),
            ),
          ],
        );
      },
    );

    _dialogOpen = false;
    AlarmSound.stopEmergencySiren();
  }

  static const List<AdminNavGroup> _navigationGroups = [
    AdminNavGroup(
      title: 'Overview',
      items: [
        AdminNavItem(
          label: 'Dashboard',
          icon: Icons.grid_view_rounded,
          route: AppRoutes.adminDashboard,
        ),
      ],
    ),
    AdminNavGroup(
      title: 'Operations',
      items: [
        AdminNavItem(
          label: 'Users',
          icon: Icons.people_outline_rounded,
          route: AppRoutes.adminUsers,
        ),
        AdminNavItem(
          label: 'Vehicles',
          icon: Icons.directions_car_outlined,
          route: AppRoutes.adminVehicles,
        ),
        AdminNavItem(
          label: 'Accidents',
          icon: Icons.report_gmailerrorred_rounded,
          route: AppRoutes.adminAccidents,
        ),
        AdminNavItem(
          label: 'Road hazards',
          icon: Icons.construction_rounded,
          route: AppRoutes.adminHazards,
        ),
        AdminNavItem(
          label: 'Emergency',
          icon: Icons.emergency_outlined,
          route: AppRoutes.adminEmergency,
        ),
      ],
    ),
    AdminNavGroup(
      title: 'Communication',
      items: [
        AdminNavItem(
          label: 'Notifications',
          icon: Icons.notifications_none_rounded,
          route: AppRoutes.adminNotifications,
        ),
        AdminNavItem(
          label: 'Reports',
          icon: Icons.assessment_outlined,
          route: AppRoutes.adminReports,
        ),
      ],
    ),
  ];

  String get _currentRoute =>
      ModalRoute.of(context)?.settings.name ?? AppRoutes.adminDashboard;

  void _navigate(String route) {
    _scaffoldKey.currentState?.closeDrawer();
    if (route == _currentRoute) {
      return;
    }
    Navigator.of(context).pushReplacementNamed(route);
  }

  void _logout() {
    _scaffoldKey.currentState?.closeDrawer();
    Navigator.of(context).pushNamedAndRemoveUntil(
      AppRoutes.adminLogin,
      (route) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<AppLanguage>(
      valueListenable: AppStrings.language,
      builder: (context, _, _) {
        final wide = Responsive.isDesktop(context);
        final localizedGroups = _navigationGroups
            .map(
              (group) => AdminNavGroup(
                title: AppStrings.adminNavLabel(group.title),
                items: group.items
                    .map(
                      (item) => AdminNavItem(
                        label: AppStrings.adminNavLabel(item.label),
                        icon: item.icon,
                        route: item.route,
                      ),
                    )
                    .toList(growable: false),
              ),
            )
            .toList(growable: false);
        final sidebar = AdminSidebar(
          groups: localizedGroups,
          selectedRoute: _currentRoute,
          onNavigate: _navigate,
          onLogout: _logout,
          adminName: SampleData.adminUser.fullName,
          adminRole: AppStrings.t('Administrator', 'စီမံခန့်ခွဲသူ'),
          onClose:
              wide ? null : () => _scaffoldKey.currentState?.closeDrawer(),
        );

        final content = Column(
          children: [
            _AdminTopBar(
              title: AppStrings.adminNavLabel(widget.title),
              showMenu: !wide,
              onMenu: () => _scaffoldKey.currentState?.openDrawer(),
              onNotifications: () => _navigate(AppRoutes.adminNotifications),
            ),
            if (_activeSos.isNotEmpty)
              Padding(
                padding: EdgeInsets.fromLTRB(
                  wide ? 24 : 12,
                  8,
                  wide ? 24 : 12,
                  0,
                ),
                child: InkWell(
                  onTap: () => _showLargeSosDialog(_activeSos.first),
                  borderRadius: BorderRadius.circular(18),
                  child: Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 12,
                    ),
                    decoration: ClayStyle.tinted(
                      color: AppColors.danger,
                      radius: 18,
                      depth: 0.7,
                    ),
                    child: Row(
                      children: [
                        const Icon(
                          Icons.emergency_rounded,
                          color: Colors.white,
                          size: 22,
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            'ACTIVE SOS: ${_activeSos.first.userName} at '
                            '${_activeSos.first.locationName}',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 13,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Text(
                          AppStrings.t('OPEN ALERT', 'ဖွင့်ကြည့်'),
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 11,
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            Expanded(child: widget.body),
          ],
        );

        return Scaffold(
          key: _scaffoldKey,
          backgroundColor: AppColors.background,
          drawer: wide
              ? null
              : Drawer(
                  width: 288,
                  backgroundColor: AppColors.primaryDark,
                  child: sidebar,
                ),
          body: wide
              ? Row(
                  children: [
                    Padding(
                      padding: const EdgeInsets.fromLTRB(16, 16, 0, 16),
                      child: SizedBox(width: 264, child: sidebar),
                    ),
                    Expanded(
                      child: SafeArea(bottom: false, child: content),
                    ),
                  ],
                )
              : SafeArea(bottom: false, child: content),
        );
      },
    );
  }
}

class _AdminTopBar extends StatelessWidget {
  const _AdminTopBar({
    required this.title,
    required this.showMenu,
    required this.onMenu,
    required this.onNotifications,
  });

  final String title;
  final bool showMenu;
  final VoidCallback onMenu;
  final VoidCallback onNotifications;

  @override
  Widget build(BuildContext context) {
    final showUserDetails = MediaQuery.sizeOf(context).width >= 760;

    return Padding(
      padding: EdgeInsets.fromLTRB(
        showMenu ? 12 : 24,
        14,
        showMenu ? 12 : 24,
        4,
      ),
      child: Container(
        padding: EdgeInsets.symmetric(
          horizontal: showMenu ? 10 : 18,
          vertical: 10,
        ),
        decoration: ClayStyle.surface(
          color: AppColors.surface,
          radius: 22,
          depth: 0.75,
        ),
        child: Row(
        children: [
          if (showMenu)
            IconButton(
              onPressed: onMenu,
              tooltip: 'Open navigation',
              icon: const Icon(Icons.menu_rounded, size: 22),
            ),
          if (!showMenu) ...[
            Container(
              width: 34,
              height: 34,
              decoration: ClayStyle.iconWell(
                accentColor: AppColors.primary,
                radius: 11,
              ),
              child: const Icon(
                Icons.location_city_outlined,
                size: 16,
                color: AppColors.primary,
              ),
            ),
            const SizedBox(width: 10),
          ],
          Flexible(
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  'TAUNGOO',
                  style: TextStyle(
                    color: AppColors.textMuted.withValues(alpha: 0.9),
                    fontSize: 9.5,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 0.8,
                  ),
                ),
                const SizedBox(width: 7),
                const Icon(
                  Icons.chevron_right_rounded,
                  size: 14,
                  color: AppColors.textMuted,
                ),
                const SizedBox(width: 5),
                Flexible(
                  child: Text(
                    title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: AppColors.textPrimary,
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const Spacer(),
          InkWell(
            onTap: AppStrings.toggle,
            borderRadius: BorderRadius.circular(999),
            child: Tooltip(
              message: AppStrings.switchLanguageTooltip,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                decoration: ClayStyle.surface(
                  color: AppColors.secondarySoft,
                  radius: 999,
                  depth: 0.45,
                ),
                child: Text(
                  AppStrings.languageBadge,
                  style: const TextStyle(
                    color: AppColors.primary,
                    fontSize: 10,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(width: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            decoration: BoxDecoration(
              color: AppColors.warningSoft,
              borderRadius: BorderRadius.circular(999),
            ),
            child: const Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  Icons.science_outlined,
                  size: 11,
                  color: AppColors.warning,
                ),
                SizedBox(width: 4),
                Text(
                  'Preview',
                  style: TextStyle(
                    color: AppColors.warning,
                    fontSize: 9.5,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 6),
          IconButton(
            onPressed: onNotifications,
            tooltip: 'Notifications',
            icon: Stack(
              clipBehavior: Clip.none,
              children: [
                const Icon(Icons.notifications_none_rounded, size: 20),
                Positioned(
                  right: 1,
                  top: 1,
                  child: Container(
                    width: 6,
                    height: 6,
                    decoration: BoxDecoration(
                      color: AppColors.secondary,
                      shape: BoxShape.circle,
                      border: Border.all(color: AppColors.surface, width: 1),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 4),
          Container(
            width: 1,
            height: 24,
            color: AppColors.border,
          ),
          const SizedBox(width: 10),
          Container(
            width: 34,
            height: 34,
            decoration: ClayStyle.tinted(
              color: AppColors.primary,
              radius: 12,
              depth: 0.55,
            ),
            child: Center(
              child: Text(
                SampleData.adminUser.initials,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 10.5,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
          ),
          if (showUserDetails) ...[
            const SizedBox(width: 8),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  SampleData.adminUser.fullName,
                  style: const TextStyle(
                    color: AppColors.textPrimary,
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const Text(
                  'Administrator',
                  style: TextStyle(
                    color: AppColors.textMuted,
                    fontSize: 9.5,
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
      ),
    );
  }
}

class _SosInfoRow extends StatelessWidget {
  const _SosInfoRow({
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
        Icon(icon, size: 19, color: AppColors.danger),
        const SizedBox(width: 10),
        SizedBox(
          width: 74,
          child: Text(
            label,
            style: const TextStyle(
              color: AppColors.textMuted,
              fontSize: 12.5,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
        Expanded(
          child: Text(
            value,
            style: const TextStyle(
              color: AppColors.textPrimary,
              fontSize: 13.5,
              fontWeight: FontWeight.w800,
              height: 1.35,
            ),
          ),
        ),
      ],
    );
  }
}
