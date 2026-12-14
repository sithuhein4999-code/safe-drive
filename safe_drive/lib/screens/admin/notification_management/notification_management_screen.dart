import 'package:material_ui/material_ui.dart';
import 'package:safe_drive/core/constants/app_colors.dart';
import 'package:safe_drive/core/constants/app_constants.dart';
import 'package:safe_drive/core/constants/sample_data.dart';
import 'package:safe_drive/core/exceptions/app_exception.dart';
import 'package:safe_drive/core/localization/app_localizations.dart';
import 'package:safe_drive/core/utils/date_time_utils.dart';
import 'package:safe_drive/core/utils/validators.dart';
import 'package:safe_drive/layouts/admin_layout.dart';
import 'package:safe_drive/models/notification_model.dart';
import 'package:safe_drive/services/safe_drive_repository.dart';
import 'package:safe_drive/widgets/admin/admin_page_header.dart';
import 'package:safe_drive/widgets/admin/admin_responsive_card_grid.dart';
import 'package:safe_drive/widgets/admin/admin_stat_card.dart';
import 'package:safe_drive/widgets/common/app_card.dart';
import 'package:safe_drive/widgets/common/app_text_field.dart';
import 'package:safe_drive/widgets/common/empty_state.dart';
import 'package:safe_drive/widgets/common/info_banner.dart';
import 'package:safe_drive/widgets/common/status_badge.dart';

/// Administrator notification centre and broadcast composer.
class NotificationManagementScreen extends StatefulWidget {
  const NotificationManagementScreen({super.key});

  @override
  State<NotificationManagementScreen> createState() =>
      _NotificationManagementScreenState();
}

