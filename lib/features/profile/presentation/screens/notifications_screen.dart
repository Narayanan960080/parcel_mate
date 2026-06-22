import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:timeago/timeago.dart' as timeago;
import 'package:parcel_mate/core/theme/app_theme.dart';
import 'package:parcel_mate/core/services/notification_service.dart';
import 'package:parcel_mate/features/auth/presentation/blocs/auth_cubit.dart';
import 'package:parcel_mate/core/widgets/snackbar_utils.dart';

class NotificationsScreen extends StatefulWidget {
  const NotificationsScreen({super.key});

  @override
  State<NotificationsScreen> createState() => _NotificationsScreenState();
}

class _NotificationsScreenState extends State<NotificationsScreen> {
  final NotificationService _notificationService = NotificationService();

  void _markAllRead(String userId) async {
    await _notificationService.markAllAsRead(userId);
    if (mounted) {
      SnackBarUtils.showSuccess(context, 'All notifications marked as read.');
    }
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.read<AuthCubit>().state;
    final userId = auth is AuthAuthenticated ? auth.user.id : '';

    return Scaffold(
      appBar: AppBar(
        title: const Text('Notifications'),
        actions: [
          if (userId.isNotEmpty)
            TextButton(
              onPressed: () => _markAllRead(userId),
              child: Text(
                'Mark all read',
                style: AppTheme.bodyStyle.copyWith(color: AppTheme.accentGold, fontSize: 13, fontWeight: FontWeight.bold),
              ),
            ),
        ],
      ),
      body: SafeArea(
        child: userId.isEmpty
            ? const Center(child: Text('Please log in.'))
            : StreamBuilder<List<Map<String, dynamic>>>(
                stream: _notificationService.getNotifications(userId),
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const Center(child: CircularProgressIndicator(color: AppTheme.accentGold));
                  }
                  final notifs = snapshot.data ?? [];
                  if (notifs.isEmpty) {
                    return _buildEmptyState();
                  }

                  return ListView.builder(
                    padding: const EdgeInsets.all(16),
                    itemCount: notifs.length,
                    itemBuilder: (context, index) {
                      final notif = notifs[index];
                      final isRead = notif['isRead'] as bool? ?? false;
                      final timestamp = DateTime.tryParse(notif['timestamp']?.toString() ?? '') ?? DateTime.now();

                      return Container(
                        margin: const EdgeInsets.only(bottom: 12),
                        child: Material(
                          color: isRead ? AppTheme.cardBg.withOpacity(0.5) : AppTheme.cardBg,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                            side: BorderSide(
                              color: isRead ? AppTheme.borderColor.withOpacity(0.5) : AppTheme.accentGold.withOpacity(0.3),
                              width: isRead ? 1.0 : 1.5,
                            ),
                          ),
                          clipBehavior: Clip.antiAlias,
                          child: ListTile(
                          leading: CircleAvatar(
                            backgroundColor: isRead ? AppTheme.borderColor : AppTheme.accentGold.withOpacity(0.2),
                            child: Icon(
                              Icons.notifications,
                              color: isRead ? AppTheme.mutedText : AppTheme.accentGold,
                              size: 20,
                            ),
                          ),
                          title: Text(
                            notif['title']?.toString() ?? '',
                            style: AppTheme.bodyStyle.copyWith(
                              fontWeight: isRead ? FontWeight.normal : FontWeight.bold,
                              color: isRead ? Colors.white70 : Colors.white,
                            ),
                          ),
                          subtitle: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const SizedBox(height: 4),
                              Text(
                                notif['body']?.toString() ?? '',
                                style: AppTheme.captionStyle,
                              ),
                              const SizedBox(height: 6),
                              Text(
                                timeago.format(timestamp),
                                style: AppTheme.captionStyle.copyWith(fontSize: 10, color: AppTheme.accentBlue),
                              ),
                            ],
                          ),
                        ),
                      ));
                    },
                  );
                },
              ),
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.notifications_none, size: 64, color: AppTheme.mutedText.withOpacity(0.5)),
          const SizedBox(height: 16),
          Text(
            'Your inbox is empty',
            style: AppTheme.bodyStyle.copyWith(color: AppTheme.accentBlue, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 6),
          Text(
            'We will notify you about updates to your bookings and trips.',
            style: AppTheme.captionStyle,
          ),
        ],
      ),
    );
  }
}
