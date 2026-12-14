import 'package:material_ui/material_ui.dart';
import 'package:safe_drive/core/constants/app_colors.dart';
import 'package:safe_drive/core/constants/app_constants.dart';
import 'package:safe_drive/core/constants/clay_style.dart';
import 'package:safe_drive/core/constants/sample_data.dart';
import 'package:safe_drive/core/exceptions/app_exception.dart';
import 'package:safe_drive/core/localization/app_localizations.dart';
import 'package:safe_drive/core/utils/date_time_utils.dart';
import 'package:safe_drive/layouts/mobile_layout.dart';
import 'package:safe_drive/models/notification_model.dart';
import 'package:safe_drive/models/user_model.dart';
import 'package:safe_drive/services/safe_drive_repository.dart';
import 'package:safe_drive/widgets/common/app_button.dart';
import 'package:safe_drive/widgets/common/app_card.dart';
import 'package:safe_drive/widgets/common/empty_state.dart';
import 'package:safe_drive/widgets/common/info_banner.dart';
import 'package:safe_drive/widgets/common/section_header.dart';
import 'package:safe_drive/widgets/common/status_badge.dart';

/// Public-user and driver feed for Taungoo traffic announcements and alerts.
class TrafficAnnouncementsScreen extends StatefulWidget {
  const TrafficAnnouncementsScreen({super.key});

  @override
  State<TrafficAnnouncementsScreen> createState() =>
      _TrafficAnnouncementsScreenState();
}

