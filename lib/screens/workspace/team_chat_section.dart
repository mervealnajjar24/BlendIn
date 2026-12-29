// EKİP SOHBETİ
// Sadece ekip üyeleri okuyabilir ve yazabilir.
// عربي: شات الفريق.
// Workspace > Chat: messages between the team members.
import 'package:blendin/services/member_names.dart';
import 'package:blendin/theme/app_colors.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

class TeamChatSection extends StatefulWidget {
  final String projectId;

  const TeamChatSection({super.key, required this.projectId});

  @override
  State<TeamChatSection> createState() => _TeamChatSectionState();
}

class _TeamChatSectionState extends State<TeamChatSection> {
  final messageController = TextEditingController();
  bool isSending = false;

  @override
  void dispose() {
    messageController.dispose();
    super.dispose();
  }

  // MESAJ GÖNDERME: mesaj, projenin messages alt koleksiyonuna eklenir.
  Future<void> sendMessage() async {
    final user = FirebaseAuth.instance.currentUser;
    final message = messageController.text.trim();

    if (user == null || message.isEmpty || isSending) return;

    setState(() => isSending = true);

    try {
      await FirebaseFirestore.instance
          .collection('projects')
          .doc(widget.projectId)
          .collection('messages')
          .add({
            'text': message,
            'senderId': user.uid,
            // Saat sunucudan alınır, mesajlar buna göre sıralanır.
            'createdAt': FieldValue.serverTimestamp(),
          });

      messageController.clear();
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Send failed: $e'),
            duration: const Duration(seconds: 8),
          ),
        );
      }
    } finally {
      if (mounted) setState(() => isSending = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;

    if (user == null) {
      return const Center(child: Text('Please sign in to use chat.'));
    }

    final messagesStream = FirebaseFirestore.instance
        .collection('projects')
        .doc(widget.projectId)
        .collection('messages')
        .orderBy('createdAt', descending: true)
        .snapshots();

    return Column(
      children: [
        Expanded(
          // CANLI SOHBET: StreamBuilder yeni mesajı hemen gösterir.
          // عربي: التحديث الفوري.
          child: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
            stream: messagesStream,
            builder: (context, snapshot) {
              if (snapshot.hasError) {
                return const Center(
                  child: Text(
                    'Could not load messages. Check Firestore rules.',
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
                return const Center(
                  child: Padding(
                    padding: EdgeInsets.all(24),
                    child: Text(
                      'No messages yet. Say hello to your team!',
                      textAlign: TextAlign.center,
                      style: TextStyle(color: mutedText),
                    ),
                  ),
                );
              }

              return ListView.builder(
                reverse: true,
                padding: const EdgeInsets.all(16),
                itemCount: messages.length,
                itemBuilder: (context, index) {
                  final data = messages[index].data();
                  final isMine = data['senderId'] == user.uid;
                  final text = data['text']?.toString() ?? '';
                  final senderId = data['senderId']?.toString() ?? '';

                  return Align(
                    alignment: isMine
                        ? Alignment.centerRight
                        : Alignment.centerLeft,
                    child: Container(
                      constraints: BoxConstraints(
                        maxWidth: MediaQuery.of(context).size.width * 0.75,
                      ),
                      margin: const EdgeInsets.only(bottom: 12),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 10,
                      ),
                      decoration: BoxDecoration(
                        color: isMine ? primaryBlue : Colors.white,
                        borderRadius: BorderRadius.circular(16),
                        border: isMine
                            ? null
                            : Border.all(color: const Color(0xFFE4EDF8)),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          FutureBuilder<String>(
                            future: getMemberName(senderId),
                            builder: (context, name) => Text(
                              isMine ? 'You' : name.data ?? '...',
                              style: TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w700,
                                color: isMine ? Colors.white70 : mutedText,
                              ),
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            text,
                            style: TextStyle(
                              color: isMine ? Colors.white : navy,
                              fontSize: 15,
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              );
            },
          ),
        ),
        SafeArea(
          top: false,
          child: Container(
            padding: const EdgeInsets.fromLTRB(12, 10, 12, 12),
            decoration: const BoxDecoration(
              color: Colors.white,
              border: Border(top: BorderSide(color: Color(0xFFE4EDF8))),
            ),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: messageController,
                    textCapitalization: TextCapitalization.sentences,
                    minLines: 1,
                    maxLines: 4,
                    onSubmitted: (_) => sendMessage(),
                    decoration: InputDecoration(
                      hintText: 'Write a message...',
                      filled: true,
                      fillColor: backgroundBlue,
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 12,
                      ),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(24),
                        borderSide: BorderSide.none,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                IconButton.filled(
                  onPressed: isSending ? null : sendMessage,
                  icon: isSending
                      ? const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white,
                          ),
                        )
                      : const Icon(Icons.send_rounded),
                  style: IconButton.styleFrom(
                    backgroundColor: primaryBlue,
                    foregroundColor: Colors.white,
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