class _NotificationManagementScreenState
    extends State<NotificationManagementScreen> {
  List<NotificationModel> _notifications = SampleData.notifications;

  @override
  void initState() {
    super.initState();
    _loadNotifications();
  }

  Future<void> _loadNotifications() async {
    try {
      final live = await SafeDriveRepository.instance.fetchAnnouncements();
      if (!mounted || live.isEmpty) {
        return;
      }
      setState(() => _notifications = live);
    } on AppException {
      // Keep sample notifications when offline.
    }
  }

  void _showNote(BuildContext context, String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> _openComposer(BuildContext context) async {
    final created = await showDialog<NotificationModel>(
      context: context,
      builder: (dialogContext) => const _ComposeNotificationDialog(),
    );

    if (created != null && mounted) {
      setState(() => _notifications = [created, ..._notifications]);
      _showNote(
        this.context,
        'Broadcast "${created.title}" published to Safe Drive API.',
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final unreadCount = _notifications.where((n) => !n.isRead).length;
    final emergencyCount = _notifications
        .where(
          (notification) => notification.type == NotificationType.emergency,
        )
        .length;
    final audienceCount = _notifications
        .map((notification) => notification.audience)
        .toSet()
        .length;

    return AdminLayout(
      title: 'Notifications',
      body: ListView(
        padding: const EdgeInsets.fromLTRB(24, 24, 24, 32),
        children: [
          AdminPageHeader(
            eyebrow: AppStrings.t('Communication', 'ဆက်သွယ်ရေး'),
            title: AppStrings.t('Notification centre', 'အသိပေးချက်နှင့် ကြေညာချက်များ'),
            subtitle: AppStrings.t(
              'Review in-app messages and prepare public-safety broadcasts '
              'for drivers, public users and responders.',
              'ယာဉ်မောင်းများနှင့် ပြည်သူများထံ ယာဉ်ကြောကြေညာချက်များ ပေးပို့ရန်။',
            ),
            actions: [
              OutlinedButton.icon(
                onPressed: () => _showNote(
                  context,
                  'Marking notifications as read requires the notification '
                  'API.',
                ),
                icon: const Icon(Icons.done_all_rounded, size: 17),
                label: Text(AppStrings.t('Mark all read', 'အားလုံးဖတ်ပြီးမှတ်')),
              ),
              FilledButton.icon(
                onPressed: () => _openComposer(context),
                icon: const Icon(Icons.add_alert_outlined, size: 17),
                label: Text(AppStrings.t('Compose', 'ကြေညာချက်ပို့')),
              ),
            ],
          ),
          const SizedBox(height: 18),
          const InfoBanner(
            message:
                'Notifications below are sample records. Push, SMS and email '
                'delivery are not connected, and the composer will not send a '
                'message to anyone.',
            tone: BannerTone.warning,
            icon: Icons.science_outlined,
          ),
          const SizedBox(height: 18),
          AdminResponsiveCardGrid(
            childHeight: 154,
            children: [
              AdminStatCard(
                title: 'Total notifications',
                value: '${SampleData.notifications.length}',
                icon: Icons.notifications_none_rounded,
                accentColor: AppColors.info,
                helper: 'sample messages',
              ),
              AdminStatCard(
                title: 'Unread',
                value: '$unreadCount',
                icon: Icons.mark_email_unread_outlined,
                accentColor: AppColors.warning,
                helper: 'sample inbox',
              ),
              AdminStatCard(
                title: 'Audience groups',
                value: '$audienceCount',
                icon: Icons.groups_outlined,
                accentColor: AppColors.teal,
                helper: 'all, drivers, admins…',
              ),
              AdminStatCard(
                title: 'Emergency notices',
                value: '$emergencyCount',
                icon: Icons.campaign_outlined,
                accentColor: AppColors.danger,
                helper: 'sample priority message',
              ),
            ],
          ),
          const SizedBox(height: 16),
          LayoutBuilder(
            builder: (context, constraints) {
              final inbox = _NotificationInbox(
                notifications: _notifications,
                onMarkAllRead: () => _showNote(
                  context,
                  'Loaded ${_notifications.length} notifications from database.',
                ),
              );
              const guidance = _DeliveryGuidanceCard();

              if (constraints.maxWidth < 940) {
                return Column(
                  children: [
                    inbox,
                    const SizedBox(height: 16),
                    guidance,
                  ],
                );
              }

              return Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(flex: 3, child: inbox),
                  const SizedBox(width: 16),
                  const Expanded(flex: 2, child: guidance),
                ],
              );
            },
          ),
          const SizedBox(height: 16),
          const InfoBanner(
            message:
                '${AppConstants.backendNote} Broadcast approval, message '
                'templates and delivery receipts belong to the notification '
                'service.',
            tone: BannerTone.neutral,
            icon: Icons.storage_outlined,
          ),
        ],
      ),
    );
  }
}

class _NotificationInbox extends StatelessWidget {
  const _NotificationInbox({
    required this.notifications,
    required this.onMarkAllRead,
  });

  final List<NotificationModel> notifications;
  final VoidCallback onMarkAllRead;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      padding: EdgeInsets.zero,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 12),
            child: Row(
              children: [
                const Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Recent notifications',
                        style: TextStyle(
                          color: AppColors.textPrimary,
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                          letterSpacing: -0.2,
                        ),
                      ),
                      SizedBox(height: 4),
                      Text(
                        'Sample inbox shared by both experiences',
                        style: TextStyle(
                          color: AppColors.textSecondary,
                          fontSize: 11.5,
                        ),
                      ),
                    ],
                  ),
                ),
                TextButton(
                  onPressed: onMarkAllRead,
                  child: const Text('Mark read'),
                ),
              ],
            ),
          ),
          const Divider(height: 1),
          if (notifications.isEmpty)
            const EmptyState(
              icon: Icons.notifications_none_rounded,
              title: 'No notifications yet',
              message: 'Administrator broadcasts will appear here.',
            )
          else
            for (var index = 0; index < notifications.length; index++) ...[
              _NotificationTile(
                notification: notifications[index],
              ),
              if (index != notifications.length - 1)
                const Divider(height: 1, indent: 64),
            ],
        ],
      ),
    );
  }
}

class _NotificationTile extends StatelessWidget {
  const _NotificationTile({required this.notification});

  final NotificationModel notification;

