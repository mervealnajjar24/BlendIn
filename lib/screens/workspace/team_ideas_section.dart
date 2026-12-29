// FİKİRLER BÖLÜMÜ
// Üyeler fikir ekler, oy verir ve yorum yapar.
// عربي: أفكار الفريق.
// Workspace > Ideas: the list of ideas and the form for adding one.
import 'package:blendin/screens/workspace/idea_card.dart';
import 'package:blendin/services/notification_service.dart';
import 'package:blendin/theme/app_colors.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

class TeamIdeasSection extends StatefulWidget {
  final String projectId;

  const TeamIdeasSection({super.key, required this.projectId});

  @override
  State<TeamIdeasSection> createState() => _TeamIdeasSectionState();
}

class _TeamIdeasSectionState extends State<TeamIdeasSection> {
  final titleController = TextEditingController();
  final descriptionController = TextEditingController();

  bool isSaving = false;

  CollectionReference<Map<String, dynamic>> get ideasRef => FirebaseFirestore
      .instance
      .collection('projects')
      .doc(widget.projectId)
      .collection('ideas');

  @override
  void dispose() {
    titleController.dispose();
    descriptionController.dispose();
    super.dispose();
  }

  Future<String> getCurrentUserName(User user) async {
    try {
      final doc = await FirebaseFirestore.instance
          .collection('users')
          .doc(user.uid)
          .get();

      final data = doc.data();

      final displayName = data?['displayName']?.toString().trim() ?? '';

      if (displayName.isNotEmpty) {
        return displayName;
      }
    } catch (_) {}

    return currentUserName();
  }

