// BİLDİRİM SERVİSİ
// Başka bir kullanıcıya uygulama içi bildirim yazar.
// عربي: إرسال الإشعارات.
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

/// Writes one in-app notification for another user.
///
/// The document ID is built from [type] and its source, so repeating the same
/// event updates one notification instead of filling the list. firestore.rules
/// checks the same ID, and refuses the write if the recipient turned this kind
/// of notification off.
///
/// [sourceId] is the project ID, or the chat ID when [type] is 'message'.
Future<void> sendNotification({
  required String recipientId,
  required String type,
  required String sourceId,
  required String title,
  required String body,
  String? taskId,
}) async {
  final sender = FirebaseAuth.instance.currentUser;

  if (sender == null || recipientId.isEmpty || recipientId == sender.uid) {
    return;
  }

  // Aynı olay tekrar olursa yeni bildirim açılmaz, aynı belge güncellenir.
  final notificationId = switch (type) {
    'join_request' => 'join_request_${sourceId}_${sender.uid}',
    'task' => 'task_$taskId',
    _ => '${type}_$sourceId',
  };

  try {
    await FirebaseFirestore.instance
        .collection('users')
        .doc(recipientId)
        .collection('notifications')
        .doc(notificationId)
        .set({
          'type': type,
          'sourceId': sourceId,
          'taskId': ?taskId,
          'senderId': sender.uid,
          'title': title,
          'body': body.characters.take(120).toString(),
          'isRead': false,
          'createdAt': FieldValue.serverTimestamp(),
        });
  } catch (e) {
    // The main action already succeeded, so a refused notification must not
    // show the sender an error.
    debugPrint('Notification not sent: $e');
  }
}

/// The signed-in user's name, for use in notification text.
String currentUserName() {
  final user = FirebaseAuth.instance.currentUser;
  final name = user?.displayName?.trim() ?? '';

  return name.isNotEmpty ? name : user?.email?.split('@').first ?? 'A student';
}
