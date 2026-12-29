// ÖZEL SOHBET SAYFASI
// İki öğrenci arasındaki özel mesajlaşma.
// عربي: الشات الخاص بين شخصين.
// A private chat between two students.
import 'dart:async';

import 'package:blendin/services/notification_service.dart';
import 'package:blendin/theme/app_colors.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

class PrivateChatScreen extends StatefulWidget {
  final Map<String, dynamic> otherProfile;

  const PrivateChatScreen({super.key, required this.otherProfile});

  @override
  State<PrivateChatScreen> createState() => _PrivateChatScreenState();
}

class _PrivateChatScreenState extends State<PrivateChatScreen> {
  final TextEditingController messageController = TextEditingController();
  final ScrollController scrollController = ScrollController();

  late final User currentUser;
  late final String otherUid;
  late final String chatId;
  late final DocumentReference<Map<String, dynamic>> chatRef;
  late final Future<void> chatReady;

  bool isSending = false;

  @override
  void initState() {
    super.initState();

    currentUser = FirebaseAuth.instance.currentUser!;
    otherUid = (widget.otherProfile['uid'] ?? '').toString();

    // SOHBET KİMLİĞİ: iki UID sıralanıp birleştirilir (uid1_uid2).
    // Böylece aynı iki kişi için hep tek sohbet olur.
    // عربي: منشان ما تنعمل محادثتين.
    final participantIds = [currentUser.uid, otherUid]..sort();
    chatId = participantIds.join('_');

    chatRef = FirebaseFirestore.instance
        .collection('private_chats')
        .doc(chatId);

    chatReady = ensureChat();
    unawaited(markNotificationAsRead());
  }

  // Opening the chat clears its notification, if there is one.
  Future<void> markNotificationAsRead() async {
    try {
      await FirebaseFirestore.instance
          .collection('users')
          .doc(currentUser.uid)
          .collection('notifications')
          .doc('message_$chatId')
          .update({'isRead': true});
    } catch (_) {
      // There is no notification for this chat.
    }
  }

  // Sohbet yoksa oluşturur, varsa erişim iznini kontrol eder.
  Future<void> ensureChat() async {
    if (otherUid.isEmpty || otherUid == currentUser.uid) {
      throw Exception('Invalid conversation participant.');
    }

    final snapshot = await chatRef.get();

    if (!snapshot.exists) {
      await chatRef.set({
        'participants': [currentUser.uid, otherUid]..sort(),
        'createdAt': FieldValue.serverTimestamp(),
        'updatedAt': FieldValue.serverTimestamp(),
      });
    } else {
      final participants = List<String>.from(
        snapshot.data()?['participants'] ?? [],
      );

      if (!participants.contains(currentUser.uid) ||
          !participants.contains(otherUid)) {
        throw Exception('You cannot access this conversation.');
      }
    }
  }