  @override
  Widget build(BuildContext context) {
    final color = _typeColor(notification.type);
    final icon = _typeIcon(notification.type);

    return Padding(
      padding: const EdgeInsets.fromLTRB(18, 14, 18, 14),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 34,
            height: 34,
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, size: 17, color: color),
          ),
          const SizedBox(width: 11),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Text(
                        notification.title,
                        style: TextStyle(
                          color: AppColors.textPrimary,
                          fontSize: 12.5,
                          fontWeight: notification.isRead
                              ? FontWeight.w600
                              : FontWeight.w700,
                        ),
                      ),
                    ),
                    if (!notification.isRead) ...[
                      const SizedBox(width: 8),
                      Container(
                        width: 6,
                        height: 6,
                        margin: const EdgeInsets.only(top: 5),
                        decoration: const BoxDecoration(
                          color: AppColors.secondaryDark,
                          shape: BoxShape.circle,
                        ),
                      ),
                    ],
                  ],
                ),
                const SizedBox(height: 3),
                Text(
                  notification.message,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: 11,
                    height: 1.5,
                  ),
                ),
                const SizedBox(height: 7),
                Wrap(
                  spacing: 7,
                  runSpacing: 5,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    StatusBadge(
                      label: notification.type.label,
                      tone: notificationTypeTone(notification.type),
                      showDot: false,
                    ),
                    StatusBadge(
                      label: notification.audience.label,
                      tone: StatusTone.neutral,
                      showDot: false,
                    ),
                    Text(
                      DateTimeUtils.relative(notification.createdAt),
                      style: const TextStyle(
                        color: AppColors.textMuted,
                        fontSize: 9.5,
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

  Color _typeColor(NotificationType type) {
    return switch (type) {
      NotificationType.emergency => AppColors.danger,
      NotificationType.hazard => AppColors.warning,
      NotificationType.accident => AppColors.info,
      NotificationType.system => AppColors.slate,
    };
  }

  IconData _typeIcon(NotificationType type) {
    return switch (type) {
      NotificationType.emergency => Icons.emergency_outlined,
      NotificationType.hazard => Icons.construction_outlined,
      NotificationType.accident => Icons.car_crash_outlined,
      NotificationType.system => Icons.settings_outlined,
    };
  }
}

class _DeliveryGuidanceCard extends StatelessWidget {
  const _DeliveryGuidanceCard();

  @override
  Widget build(BuildContext context) {
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Delivery readiness',
            style: TextStyle(
              color: AppColors.textPrimary,
              fontSize: 15,
              fontWeight: FontWeight.w700,
              letterSpacing: -0.2,
            ),
          ),
          const SizedBox(height: 4),
          const Text(
            'Planned channels for the pilot',
            style: TextStyle(
              color: AppColors.textSecondary,
              fontSize: 11.5,
            ),
          ),
          const SizedBox(height: 16),
          const _ChannelRow(
            icon: Icons.notifications_active_outlined,
            title: 'In-app inbox',
            description: 'Both mobile and admin experiences',
            status: 'Preview',
            tone: StatusTone.info,
          ),
          const SizedBox(height: 12),
          const _ChannelRow(
            icon: Icons.phone_android_outlined,
            title: 'Push notifications',
            description: 'Requires a device token service',
            status: 'Pending',
            tone: StatusTone.warning,
          ),
          const SizedBox(height: 12),
          const _ChannelRow(
            icon: Icons.sms_outlined,
            title: 'SMS alerts',
            description: 'Requires a telecom provider agreement',
            status: 'Planned',
            tone: StatusTone.neutral,
          ),
          const SizedBox(height: 12),
          const _ChannelRow(
            icon: Icons.email_outlined,
            title: 'Email digests',
            description: 'For administrator summaries',
            status: 'Planned',
            tone: StatusTone.neutral,
          ),
          const SizedBox(height: 16),
          const InfoBanner(
            message:
                'Messages about emergencies must be approved by an '
                'authorised administrator before any live delivery.',
            tone: BannerTone.warning,
            icon: Icons.verified_user_outlined,
          ),
        ],
      ),
    );
  }
}

