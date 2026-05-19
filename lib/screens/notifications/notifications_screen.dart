import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:timeago/timeago.dart' as timeago;
import '../../models/models.dart';
import '../../providers/providers.dart';
import '../../widgets/widgets.dart';
import '../../main.dart';

class NotificationsScreen extends StatelessWidget {
  const NotificationsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AppAuthProvider>();
    final notifProvider = context.watch<NotificationsProvider>();

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded),
          onPressed: () => context.go('/home'),
        ),
        title: const Text('Notifications'),
        actions: [
          if (notifProvider.unreadCount > 0)
            TextButton(
              onPressed: () {
                if (auth.userId != null) {
                  notifProvider.markAllAsRead(auth.userId!);
                }
              },
              child: const Text(
                'Mark all read',
                style: TextStyle(
                  color: AppTheme.primaryBlue,
                  fontSize: 13,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
        ],
      ),
      body: auth.userId == null
          ? const EmptyState(
              emoji: '🔔',
              title: 'Sign in to see notifications',
              subtitle: '',
            )
          : _buildList(context, notifProvider),
    );
  }

  Widget _buildList(BuildContext context, NotificationsProvider provider) {
    final notifications = provider.notifications;

    if (notifications.isEmpty) {
      return const EmptyState(
        emoji: '🔔',
        title: 'No notifications yet',
        subtitle: 'You\'ll be notified about claims, messages, and matches here.',
      );
    }

    return ListView.separated(
      itemCount: notifications.length,
      separatorBuilder: (_, __) => const Divider(height: 1, indent: 72),
      itemBuilder: (context, i) {
        final n = notifications[i];
        return _NotifTile(notification: n, onTap: () => _handleTap(context, n, provider));
      },
    );
  }

  void _handleTap(
    BuildContext context,
    NotificationModel n,
    NotificationsProvider provider,
  ) {
    provider.markAsRead(n.id);
    switch (n.type) {
      case NotificationType.claimRequest:
      case NotificationType.claimApproved:
      case NotificationType.claimRejected:
        if (n.relatedId != null) context.go('/item/${n.relatedId}');
      case NotificationType.newItem:
      case NotificationType.itemMatch:
        if (n.relatedId != null) context.go('/item/${n.relatedId}');
      case NotificationType.message:
        if (n.relatedId != null) context.go('/chat/${n.relatedId}');
    }
  }
}

class _NotifTile extends StatelessWidget {
  final NotificationModel notification;
  final VoidCallback onTap;

  const _NotifTile({required this.notification, required this.onTap});

  Color get _bgColor {
    switch (notification.type) {
      case NotificationType.claimApproved:
        return const Color(0xFFF0FDF4);
      case NotificationType.claimRejected:
        return const Color(0xFFFEF2F2);
      case NotificationType.message:
        return const Color(0xFFEFF6FF);
      default:
        return const Color(0xFFFFF7ED);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final unreadBg = isDark ? const Color(0xFF1E2D45) : const Color(0xFFF8FBFF);

    return InkWell(
      onTap: onTap,
      child: Container(
        color: notification.isRead ? null : unreadBg,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: _bgColor,
                borderRadius: BorderRadius.circular(14),
              ),
              child: Center(
                child: Text(
                  notification.emoji,
                  style: const TextStyle(fontSize: 20),
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          notification.title,
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: notification.isRead
                                ? FontWeight.w500
                                : FontWeight.w700,
                          ),
                        ),
                      ),
                      if (!notification.isRead)
                        Container(
                          width: 8,
                          height: 8,
                          decoration: const BoxDecoration(
                            color: AppTheme.primaryBlue,
                            shape: BoxShape.circle,
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 3),
                  Text(
                    notification.body,
                    style: const TextStyle(
                      fontSize: 13,
                      color: Color(0xFF475569),
                      height: 1.4,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 5),
                  Text(
                    timeago.format(notification.createdAt),
                    style: const TextStyle(
                      fontSize: 11,
                      color: Color(0xFF94A3B8),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
