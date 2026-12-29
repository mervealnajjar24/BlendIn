// YORUM PENCERESİ
// Bir fikrin yorumlarını gösterir ve yeni yorum ekler.
// عربي: التعليقات.
// The dialog that shows and adds comments on an idea.
import 'package:blendin/services/notification_service.dart';
import 'package:blendin/theme/app_colors.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

class IdeaCommentsDialog extends StatefulWidget {
  final CollectionReference<Map<String, dynamic>> commentsRef;

  const IdeaCommentsDialog({super.key, required this.commentsRef});

  @override
  State<IdeaCommentsDialog> createState() => _IdeaCommentsDialogState();
}

class _IdeaCommentsDialogState extends State<IdeaCommentsDialog> {
  final commentController = TextEditingController();

  bool isSending = false;

  @override
  void dispose() {
    commentController.dispose();
    super.dispose();
  }

  Future<String> getUserName(User user) async {
    try {
      final doc = await FirebaseFirestore.instance
          .collection('users')
          .doc(user.uid)
          .get();

      final name = doc.data()?['displayName']?.toString().trim() ?? '';

      if (name.isNotEmpty) return name;
    } catch (_) {}

    return currentUserName();
  }

  // YORUM GÖNDERME
  Future<void> sendComment() async {
    final user = FirebaseAuth.instance.currentUser;
    final text = commentController.text.trim();

    if (user == null || text.isEmpty || isSending) return;

    if (text.length > 1000) return;

    setState(() => isSending = true);

    try {
      final userName = await getUserName(user);

      await widget.commentsRef.add({
        'text': text,
        'createdBy': user.uid,
        'createdByName': userName,
        'createdAt': FieldValue.serverTimestamp(),
      });

      commentController.clear();
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Could not send comment: $e')));
    } finally {
      if (mounted) {
        setState(() => isSending = false);
      }
    }
  }

  // YORUM SİLME
  Future<void> deleteComment(String commentId) async {
    try {
      await widget.commentsRef.doc(commentId).delete();
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Could not delete comment: $e')));
    }
  }

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;

    return AlertDialog(
      title: const Text('Idea Discussion'),
      content: SizedBox(
        width: 420,
        height: 420,
        child: Column(
          children: [
            Expanded(
              child: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
                stream: widget.commentsRef.orderBy('createdAt').snapshots(),
                builder: (context, snapshot) {
                  if (snapshot.hasError) {
                    return const Center(
                      child: Text('Could not load comments.'),
                    );
                  }

                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const Center(
                      child: CircularProgressIndicator(color: primaryBlue),
                    );
                  }

                  final comments = snapshot.data?.docs ?? [];

                  if (comments.isEmpty) {
                    return const Center(
                      child: Text(
                        'No comments yet. Start the discussion!',
                        textAlign: TextAlign.center,
                        style: TextStyle(color: mutedText),
                      ),
                    );
                  }

                  return ListView.builder(
                    itemCount: comments.length,
                    itemBuilder: (context, index) {
                      final doc = comments[index];
                      final data = doc.data();

                      final creatorId = data['createdBy']?.toString() ?? '';

                      final canDelete = user != null && creatorId == user.uid;

                      return Container(
                        margin: const EdgeInsets.only(bottom: 10),
                        padding: const EdgeInsets.all(11),
                        decoration: BoxDecoration(
                          color: backgroundBlue,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Expanded(
                                  child: Text(
                                    data['createdByName']?.toString() ??
                                        'Team member',
                                    style: const TextStyle(
                                      color: navy,
                                      fontWeight: FontWeight.w800,
                                      fontSize: 12,
                                    ),
                                  ),
                                ),
                                if (canDelete)
                                  InkWell(
                                    onTap: () => deleteComment(doc.id),
                                    child: const Icon(
                                      Icons.delete_outline,
                                      size: 18,
                                      color: Colors.red,
                                    ),
                                  ),
                              ],
                            ),
                            const SizedBox(height: 6),
                            Text(
                              data['text']?.toString() ?? '',
                              style: const TextStyle(color: navy, height: 1.4),
                            ),
                          ],
                        ),
                      );
                    },
                  );
                },
              ),
            ),

            const Divider(),

            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: commentController,
                    maxLength: 1000,
                    minLines: 1,
                    maxLines: 3,
                    decoration: const InputDecoration(
                      hintText: 'Write a comment...',
                      counterText: '',
                      border: OutlineInputBorder(),
                      contentPadding: EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 10,
                      ),
                    ),
                    onSubmitted: (_) => sendComment(),
                  ),
                ),
                const SizedBox(width: 8),
                IconButton.filled(
                  onPressed: isSending ? null : sendComment,
                  icon: isSending
                      ? const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white,
                          ),
                        )
                      : const Icon(Icons.send),
                  style: IconButton.styleFrom(
                    backgroundColor: primaryBlue,
                    foregroundColor: Colors.white,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Close'),
        ),
      ],
    );
  }
}
