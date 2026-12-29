// BİR FİKRİN KARTI
// Oy sayısı ve yorum sayısı burada görünür.
// عربي: بطاقة الفكرة.
// One idea, with its votes and comment count.
import 'package:blendin/screens/workspace/idea_comments_dialog.dart';
import 'package:blendin/theme/app_colors.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

class IdeaCard extends StatelessWidget {
  final String projectId;
  final String ideaId;
  final Map<String, dynamic> idea;
  final bool canDelete;
  final VoidCallback onDelete;

  const IdeaCard({
    super.key,
    required this.projectId,
    required this.ideaId,
    required this.idea,
    required this.canDelete,
    required this.onDelete,
  });

  CollectionReference<Map<String, dynamic>> get votesRef => FirebaseFirestore
      .instance
      .collection('projects')
      .doc(projectId)
      .collection('ideas')
      .doc(ideaId)
      .collection('votes');

  CollectionReference<Map<String, dynamic>> get commentsRef => FirebaseFirestore
      .instance
      .collection('projects')
      .doc(projectId)
      .collection('ideas')
      .doc(ideaId)
      .collection('comments');

  // OYLAMA: oy verilmişse geri alır, verilmemişse ekler.
  // Belge kimliği kullanıcının UID'si olduğu için herkes bir kez oy verebilir.
  // عربي: كل شخص إله صوت واحد.
  Future<void> toggleVote(BuildContext context, bool alreadyVoted) async {
    final user = FirebaseAuth.instance.currentUser;

    if (user == null) return;

    final voteRef = votesRef.doc(user.uid);

    try {
      if (alreadyVoted) {
        await voteRef.delete();
      } else {
        await voteRef.set({
          'userId': user.uid,
          'createdAt': FieldValue.serverTimestamp(),
        });
      }
    } catch (e) {
      if (!context.mounted) return;

      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Could not update vote: $e')));
    }
  }

  void openComments(BuildContext context) {
    showDialog(
      context: context,
      builder: (_) => IdeaCommentsDialog(commentsRef: commentsRef),
    );
  }

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;
    final title = idea['title']?.toString() ?? 'Untitled idea';
    final description = idea['description']?.toString() ?? '';
    final creatorName = idea['createdByName']?.toString() ?? 'Team member';

    return Card(
      color: Colors.white,
      elevation: 0,
      margin: const EdgeInsets.only(bottom: 13),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
        side: const BorderSide(color: Color(0xFFE4EDF8)),
      ),
      child: Padding(
        padding: const EdgeInsets.all(15),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: const Color(0xFFDCEEFF),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Icon(
                    Icons.lightbulb_outline,
                    color: primaryBlue,
                    size: 23,
                  ),
                ),
                const SizedBox(width: 11),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: const TextStyle(
                          color: navy,
                          fontSize: 16,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'By $creatorName',
                        style: const TextStyle(color: mutedText, fontSize: 12),
                      ),
                    ],
                  ),
                ),
                if (canDelete)
                  IconButton(
                    tooltip: 'Delete idea',
                    onPressed: onDelete,
                    icon: const Icon(Icons.delete_outline, color: Colors.red),
                  ),
              ],
            ),

            if (description.isNotEmpty) ...[
              const SizedBox(height: 14),
              Text(
                description,
                style: const TextStyle(color: navy, height: 1.5),
              ),
            ],

            const Divider(height: 25),

            Row(
              children: [
                StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
                  stream: votesRef.snapshots(),
                  builder: (context, snapshot) {
                    final votes = snapshot.data?.docs ?? [];

                    final alreadyVoted =
                        user != null && votes.any((doc) => doc.id == user.uid);

                    return TextButton.icon(
                      onPressed: user == null
                          ? null
                          : () => toggleVote(context, alreadyVoted),
                      icon: Icon(
                        alreadyVoted ? Icons.thumb_up : Icons.thumb_up_outlined,
                        color: alreadyVoted ? primaryBlue : mutedText,
                      ),
                      label: Text(
                        'Vote (${votes.length})',
                        style: TextStyle(
                          color: alreadyVoted ? primaryBlue : mutedText,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    );
                  },
                ),

                const Spacer(),

                StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
                  stream: commentsRef.snapshots(),
                  builder: (context, snapshot) {
                    final count = snapshot.data?.docs.length ?? 0;

                    return TextButton.icon(
                      onPressed: () => openComments(context),
                      icon: const Icon(
                        Icons.chat_bubble_outline,
                        color: mutedText,
                      ),
                      label: Text(
                        'Comments ($count)',
                        style: const TextStyle(color: mutedText),
                      ),
                    );
                  },
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