  // MESAJ GÖNDERME: mesaj Firestore'a eklenir, son mesaj güncellenir, bildirim yazılır.
  Future<void> sendMessage() async {
    final text = messageController.text.trim();

    if (text.isEmpty || isSending) return;

    setState(() => isSending = true);

    try {
      await chatReady;

      await chatRef.collection('messages').add({
        'text': text,
        'senderId': currentUser.uid,
        // Saat telefondan değil, sunucudan alınır.
        // عربي: وقت السيرفر، مو وقت التليفون.
        'createdAt': FieldValue.serverTimestamp(),
      });

      await chatRef.update({
        'lastMessage': text,
        'lastMessageAt': FieldValue.serverTimestamp(),
        'updatedAt': FieldValue.serverTimestamp(),
      });

      unawaited(
        sendNotification(
          recipientId: otherUid,
          type: 'message',
          sourceId: chatId,
          title: 'New message from ${currentUserName()}',
          body: text,
        ),
      );

      messageController.clear();
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Could not send message: $e'),
          duration: const Duration(seconds: 5),
        ),
      );
    } finally {
      if (mounted) {
        setState(() => isSending = false);
      }
    }
  }

  @override
  void dispose() {
    messageController.dispose();
    scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final name = (widget.otherProfile['displayName'] ?? 'Student').toString();

    return Scaffold(
      backgroundColor: const Color(0xFFF5F9FF),
      appBar: AppBar(
        backgroundColor: Colors.white,
        titleSpacing: 0,
        title: Row(
          children: [
            CircleAvatar(
              backgroundColor: lightBlue,
              child: Text(
                name.isNotEmpty ? name[0].toUpperCase() : 'S',
                style: const TextStyle(
                  color: primaryBlue,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
            const SizedBox(width: 11),
            Expanded(
              child: Text(
                name,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  color: navy,
                  fontSize: 17,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
          ],
        ),
      ),
      body: Column(
        children: [
          Expanded(
            child: FutureBuilder<void>(
              future: chatReady,
              builder: (context, readySnapshot) {
                if (readySnapshot.hasError) {
                  return Center(
                    child: Padding(
                      padding: const EdgeInsets.all(24),
                      child: Text(
                        'Could not open this conversation:\n'
                        '${readySnapshot.error}',
                        textAlign: TextAlign.center,
                        style: const TextStyle(color: mutedText),
                      ),
                    ),
                  );
                }

                if (readySnapshot.connectionState == ConnectionState.waiting) {
                  return const Center(
                    child: CircularProgressIndicator(color: primaryBlue),
                  );
                }

                // CANLI MESAJLAR: yeni mesaj gelince ekran kendiliğinden güncellenir.
                return StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
                  stream: chatRef
                      .collection('messages')
                      .orderBy('createdAt', descending: true)
                      .snapshots(),
                  builder: (context, snapshot) {
                    if (snapshot.hasError) {
                      return const Center(
                        child: Text(
                          'Could not load messages. Check Firestore rules.',
                          textAlign: TextAlign.center,
                          style: TextStyle(color: mutedText),
                        ),
                      );
                    }

                    if (snapshot.connectionState == ConnectionState.waiting) {
                      return const Center(
                        child: CircularProgressIndicator(color: primaryBlue),
                      );
                    }

                    final messages = snapshot.data?.docs ?? [];

                    if (messages.isEmpty) {
                      return Center(
                        child: Padding(
                          padding: const EdgeInsets.all(28),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Container(
                                width: 75,
                                height: 75,
                                decoration: BoxDecoration(
                                  color: lightBlue,
                                  borderRadius: BorderRadius.circular(25),
                                ),
                                child: const Icon(
                                  Icons.chat_bubble_outline_rounded,
                                  color: primaryBlue,
                                  size: 37,
                                ),
                              ),
                              const SizedBox(height: 16),
                              const Text(
                                'Start a conversation',
                                style: TextStyle(
                                  color: navy,
                                  fontSize: 18,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                              const SizedBox(height: 7),
                              const Text(
                                'Say hello and start connecting!',
                                textAlign: TextAlign.center,
                                style: TextStyle(color: mutedText),
                              ),
                            ],
                          ),
                        ),
                      );
                    }

                    return ListView.builder(
                      controller: scrollController,
                      reverse: true,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 18,
                      ),
                      itemCount: messages.length,
                      itemBuilder: (context, index) {
                        final message = messages[index].data();

                        final isMine = message['senderId'] == currentUser.uid;

                        final messageText = (message['text'] ?? '').toString();

                        return Align(
                          alignment: isMine
                              ? Alignment.centerRight
                              : Alignment.centerLeft,
                          child: Container(
                            constraints: BoxConstraints(
                              maxWidth:
                                  MediaQuery.of(context).size.width * 0.78,
                            ),
                            margin: const EdgeInsets.only(bottom: 11),
                            padding: const EdgeInsets.symmetric(
                              horizontal: 15,
                              vertical: 11,
                            ),
                            decoration: BoxDecoration(
                              color: isMine ? primaryBlue : Colors.white,
                              borderRadius: BorderRadius.only(
                                topLeft: const Radius.circular(17),
                                topRight: const Radius.circular(17),
                                bottomLeft: Radius.circular(isMine ? 17 : 4),
                                bottomRight: Radius.circular(isMine ? 4 : 17),
                              ),
                              border: isMine
                                  ? null
                                  : Border.all(color: const Color(0xFFE4EDF8)),
                            ),
                            child: Text(
                              messageText,
                              style: TextStyle(
                                color: isMine ? Colors.white : navy,
                                fontSize: 14,
                                height: 1.4,
                              ),
                            ),
                          ),
                        );
                      },
                    );
                  },
                );
              },
            ),
          ),

          Container(
            padding: const EdgeInsets.fromLTRB(13, 12, 13, 16),
            decoration: const BoxDecoration(
              color: Colors.white,
              border: Border(top: BorderSide(color: Color(0xFFE4EDF8))),
            ),
            child: SafeArea(
              top: false,
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Expanded(
                    child: TextField(
                      controller: messageController,
                      minLines: 1,
                      maxLines: 4,
                      textCapitalization: TextCapitalization.sentences,
                      decoration: InputDecoration(
                        hintText: 'Write a message...',
                        hintStyle: const TextStyle(color: mutedText),
                        filled: true,
                        fillColor: const Color(0xFFF5F9FF),
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 12,
                        ),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(22),
                          borderSide: BorderSide.none,
                        ),
                      ),
                      onSubmitted: (_) => sendMessage(),
                    ),
                  ),
                  const SizedBox(width: 9),
                  SizedBox(
                    width: 47,
                    height: 47,
                    child: FilledButton(
                      onPressed: isSending ? null : sendMessage,
                      style: FilledButton.styleFrom(
                        padding: EdgeInsets.zero,
                        backgroundColor: primaryBlue,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                      ),
                      child: isSending
                          ? const SizedBox(
                              width: 19,
                              height: 19,
                              child: CircularProgressIndicator(
                                color: Colors.white,
                                strokeWidth: 2,
                              ),
                            )
                          : const Icon(
                              Icons.send_rounded,
                              color: Colors.white,
                              size: 21,
                            ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
