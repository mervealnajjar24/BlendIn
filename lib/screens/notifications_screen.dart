
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

const Color _primaryBlue = Color(0xFF3478E5);
const Color _lightBlue = Color(0xFFDCEEFF);
const Color _navy = Color(0xFF17365D);
const Color _background = Color(0xFFF5F9FF);
const Color _muted = Color(0xFF74849A);

class NotificationsScreen extends StatelessWidget {
  const NotificationsScreen({super.key});

  CollectionReference<Map<String, dynamic>> get notificationsRef {
    final uid = FirebaseAuth.instance.currentUser!.uid;

    return FirebaseFirestore.instance
        .collection('users')
        .doc(uid)
        .collection('notifications');
  }

  Future<void> markAllAsRead(
    List<QueryDocumentSnapshot<Map<String, dynamic>>> notifications,
  ) async {
    final batch = FirebaseFirestore.instance.batch();

    for (final notification in notifications) {
      if (notification.data()['isRead'] != true) {
        batch.update(notification.reference, {'isRead': true});
      }
    }

    await batch.commit();
  }

  Future<void> deleteNotification(
    DocumentReference<Map<String, dynamic>> reference,
  ) async {
    await reference.delete();
  }

  IconData notificationIcon(String type) {
    switch (type) {
      case 'message':
        return Icons.chat_bubble_outline_rounded;
      case 'idea':
        return Icons.lightbulb_outline_rounded;
      case 'project':
        return Icons.folder_open_rounded;
      case 'task':
        return Icons.checklist_rounded;
      case 'join_request':
        return Icons.group_add_outlined;
      default:
        return Icons.notifications_none_rounded;
    }
  }

  String timeAgo(dynamic timestamp) {
    if (timestamp is! Timestamp) return 'Just now';

    final difference = DateTime.now().difference(timestamp.toDate());

    if (difference.inMinutes < 1) return 'Just now';
    if (difference.inMinutes < 60) {
      return '${difference.inMinutes} min ago';
    }
    if (difference.inHours < 24) {
      return '${difference.inHours} hours ago';
    }
    if (difference.inDays < 7) {
      return '${difference.inDays} days ago';
    }

    final date = timestamp.toDate();

    return '${date.day}/${date.month}/${date.year}';
  }

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;

    if (user == null) {
      return const Scaffold(
        body: Center(child: Text('Please sign in.')),
      );
    }

    return Scaffold(
      backgroundColor: _background,
      appBar: AppBar(
        title: const Text(
          'Notifications',
          style: TextStyle(
            color: _navy,
            fontWeight: FontWeight.w800,
          ),
        ),
        actions: [
          StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
            stream: notificationsRef.snapshots(),
            builder: (context, snapshot) {
              final docs = snapshot.data?.docs ?? [];

              final unread = docs
                  .where((doc) => doc.data()['isRead'] != true)
                  .toList();

              if (unread.isEmpty) {
                return const SizedBox.shrink();
              }

              return TextButton(
                onPressed: () async {
                  try {
                    await markAllAsRead(unread);
                  } catch (e) {
                    if (!context.mounted) return;

                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text('Could not update notifications: $e'),
                      ),
                    );
                  }
                },
                child: const Text(
                  'Read all',
                  style: TextStyle(
                    color: _primaryBlue,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              );
            },
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
        stream: notificationsRef
            .orderBy('createdAt', descending: true)
            .snapshots(),
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return const Center(
              child: Padding(
                padding: EdgeInsets.all(24),
                child: Text(
                  'Could not load notifications. Please check Firestore rules.',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: _muted),
                ),
              ),
            );
          }

          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(
              child: CircularProgressIndicator(color: _primaryBlue),
            );
          }

          final notifications = snapshot.data?.docs ?? [];

          if (notifications.isEmpty) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(30),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 100,
                      height: 100,
                      decoration: BoxDecoration(
                        color: _lightBlue,
                        borderRadius: BorderRadius.circular(30),
                      ),
                      child: const Icon(
                        Icons.notifications_none_rounded,
                        color: _primaryBlue,
                        size: 48,
                      ),
                    ),
                    const SizedBox(height: 22),
                    const Text(
                      'You are all caught up!',
                      style: TextStyle(
                        color: _navy,
                        fontSize: 21,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      'New updates from your projects and teammates will appear here.',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: _muted,
                        height: 1.6,
                      ),
                    ),
                  ],
                ),
              ),
            );
          }

          return ListView.separated(
            padding: const EdgeInsets.all(16),
            itemCount: notifications.length,
            separatorBuilder: (_, _)  => const SizedBox(height: 10),
            itemBuilder: (context, index) {
              final notification = notifications[index];
              final data = notification.data();

              final title = data['title']?.toString() ?? 'Notification';
              final body = data['body']?.toString() ?? '';
              final type = data['type']?.toString() ?? '';
              final isRead = data['isRead'] == true;

              return Dismissible(
                key: ValueKey(notification.id),
                direction: DismissDirection.endToStart,
                background: Container(
                  alignment: Alignment.centerRight,
                  padding: const EdgeInsets.only(right: 22),
                  decoration: BoxDecoration(
                    color: Colors.red.shade400,
                    borderRadius: BorderRadius.circular(17),
                  ),
                  child: const Icon(
                    Icons.delete_outline_rounded,
                    color: Colors.white,
                  ),
                ),
                onDismissed: (_) async {
                  try {
                    await deleteNotification(notification.reference);
                  } catch (_) {
                    if (!context.mounted) return;

                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Could not delete notification.'),
                      ),
                    );
                  }
                },
                child: Material(
                  color: isRead ? Colors.white : const Color(0xFFEDF5FF),
                  borderRadius: BorderRadius.circular(17),
                  child: InkWell(
                    borderRadius: BorderRadius.circular(17),
                    onTap: () async {
                      if (!isRead) {
                        try {
                          await notification.reference.update({
                            'isRead': true,
                          });
                        } catch (e) {
                          if (!context.mounted) return;

                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text('Could not update notification: $e'),
                            ),
                          );
                        }
                      }
                    },
                    child: Container(
                      padding: const EdgeInsets.all(15),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(17),
                        border: Border.all(
                          color: const Color(0xFFE4EDF8),
                        ),
                      ),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Container(
                            width: 47,
                            height: 47,
                            decoration: BoxDecoration(
                              color: _lightBlue,
                              borderRadius: BorderRadius.circular(14),
                            ),
                            child: Icon(
                              notificationIcon(type),
                              color: _primaryBlue,
                              size: 24,
                            ),
                          ),
                          const SizedBox(width: 13),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  title,
                                  style: const TextStyle(
                                    color: _navy,
                                    fontWeight: FontWeight.w800,
                                    fontSize: 14,
                                  ),
                                ),
                                if (body.isNotEmpty) ...[
                                  const SizedBox(height: 5),
                                  Text(
                                    body,
                                    style: const TextStyle(
                                      color: _muted,
                                      fontSize: 13,
                                      height: 1.4,
                                    ),
                                  ),
                                ],
                                const SizedBox(height: 8),
                                Text(
                                  timeAgo(data['createdAt']),
                                  style: const TextStyle(
                                    color: _muted,
                                    fontSize: 11,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          if (!isRead)
                            Container(
                              width: 9,
                              height: 9,
                              margin: const EdgeInsets.only(top: 5),
                              decoration: const BoxDecoration(
                                color: _primaryBlue,
                                shape: BoxShape.circle,
                              ),
                            ),
                        ],
                      ),
                    ),
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