  // FİKİR EKLEME
  Future<void> addIdea() async {
    final user = FirebaseAuth.instance.currentUser;

    final title = titleController.text.trim();
    final description = descriptionController.text.trim();

    if (user == null || title.isEmpty || isSaving) return;

    if (title.length > 150 || description.length > 2000) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('The title or description is too long.')),
      );
      return;
    }

    setState(() => isSaving = true);

    try {
      final userName = await getCurrentUserName(user);

      await ideasRef.add({
        'title': title,
        'description': description,
        'createdBy': user.uid,
        'createdByName': userName,
        'createdAt': FieldValue.serverTimestamp(),
      });

      if (!mounted) return;

      titleController.clear();
      descriptionController.clear();

      Navigator.pop(context);

      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Idea added successfully!')));
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Could not add idea: $e'),
          duration: const Duration(seconds: 6),
        ),
      );
    } finally {
      if (mounted) {
        setState(() => isSaving = false);
      }
    }
  }

  Future<void> showAddIdeaDialog() async {
    titleController.clear();
    descriptionController.clear();

    await showDialog(
      context: context,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              title: const Text('Share a New Idea'),
              content: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    TextField(
                      controller: titleController,
                      maxLength: 150,
                      decoration: const InputDecoration(
                        labelText: 'Idea title',
                        hintText: 'Enter your idea title',
                        border: OutlineInputBorder(),
                      ),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: descriptionController,
                      maxLength: 2000,
                      maxLines: 4,
                      decoration: const InputDecoration(
                        labelText: 'Description',
                        hintText: 'Explain your idea...',
                        border: OutlineInputBorder(),
                        alignLabelWithHint: true,
                      ),
                    ),
                  ],
                ),
              ),
              actions: [
                TextButton(
                  onPressed: isSaving
                      ? null
                      : () => Navigator.pop(dialogContext),
                  child: const Text('Cancel'),
                ),
                FilledButton.icon(
                  onPressed: isSaving
                      ? null
                      : () {
                          setDialogState(() {});
                          addIdea();
                        },
                  icon: isSaving
                      ? const SizedBox(
                          width: 16,
                          height: 16,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white,
                          ),
                        )
                      : const Icon(Icons.send),
                  label: Text(isSaving ? 'Publishing...' : 'Publish'),
                ),
              ],
            );
          },
        );
      },
    );
  }

  // FİKİR SİLME: sadece fikrin sahibi veya lider silebilir.
  Future<void> deleteIdea(String ideaId) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Delete idea?'),
        content: const Text('Are you sure you want to delete this idea?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Delete', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );

    if (confirmed != true) return;

    try {
      await ideasRef.doc(ideaId).delete();

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Idea deleted successfully.')),
      );
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Could not delete idea: $e')));
    }
  }

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;

    if (user == null) {
      return const Center(child: Text('Please sign in to view team ideas.'));
    }

    return StreamBuilder<DocumentSnapshot<Map<String, dynamic>>>(
      stream: FirebaseFirestore.instance
          .collection('projects')
          .doc(widget.projectId)
          .snapshots(),
      builder: (context, projectSnapshot) {
        if (projectSnapshot.hasError) {
          return const Center(
            child: Text('Could not load project information.'),
          );
        }

        if (!projectSnapshot.hasData) {
          return const Center(
            child: CircularProgressIndicator(color: primaryBlue),
          );
        }

        final project = projectSnapshot.data!.data() ?? {};
        final ownerId = project['ownerId']?.toString() ?? '';
        final isLeader = user.uid == ownerId;

        return Column(
          children: [
            Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  const Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Team Ideas',
                          style: TextStyle(
                            color: navy,
                            fontSize: 21,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        SizedBox(height: 4),
                        Text(
                          'Share, discuss and vote for ideas.',
                          style: TextStyle(color: mutedText, fontSize: 12),
                        ),
                      ],
                    ),
                  ),
                  FilledButton.icon(
                    onPressed: showAddIdeaDialog,
                    icon: const Icon(Icons.add, size: 19),
                    label: const Text('Add Idea'),
                    style: FilledButton.styleFrom(backgroundColor: primaryBlue),
                  ),
                ],
              ),
            ),

            Expanded(
              child: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
                stream: ideasRef
                    .orderBy('createdAt', descending: true)
                    .snapshots(),
                builder: (context, snapshot) {
                  if (snapshot.hasError) {
                    return const Center(
                      child: Padding(
                        padding: EdgeInsets.all(20),
                        child: Text(
                          'Could not load ideas. Check Firestore Rules.',
                          textAlign: TextAlign.center,
                        ),
                      ),
                    );
                  }

                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const Center(
                      child: CircularProgressIndicator(color: primaryBlue),
                    );
                  }

                  final ideas = snapshot.data?.docs ?? [];

                  if (ideas.isEmpty) {
                    return Center(
                      child: Padding(
                        padding: const EdgeInsets.all(28),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(
                              Icons.lightbulb_outline,
                              size: 65,
                              color: primaryBlue,
                            ),
                            const SizedBox(height: 16),
                            const Text(
                              'No Ideas Yet',
                              style: TextStyle(
                                color: navy,
                                fontSize: 20,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                            const SizedBox(height: 8),
                            const Text(
                              'Be the first to share an idea with your team!',
                              textAlign: TextAlign.center,
                              style: TextStyle(color: mutedText, height: 1.5),
                            ),
                            const SizedBox(height: 18),
                            FilledButton.icon(
                              onPressed: showAddIdeaDialog,
                              icon: const Icon(Icons.add),
                              label: const Text('Create First Idea'),
                            ),
                          ],
                        ),
                      ),
                    );
                  }

                  return ListView.builder(
                    padding: const EdgeInsets.fromLTRB(16, 0, 16, 20),
                    itemCount: ideas.length,
                    itemBuilder: (context, index) {
                      final ideaDoc = ideas[index];
                      final idea = ideaDoc.data();

                      final creatorId = idea['createdBy']?.toString() ?? '';

                      final canDelete = creatorId == user.uid || isLeader;

                      return IdeaCard(
                        key: ValueKey(ideaDoc.id),
                        projectId: widget.projectId,
                        ideaId: ideaDoc.id,
                        idea: idea,
                        canDelete: canDelete,
                        onDelete: () => deleteIdea(ideaDoc.id),
                      );
                    },
                  );
                },
              ),
            ),
          ],
        );
      },
    );
  }
}