class _TrafficAnnouncementsScreenState
    extends State<TrafficAnnouncementsScreen> {
  NotificationType? _selectedType;
  late List<NotificationModel> _items;
  bool _isLive = false;

  @override
  void initState() {
    super.initState();
    _items = List<NotificationModel>.of(SampleData.notifications);
    _loadLiveAnnouncements();
  }

  Future<void> _loadLiveAnnouncements() async {
    try {
      final live = await SafeDriveRepository.instance.fetchAnnouncements();
      if (!mounted) {
        return;
      }
      final role = SafeDriveRepository.instance.auth.currentUser?.role;
      final scoped = live.where((item) {
        if (role == UserRole.publicUser) {
          return item.audience == NotificationAudience.all;
        }
        if (role == UserRole.driver) {
          return item.audience == NotificationAudience.all ||
              item.audience == NotificationAudience.drivers;
        }
        return true;
      }).toList(growable: false);
      setState(() {
        if (scoped.isNotEmpty) {
          _items = scoped;
        }
        _isLive = true;
      });
    } on AppException {
      // Keep sample announcements when backend is offline.
    }
  }

  List<NotificationModel> get _filteredItems {
    if (_selectedType == null) {
      return _items;
    }
    return _items
        .where((item) => item.type == _selectedType)
        .toList(growable: false);
  }

  int get _unreadCount => _items.where((item) => !item.isRead).length;

  void _markAllRead() {
    setState(() {
      _items = _items
          .map((item) => item.copyWith(isRead: true))
          .toList(growable: false);
    });
  }

  Future<void> _markAsRead(String id) async {
    setState(() {
      _items = _items
          .map((item) => item.id == id ? item.copyWith(isRead: true) : item)
          .toList(growable: false);
    });
    try {
      await SafeDriveRepository.instance.markAnnouncementRead(id);
    } on AppException {
      // Local read state already updated.
    }
  }

  IconData _iconForType(NotificationType type) {
    return switch (type) {
      NotificationType.emergency => Icons.campaign_rounded,
      NotificationType.hazard => Icons.warning_amber_rounded,
      NotificationType.accident => Icons.car_crash_outlined,
      NotificationType.system => Icons.info_outline_rounded,
    };
  }

  Color _colorForType(NotificationType type) {
    return switch (type) {
      NotificationType.emergency => AppColors.danger,
      NotificationType.hazard => AppColors.warning,
      NotificationType.accident => AppColors.info,
      NotificationType.system => AppColors.primaryLight,
    };
  }

  void _openAnnouncement(NotificationModel item) {
    if (!item.isRead) {
      _markAsRead(item.id);
    }

    final accent = _colorForType(item.type);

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
                        width: 46,
                        height: 46,
                        decoration: ClayStyle.iconWell(
                          accentColor: accent,
                          radius: 15,
                        ),
                        child: Icon(
                          _iconForType(item.type),
                          color: accent,
                          size: 22,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            StatusBadge(
                              label: item.type.label,
                              tone: notificationTypeTone(item.type),
                            ),
                            const SizedBox(height: 6),
                            Text(
                              item.title,
                              style: const TextStyle(
                                color: AppColors.textPrimary,
                                fontSize: 17,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Text(
                        DateTimeUtils.formatDateTime(item.createdAt),
                        style: const TextStyle(
                          color: AppColors.textMuted,
                          fontSize: 11.5,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(width: 8),
                      const Text(
                        '•',
                        style: TextStyle(color: AppColors.textMuted),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        item.audience.label,
                        style: const TextStyle(
                          color: AppColors.textSecondary,
                          fontSize: 11.5,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(14),
                    decoration: ClayStyle.recessed(radius: 16),
                    child: Text(
                      item.message,
                      style: const TextStyle(
                        color: AppColors.textPrimary,
                        fontSize: 13.5,
                        height: 1.55,
                      ),
                    ),
                  ),
                  const SizedBox(height: 18),
                  AppButton(
                    label: 'Close',
                    isFullWidth: true,
                    onPressed: () => Navigator.of(sheetContext).pop(),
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
    final visibleItems = _filteredItems;

    return MobileLayout(
      title: AppStrings.t('Traffic Announcements', 'ယာဉ်ကြော ကြေညာချက်များ'),
      subtitle: AppStrings.t(
        'Taungoo road & safety updates',
        'တောင်ငူ လမ်းနှင့် ဘေးကင်းရေး သတင်းများ',
      ),
      showBackButton: true,
      showNotificationAction: false,
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 28),
        children: [
          InfoBanner(
            title: _isLive
                ? AppStrings.t(
                    'Connected to Safe Drive database',
                    'Database နှင့် ချိတ်ဆက်ပြီး',
                  )
                : AppStrings.t('Preview broadcast feed', 'နမူနာ ကြေညာချက်များ'),
            message: _isLive
                ? AppStrings.t(
                    'Showing live traffic announcements from Taungoo '
                    'administrators. Tapping an item saves read status.',
                    'တောင်ငူ Admin များထံမှ တိုက်ရိုက်ကြေညာချက်များကို ပြသနေပါသည်။',
                  )
                : AppStrings.t(
                    'These sample announcements show how municipal road '
                    'updates will appear once connected to the API.',
                    'API ဖွင့်ထားပါက တိုက်ရိုက်ကြေညာချက်များ ပေါ်လာပါမည်။',
                  ),
            tone: _isLive ? BannerTone.success : BannerTone.info,
            icon: _isLive
                ? Icons.cloud_done_outlined
                : Icons.campaign_outlined,
          ),
          const SizedBox(height: 16),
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
                for (final type in NotificationType.values) ...[
                  const SizedBox(width: 8),
                  ChoiceChip(
                    label: Text(type.label),
                    selected: _selectedType == type,
                    showCheckmark: false,
                    onSelected: (_) => setState(() => _selectedType = type),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(height: 18),
          SectionHeader(
            title: AppStrings.t(
              'Recent announcements',
              'လတ်တလော ကြေညာချက်များ',
            ),
            subtitle: _unreadCount == 0
                ? AppStrings.t('All caught up', 'အားလုံး ဖတ်ပြီးပါပြီ')
                : AppStrings.t(
                    '$_unreadCount unread updates',
                    'မဖတ်ရသေးသော သတင်း $_unreadCount ခု',
                  ),
            trailing: _unreadCount == 0
                ? null
                : TextButton(
                    onPressed: _markAllRead,
                    child: Text(
                      AppStrings.t('Mark all read', 'အားလုံးဖတ်ပြီးမှတ်'),
                    ),
                  ),
          ),
          const SizedBox(height: 10),
          if (visibleItems.isEmpty)
            AppCard(
              child: EmptyState(
                icon: Icons.campaign_outlined,
                title: 'No announcements in this category',
                message: 'Switch back to All to view every traffic update.',
                action: AppButton(
                  label: 'Show all',
                  variant: AppButtonVariant.secondary,
                  onPressed: () => setState(() => _selectedType = null),
                ),
              ),
            )
          else
            for (var index = 0; index < visibleItems.length; index++) ...[
              _AnnouncementCard(
                item: visibleItems[index],
                icon: _iconForType(visibleItems[index].type),
                accentColor: _colorForType(visibleItems[index].type),
                onTap: () => _openAnnouncement(visibleItems[index]),
              ),
              if (index != visibleItems.length - 1) const SizedBox(height: 12),
            ],
        ],
      ),
    );
  }
}

class _AnnouncementCard extends StatelessWidget {
  const _AnnouncementCard({
    required this.item,
    required this.icon,
    required this.accentColor,
    required this.onTap,
  });

  final NotificationModel item;
  final IconData icon;
  final Color accentColor;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      onTap: onTap,
      padding: const EdgeInsets.all(15),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: ClayStyle.iconWell(accentColor: accentColor, radius: 14),
            child: Icon(icon, color: accentColor, size: 21),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    StatusBadge(
                      label: item.type.label,
                      tone: notificationTypeTone(item.type),
                      showDot: false,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        DateTimeUtils.relative(item.createdAt),
                        textAlign: TextAlign.right,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: AppColors.textMuted,
                          fontSize: 10.5,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    if (!item.isRead) ...[
                      const SizedBox(width: 6),
                      Container(
                        width: 7,
                        height: 7,
                        decoration: const BoxDecoration(
                          color: AppColors.secondaryDark,
                          shape: BoxShape.circle,
                        ),
                      ),
                    ],
                  ],
                ),
                const SizedBox(height: 7),
                Text(
                  item.title,
                  style: TextStyle(
                    color: AppColors.textPrimary,
                    fontSize: 14,
                    fontWeight: item.isRead ? FontWeight.w700 : FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  item.message,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: 12.5,
                    height: 1.45,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
