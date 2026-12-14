import 'package:material_ui/material_ui.dart';
import 'package:safe_drive/app/app_routes.dart';
import 'package:safe_drive/core/constants/app_colors.dart';
import 'package:safe_drive/core/constants/clay_style.dart';
import 'package:safe_drive/core/localization/app_localizations.dart';
import 'package:safe_drive/core/responsive/breakpoints.dart';

/// Shared shell for the driver/public-user mobile experience.
class MobileLayout extends StatelessWidget {
  const MobileLayout({
    super.key,
    required this.title,
    required this.body,
    this.subtitle,
    this.selectedIndex,
    this.actions = const [],
    this.showBackButton = false,
    this.showNotificationAction = true,
    this.floatingActionButton,
  });

  final String title;
  final String? subtitle;
  final Widget body;
  final int? selectedIndex;
  final List<Widget> actions;
  final bool showBackButton;
  final bool showNotificationAction;
  final Widget? floatingActionButton;

  static const List<String> _tabRoutes = [
    AppRoutes.home,
    AppRoutes.safeMap,
    AppRoutes.accidentReport,
    AppRoutes.roadHazard,
    AppRoutes.profile,
  ];

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<AppLanguage>(
      valueListenable: AppStrings.language,
      builder: (context, _, _) {
        return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        automaticallyImplyLeading: false,
        toolbarHeight: subtitle == null ? 58 : 64,
        titleSpacing: showBackButton ? 0 : 20,
        leading: showBackButton
            ? IconButton(
                onPressed: () => Navigator.of(context).maybePop(),
                tooltip: 'Back',
                icon: const Icon(Icons.arrow_back_rounded, size: 21),
              )
            : null,
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              title,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            if (subtitle != null)
              Text(
                subtitle!,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  color: AppColors.textSecondary,
                  fontSize: 10.5,
                  fontWeight: FontWeight.w500,
                ),
              ),
          ],
        ),
        actions: [
          ...actions,
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 12),
            child: InkWell(
              onTap: AppStrings.toggle,
              borderRadius: BorderRadius.circular(999),
              child: Tooltip(
                message: AppStrings.switchLanguageTooltip,
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                  decoration: ClayStyle.surface(
                    color: AppColors.secondarySoft,
                    radius: 999,
                    depth: 0.45,
                  ),
                  child: Text(
                    AppStrings.languageBadge,
                    style: const TextStyle(
                      color: AppColors.primary,
                      fontSize: 10.5,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
              ),
            ),
          ),
          if (showNotificationAction)
            IconButton(
              tooltip: 'Traffic announcements',
              onPressed: () {
                Navigator.of(context)
                    .pushNamed(AppRoutes.trafficAnnouncements);
              },
              icon: Stack(
                clipBehavior: Clip.none,
                children: [
                  const Icon(Icons.notifications_none_rounded, size: 22),
                  Positioned(
                    right: 1,
                    top: 1,
                    child: Container(
                      width: 6,
                      height: 6,
                      decoration: BoxDecoration(
                        color: AppColors.secondary,
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: AppColors.surface,
                          width: 1,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          const SizedBox(width: 8),
        ],
      ),
      body: SafeArea(
        top: false,
        child: Align(
          alignment: Alignment.topCenter,
          child: ConstrainedBox(
            constraints: const BoxConstraints(
              maxWidth: Breakpoints.mobileContentMaxWidth,
            ),
            child: body,
          ),
        ),
      ),
      bottomNavigationBar: selectedIndex == null
          ? null
          : SafeArea(
              top: false,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(12, 4, 12, 10),
                child: DecoratedBox(
                  decoration: ClayStyle.surface(
                    color: AppColors.surface,
                    radius: 26,
                    depth: 0.95,
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(26),
                    child: NavigationBar(
                      selectedIndex: selectedIndex!,
                      onDestinationSelected: (index) {
                        if (index == selectedIndex) {
                          return;
                        }
                        Navigator.of(context)
                            .pushReplacementNamed(_tabRoutes[index]);
                      },
                      destinations: [
                        NavigationDestination(
                          icon: const Icon(Icons.home_outlined),
                          selectedIcon: const Icon(Icons.home_rounded),
                          label: AppStrings.navHome,
                        ),
                        NavigationDestination(
                          icon: const Icon(Icons.map_outlined),
                          selectedIcon: const Icon(Icons.map_rounded),
                          label: AppStrings.navSafeMap,
                        ),
                        NavigationDestination(
                          icon: const Icon(Icons.add_circle_outline_rounded),
                          selectedIcon: const Icon(Icons.add_circle_rounded),
                          label: AppStrings.navReport,
                        ),
                        NavigationDestination(
                          icon: const Icon(Icons.warning_amber_rounded),
                          selectedIcon: const Icon(Icons.warning_rounded),
                          label: AppStrings.navHazards,
                        ),
                        NavigationDestination(
                          icon: const Icon(Icons.person_outline_rounded),
                          selectedIcon: const Icon(Icons.person_rounded),
                          label: AppStrings.navProfile,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          floatingActionButton: floatingActionButton,
        );
      },
    );
  }
}
