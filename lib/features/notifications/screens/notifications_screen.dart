import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:intl/intl.dart';
import 'package:project/core/services/notifications/models/conn_req.dart';
import 'package:project/core/services/notifications/models/message_notification_model.dart';
import 'package:project/core/services/notifications/notification_controller.dart';
import '../../../core/services/notifications/notification_storage_helper.dart';
import '../../../core/services/connection_api.dart';

class NotificationsScreen extends StatefulWidget {
  const NotificationsScreen({super.key});

  @override
  State<NotificationsScreen> createState() => _NotificationsScreenState();
}

class _NotificationsScreenState extends State<NotificationsScreen> {
  int selectedTabIndex = 0;
  List<MessageNotificationModel>? likeNotifications;
  List<MessageNotificationModel>? commentNotifications;
  List<ConnectionRequestNotificationModel>? connectionNotifications;

  final List<String> tabs = ['All', 'Likes', 'Comments', 'Connections'];
  List<dynamic> _notifications = [];
  final ConnectionApiService _connectionApiService = ConnectionApiService(
    http.Client(),
  );

  @override
  void initState() {
    super.initState();
    _loadNotifications();
  }

  Future<void> _loadNotifications() async {
    try {
      // Load message notifications
      final storedNotifications = await NotificationStorage.getNotifications();
      likeNotifications =
          storedNotifications.where((n) => n.type == 'like').toList();
      commentNotifications =
          storedNotifications.where((n) => n.type == 'comment').toList();

      // Load connection requests
      final connectionRequests =
          await _connectionApiService.getPendingRequests();
      connectionNotifications =
          connectionRequests
              .map(
                (request) =>
                    ConnectionRequestNotificationModel.fromJson(request),
              )
              .toList();

      // Deduplicate notifications
      final Map<String, dynamic> uniqueNotifications = {};

      // Add message notifications
      for (var notif in storedNotifications) {
        uniqueNotifications[notif.id] = notif;
      }

      // Add connection requests, avoiding duplicates
      for (var connNotif in connectionNotifications ?? []) {
        if (!uniqueNotifications.containsKey(connNotif.connectionId)) {
          uniqueNotifications[connNotif.connectionId] = connNotif;
        }
      }

      setState(() {
        _notifications = uniqueNotifications.values.toList();
      });
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error loading notifications: $e')),
        );
      }
      connectionNotifications = [];
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header with search and icons
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              child: Row(
                children: [
                  const CircleAvatar(
                    radius: 18,
                    backgroundImage: AssetImage('assets/profileImage6.jpg'),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Container(
                      height: 35,
                      decoration: BoxDecoration(
                        color: Colors.grey[200],
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Row(
                        children: const [
                          SizedBox(width: 10),
                          Icon(Icons.search, size: 18),
                          SizedBox(width: 6),
                          Text('Search', style: TextStyle(color: Colors.grey)),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  const Icon(Icons.settings, size: 22),
                  const SizedBox(width: 7),
                  const Icon(Icons.chat, size: 22),
                ],
              ),
            ),

            // Tab Bar
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: List.generate(tabs.length, (index) {
                  final isSelected = selectedTabIndex == index;
                  return Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 6),
                    child: InkWell(
                      onTap: () async {
                        setState(() {
                          selectedTabIndex = index;
                        });
                        if (tabs[index] == 'All') {
                          await NotificationStorage.markAllAsRead();
                          _loadNotifications();
                        }
                      },
                      borderRadius: BorderRadius.circular(20),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 8,
                        ),
                        decoration: BoxDecoration(
                          color: isSelected ? Colors.green : Colors.transparent,
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(
                            color: isSelected ? Colors.green : Colors.grey,
                          ),
                        ),
                        child: Text(
                          tabs[index],
                          style: TextStyle(
                            color: isSelected ? Colors.white : Colors.black,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                    ),
                  );
                }),
              ),
            ),

            const SizedBox(height: 10),

            // Notification List
            Expanded(
              child: RefreshIndicator(
                onRefresh: _loadNotifications,
                child: ListView(
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  children: _getNotificationsForTab(tabs[selectedTabIndex]),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _notificationCard(MessageNotificationModel notification) {
    return FutureBuilder<String?>(
      future: NotificationController.getUserNameById(
        notification.action_userid ?? '0',
      ),
      builder: (context, snapshot) {
        final username = snapshot.data ?? 'Someone';
        return Container(
          margin: const EdgeInsets.only(bottom: 8),
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
          decoration: BoxDecoration(
            color: notification.is_read ? Colors.white : Colors.blue.shade50,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const CircleAvatar(
                radius: 20,
                backgroundImage: AssetImage('assets/profileImage6.jpg'),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '$username: ${notification.content ?? ''}',
                      style: TextStyle(
                        fontWeight:
                            notification.is_read
                                ? FontWeight.normal
                                : FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      formatDate(notification.createdAt),
                      style: const TextStyle(color: Colors.grey),
                    ),
                  ],
                ),
              ),
              const Icon(Icons.more_vert, size: 20, color: Colors.grey),
            ],
          ),
        );
      },
    );
  }

  Widget _connectionRequestCard(
    ConnectionRequestNotificationModel notification,
  ) {
    return FutureBuilder<String?>(
      future: NotificationController.getUserNameById(
        notification.requesterId ?? '0',
      ),
      builder: (context, snapshot) {
        final username = snapshot.data ?? 'Someone';
        return Container(
          margin: const EdgeInsets.only(bottom: 8),
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
          decoration: BoxDecoration(
            color: notification.isRead ? Colors.white : Colors.blue.shade50,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const CircleAvatar(
                radius: 20,
                backgroundImage: AssetImage('assets/profileImage6.jpg'),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '$username sent a connection request',
                      style: TextStyle(
                        fontWeight:
                            notification.isRead
                                ? FontWeight.normal
                                : FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      _formatConnectionDate(notification.requestedAt),
                      style: const TextStyle(color: Colors.grey),
                    ),
                  ],
                ),
              ),
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextButton(
                    onPressed: () => _handleAcceptRequest(notification),
                    style: TextButton.styleFrom(
                      backgroundColor: Colors.green,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(horizontal: 12),
                    ),
                    child: const Text('Accept'),
                  ),
                  const SizedBox(width: 8),
                  TextButton(
                    onPressed: () => _handleDeclineRequest(notification),
                    style: TextButton.styleFrom(
                      backgroundColor: Colors.red[50],
                      foregroundColor: Colors.red,
                      padding: const EdgeInsets.symmetric(horizontal: 12),
                    ),
                    child: const Text('Decline'),
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }

  Future<void> _handleAcceptRequest(
    ConnectionRequestNotificationModel notification,
  ) async {
    try {
      await _connectionApiService.acceptRequest(notification.connectionId);
      setState(() {
        notification.isRead = true;
        connectionNotifications?.removeWhere(
          (n) => n.connectionId == notification.connectionId,
        );
        _notifications.removeWhere(
          (n) =>
              n is ConnectionRequestNotificationModel &&
              n.connectionId == notification.connectionId,
        );
      });
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(const SnackBar(content: Text('Connection accepted')));
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Failed to accept: $e')));
      }
    }
  }

  Future<void> _handleDeclineRequest(
    ConnectionRequestNotificationModel notification,
  ) async {
    try {
      await _connectionApiService.declineRequest(notification.connectionId);
      setState(() {
        notification.isRead = true;
        connectionNotifications?.removeWhere(
          (n) => n.connectionId == notification.connectionId,
        );
        _notifications.removeWhere(
          (n) =>
              n is ConnectionRequestNotificationModel &&
              n.connectionId == notification.connectionId,
        );
      });
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(const SnackBar(content: Text('Connection declined')));
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Failed to decline: $e')));
      }
    }
  }

  List<Widget> _getNotificationsForTab(String tab) {
    switch (tab) {
      case 'Likes':
        return likeNotifications?.map(_notificationCard).toList() ??
            [_buildEmptyState('No likes yet')];
      case 'Comments':
        return commentNotifications?.map(_notificationCard).toList() ??
            [_buildEmptyState('No comments yet')];
      case 'Connections':
        return connectionNotifications?.map(_connectionRequestCard).toList() ??
            [_buildEmptyState('No connection requests')];
      case 'All':
      default:
        if (_notifications.isEmpty) {
          return [_buildEmptyState('No notifications')];
        }
        return _notifications.map((notif) {
          if (notif is MessageNotificationModel) {
            return _notificationCard(notif);
          } else if (notif is ConnectionRequestNotificationModel) {
            return _connectionRequestCard(notif);
          }
          return const SizedBox.shrink();
        }).toList();
    }
  }

  Widget _buildEmptyState(String message) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.only(top: 40),
        child: Text(message, style: const TextStyle(color: Colors.grey)),
      ),
    );
  }

  String formatDate(String? isoDateString) {
    if (isoDateString == null) return '';
    final dateTime = DateTime.parse(isoDateString);
    final formatter = DateFormat('yyyy-MM-dd HH:mm');
    return formatter.format(dateTime.toLocal());
  }

  String _formatConnectionDate(String date) {
    try {
      final parsedDate = DateTime.parse(date);
      final now = DateTime.now();
      final difference = now.difference(parsedDate);

      if (difference.inMinutes < 60) {
        return '${difference.inMinutes}m ago';
      } else if (difference.inHours < 24) {
        return '${difference.inHours}h ago';
      } else {
        return '${difference.inDays}d ago';
      }
    } catch (e) {
      return 'Unknown time';
    }
  }
}