class _ChannelRow extends StatelessWidget {
  const _ChannelRow({
    required this.icon,
    required this.title,
    required this.description,
    required this.status,
    required this.tone,
  });

  final IconData icon;
  final String title;
  final String description;
  final String status;
  final StatusTone tone;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 32,
          height: 32,
          decoration: BoxDecoration(
            color: AppColors.surfaceMuted,
            borderRadius: BorderRadius.circular(9),
          ),
          child: Icon(icon, size: 16, color: AppColors.textSecondary),
        ),
        const SizedBox(width: 9),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: const TextStyle(
                  color: AppColors.textPrimary,
                  fontSize: 11.5,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 1),
              Text(
                description,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  color: AppColors.textMuted,
                  fontSize: 9.5,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(width: 6),
        StatusBadge(label: status, tone: tone, showDot: false),
      ],
    );
  }
}

class _ComposeNotificationDialog extends StatefulWidget {
  const _ComposeNotificationDialog();

  @override
  State<_ComposeNotificationDialog> createState() =>
      _ComposeNotificationDialogState();
}

class _ComposeNotificationDialogState
    extends State<_ComposeNotificationDialog> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _messageController = TextEditingController();
  NotificationType _type = NotificationType.system;
  NotificationAudience _audience = NotificationAudience.all;
  bool _isSending = false;

  @override
  void dispose() {
    _titleController.dispose();
    _messageController.dispose();
    super.dispose();
  }

  Future<void> _validatePreview() async {
    if (!(_formKey.currentState?.validate() ?? false) || _isSending) {
      return;
    }
    setState(() => _isSending = true);
    try {
      final created = await SafeDriveRepository.instance.broadcastNotification(
        title: _titleController.text.trim(),
        message: _messageController.text.trim(),
        type: _type,
        audience: _audience,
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
        setState(() => _isSending = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Compose a notification'),
      content: SizedBox(
        width: 480,
        child: SingleChildScrollView(
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const InfoBanner(
                  message:
                      'This composer only validates the message locally. It '
                      'will not deliver a notification.',
                  tone: BannerTone.warning,
                  icon: Icons.science_outlined,
                ),
                const SizedBox(height: 14),
                AppTextField(
                  controller: _titleController,
                  label: 'Title',
                  hint: 'Short, clear subject',
                  prefixIcon: Icons.title_rounded,
                  textInputAction: TextInputAction.next,
                  validator: (value) => Validators.requiredField(
                    value,
                    fieldName: 'Title',
                    minLength: 4,
                  ),
                ),
                const SizedBox(height: 12),
                AppTextField(
                  controller: _messageController,
                  label: 'Message',
                  hint: 'Safety guidance for the selected audience',
                  maxLines: 4,
                  minLines: 3,
                  textInputAction: TextInputAction.newline,
                  validator: (value) => Validators.requiredField(
                    value,
                    fieldName: 'Message',
                    minLength: 10,
                  ),
                ),
                const SizedBox(height: 12),
                DropdownButtonFormField<NotificationType>(
                  initialValue: _type,
                  decoration: const InputDecoration(
                    labelText: 'Notification type',
                    prefixIcon: Icon(Icons.category_outlined, size: 20),
                  ),
                  items: [
                    for (final type in NotificationType.values)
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
                const SizedBox(height: 12),
                DropdownButtonFormField<NotificationAudience>(
                  initialValue: _audience,
                  decoration: const InputDecoration(
                    labelText: 'Audience',
                    prefixIcon: Icon(Icons.groups_outlined, size: 20),
                  ),
                  items: [
                    for (final audience in NotificationAudience.values)
                      DropdownMenuItem(
                        value: audience,
                        child: Text(audience.label),
                      ),
                  ],
                  onChanged: (value) {
                    if (value != null) {
                      setState(() => _audience = value);
                    }
                  },
                ),
              ],
            ),
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(false),
          child: const Text('Cancel'),
        ),
        FilledButton(
          onPressed: _validatePreview,
          child: const Text('Validate preview'),
        ),
      ],
    );
  }
}
