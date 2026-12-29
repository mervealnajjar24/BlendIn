
import 'dart:async';

import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:url_launcher/url_launcher.dart';
import '../services/notification_service.dart';

const Color _blue = Color(0xFF3478E5);
const Color _navy = Color(0xFF17365D);
const Color _background = Color(0xFFF5F9FF);
const Color _muted = Color(0xFF74849A);

class ProjectDetailsScreen extends StatelessWidget {
  final String projectId;

  const ProjectDetailsScreen({
    super.key,
    required this.projectId,
  });

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;

    return Scaffold(
      backgroundColor: _background,
      appBar: AppBar(
        title: const Text(
          'Project Details',
          style: TextStyle(
            color: _navy,
            fontWeight: FontWeight.w800,
          ),
        ),
      ),
      body: StreamBuilder<DocumentSnapshot<Map<String, dynamic>>>(
        stream: FirebaseFirestore.instance
            .collection('projects')
            .doc(projectId)
            .snapshots(),
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return const Center(
              child: Text('Could not load project details.'),
            );
          }

          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(
              child: CircularProgressIndicator(color: _blue),
            );
          }

          if (!snapshot.hasData || !snapshot.data!.exists) {
            return const Center(child: Text('Project not found.'));
          }

          final data = snapshot.data!.data()!;
          final title = data['title']?.toString() ?? 'Untitled Project';
          final description = data['description']?.toString() ?? '';
          final category = data['category']?.toString() ?? 'Other';
          final ownerId = data['ownerId']?.toString() ?? '';
          final teamSize = data['teamSize'] is num
              ? (data['teamSize'] as num).toInt()
              : 4;

          final rawIds = data['memberIds'];
          final memberIds = rawIds is List
              ? rawIds.map((id) => id.toString()).toSet().toList()
              : <String>[];

          if (ownerId.isNotEmpty && !memberIds.contains(ownerId)) {
            memberIds.insert(0, ownerId);
          }

          final memberCount = memberIds.length;
          final isMember =
              user != null && memberIds.contains(user.uid);
          final isFull = memberCount >= teamSize;
          final teamComplete = isFull && memberCount == teamSize;

          final rawSkills = data['skills'];
          final skills = rawSkills is List
              ? rawSkills.map((item) => item.toString()).toList()
              : <String>[];

          return ListView(
            padding: const EdgeInsets.all(20),
            children: [
              Container(
                padding: const EdgeInsets.all(22),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(22),
                  border: Border.all(color: const Color(0xFFE4EDF8)),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Icon(
                      Icons.groups_rounded,
                      color: _blue,
                      size: 38,
                    ),
                    const SizedBox(height: 16),
                    Text(
                      title,
                      style: const TextStyle(
                        color: _navy,
                        fontSize: 25,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      category,
                      style: const TextStyle(color: _muted),
                    ),
                    const SizedBox(height: 18),
                    Text(
                      description,
                      style: const TextStyle(
                        color: _muted,
                        height: 1.6,
                      ),
                    ),
                    const SizedBox(height: 20),
                    Row(
                      children: [
                        const Icon(Icons.people_outline, color: _blue),
                        const SizedBox(width: 8),
                        Text(
                          '$memberCount/$teamSize members',
                          style: const TextStyle(
                            color: _navy,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                    if (skills.isNotEmpty) ...[
                      const SizedBox(height: 18),
                      const Text(
                        'Required skills',
                        style: TextStyle(
                          color: _navy,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: skills
                            .map(
                              (skill) => Chip(
                                label: Text(skill),
                                backgroundColor:
                                    const Color(0xFFDCEEFF),
                                side: BorderSide.none,
                              ),
                            )
                            .toList(),
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(height: 20),
              if (isMember && teamComplete)
                FilledButton.icon(
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => TeamWorkspaceScreen(
                          projectId: projectId,
                          projectTitle: title,
                        ),
                      ),
                    );
                  },
                  icon: const Icon(Icons.forum_outlined),
                  label: const Text('Open Team Workspace'),
                  style: FilledButton.styleFrom(
                    backgroundColor: _blue,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                  ),
                )
              else if (isMember)
                const Text(
                  'Team workspace will open when the team is full.',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: _muted),
                )
              else if (isFull)
                const Text(
                  'This team is full and is not accepting new members.',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: _muted),
                )
              else
                const Text(
                  'Join this project to access its team workspace after the team is complete.',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: _muted, height: 1.5),
                ),
            ],
          );
        },
      ),
    );
  }
}


class TeamWorkspaceScreen extends StatelessWidget {
  final String projectId;
  final String projectTitle;

  const TeamWorkspaceScreen({
    super.key,
    required this.projectId,
    required this.projectTitle,
  });

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 5,
      child: Scaffold(
        backgroundColor: _background,
        appBar: AppBar(
          title: Text(
            projectTitle,
            style: const TextStyle(
              color: _navy,
              fontWeight: FontWeight.w800,
            ),
          ),
          bottom: const TabBar(
            isScrollable: true,
            labelColor: _blue,
            unselectedLabelColor: _muted,
            tabs: [
              Tab(
                icon: Icon(Icons.chat_bubble_outline),
                text: 'Chat',
              ),
              Tab(
                icon: Icon(Icons.checklist),
                text: 'Tasks',
              ),
              Tab(
  icon: Icon(Icons.people_alt_outlined),
  text: 'Members',
),
              Tab(
                icon: Icon(Icons.folder_outlined),
                text: 'Files',
              ),
              Tab(
                icon: Icon(Icons.lightbulb_outline),
                text: 'Ideas',
              ),
            ],
          ),
        ),
        body: TabBarView(
          children: [
            _TeamChatSection(projectId: projectId),
           _TeamTasksSection(projectId: projectId),
           _TeamMembersSection(projectId: projectId),
            _ProjectFilesSection(projectId: projectId),
            _TeamIdeasSection(projectId: projectId),
          ],
        ),
      ),
    );
  }
}


class _TeamChatSection extends StatefulWidget {
  final String projectId;

  const _TeamChatSection({required this.projectId});

  @override
  State<_TeamChatSection> createState() => _TeamChatSectionState();
}
class _TeamMembersSection extends StatefulWidget {
  final String projectId;

  const _TeamMembersSection({
    required this.projectId,
  });

  @override
  State<_TeamMembersSection> createState() =>
      _TeamMembersSectionState();
}

class _TeamMembersSectionState
    extends State<_TeamMembersSection> {
  final Map<String, Future<DocumentSnapshot<Map<String, dynamic>>>>
      _memberFutures = {};

  bool isProcessing = false;

  Future<DocumentSnapshot<Map<String, dynamic>>> _getMember(
    String uid,
  ) {
    return _memberFutures.putIfAbsent(
      uid,
      () => FirebaseFirestore.instance
          .collection('users')
          .doc(uid)
          .get(),
    );
  }

  Future<void> changeMembership({
    required String memberId,
    required bool isLeader,
  }) async {
    if (isProcessing) return;

    final currentUser = FirebaseAuth.instance.currentUser;
    if (currentUser == null) return;

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(
          isLeader ? 'Remove member?' : 'Leave team?',
        ),
        content: Text(
          isLeader
              ? 'Are you sure you want to remove this member from the team?'
              : 'Are you sure you want to leave this project team?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: Text(
              isLeader ? 'Remove' : 'Leave',
              style: const TextStyle(color: Colors.red),
            ),
          ),
        ],
      ),
    );

    if (confirmed != true || !mounted) return;

    setState(() => isProcessing = true);

    try {
      final projectRef = FirebaseFirestore.instance
          .collection('projects')
          .doc(widget.projectId);

      await FirebaseFirestore.instance.runTransaction((transaction) async {
        final projectSnapshot = await transaction.get(projectRef);

        if (!projectSnapshot.exists) {
          throw Exception('Project not found.');
        }

        final project = projectSnapshot.data()!;

        final ownerId = project['ownerId']?.toString() ?? '';

        final rawMemberIds = project['memberIds'];
        final memberIds = rawMemberIds is List
            ? rawMemberIds.map((id) => id.toString()).toList()
            : <String>[];

        final rawFormerMembers = project['formerMembers'];
        final formerMembers = rawFormerMembers is List
            ? rawFormerMembers.map((id) => id.toString()).toList()
            : <String>[];

        if (memberId == ownerId) {
          throw Exception('The team leader cannot be removed.');
        }

        if (!memberIds.contains(memberId)) {
          throw Exception('This user is not a current team member.');
        }

        if (isLeader && currentUser.uid != ownerId) {
          throw Exception('Only the team leader can remove members.');
        }

        if (!isLeader && currentUser.uid != memberId) {
          throw Exception('You can only leave the team yourself.');
        }

        memberIds.remove(memberId);

        if (!formerMembers.contains(memberId)) {
          formerMembers.add(memberId);
        }

        transaction.update(projectRef, {
          'memberIds': memberIds,
          'members': memberIds.length,
          'formerMembers': formerMembers,
        });
      });

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            isLeader
                ? 'Member removed successfully.'
                : 'You have left the team.',
          ),
        ),
      );
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Could not update team: $e'),
          duration: const Duration(seconds: 6),
        ),
      );
    } finally {
      if (mounted) {
        setState(() => isProcessing = false);
      }
    }
  }

  Widget buildMemberCard({
    required String uid,
    required String ownerId,
    required bool isFormer,
    required bool isLeader,
    required bool isCurrentUser,
  }) {
    return FutureBuilder<DocumentSnapshot<Map<String, dynamic>>>(
      future: _getMember(uid),
      builder: (context, memberSnapshot) {
        if (memberSnapshot.connectionState == ConnectionState.waiting) {
          return const Card(
            child: ListTile(
              title: Text('Loading member...'),
              leading: CircleAvatar(
                child: CircularProgressIndicator(strokeWidth: 2),
              ),
            ),
          );
        }

        final memberData = memberSnapshot.data?.data() ?? {};

        final displayName =
            memberData['displayName']?.toString().trim() ?? '';

        final email = memberData['email']?.toString().trim() ?? '';

        final name = displayName.isNotEmpty
            ? displayName
            : email.isNotEmpty
                ? email
                : 'Team member';

        final initial = name.isNotEmpty
            ? name.substring(0, 1).toUpperCase()
            : '?';

        final cardColor = isFormer ? const Color(0xFFF0F1F3) : Colors.white;
        final textColor = isFormer ? Colors.grey : _navy;
        final secondaryColor = isFormer ? Colors.grey : _muted;

        return Card(
          color: cardColor,
          elevation: 0,
          margin: const EdgeInsets.only(bottom: 10),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
            side: BorderSide(
              color: isFormer
                  ? const Color(0xFFD5D8DC)
                  : const Color(0xFFE4EDF8),
            ),
          ),
          child: ListTile(
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 14,
              vertical: 8,
            ),
            leading: CircleAvatar(
              radius: 24,
              backgroundColor: isFormer
                  ? const Color(0xFFE0E0E0)
                  : const Color(0xFFDCEEFF),
              child: Text(
                initial,
                style: TextStyle(
                  color: isFormer ? Colors.grey : _blue,
                  fontWeight: FontWeight.w800,
                  fontSize: 18,
                ),
              ),
            ),
            title: Text(
              name,
              style: TextStyle(
                color: textColor,
                fontWeight: FontWeight.w700,
              ),
            ),
            subtitle: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (email.isNotEmpty) ...[
                  const SizedBox(height: 4),
                  Text(
                    email,
                    style: TextStyle(
                      color: secondaryColor,
                      fontSize: 12,
                    ),
                  ),
                ],
                const SizedBox(height: 6),
                Text(
                  isFormer
                      ? 'Former Member'
                      : isLeader
                          ? 'Team Leader'
                          : 'Team Member',
                  style: TextStyle(
                    color: isFormer
                        ? Colors.grey
                        : isLeader
                            ? _blue
                            : _muted,
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
            trailing: isFormer
                ? const Icon(Icons.person_off_outlined, color: Colors.grey)
                : isLeader
                    ? const Icon(
                        Icons.verified_rounded,
                        color: _blue,
                      )
                    : isCurrentUser
                        ? null
                        : FirebaseAuth.instance.currentUser?.uid == ownerId
                            ? IconButton(
                                tooltip: 'Remove member',
                                icon: const Icon(
                                  Icons.person_remove_outlined,
                                  color: Colors.red,
                                ),
                                onPressed: isProcessing
                                    ? null
                                    : () => changeMembership(
                                          memberId: uid,
                                          isLeader: true,
                                        ),
                              )
                            : null,
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final currentUserId =
        FirebaseAuth.instance.currentUser?.uid ?? '';

    return StreamBuilder<DocumentSnapshot<Map<String, dynamic>>>(
      stream: FirebaseFirestore.instance
          .collection('projects')
          .doc(widget.projectId)
          .snapshots(),
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return const Center(
            child: Text('Could not load team members.'),
          );
        }

        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(
            child: CircularProgressIndicator(color: _blue),
          );
        }

        if (!snapshot.hasData || !snapshot.data!.exists) {
          return const Center(child: Text('Project not found.'));
        }

        final project = snapshot.data!.data() ?? {};

        final ownerId = project['ownerId']?.toString() ?? '';

        final rawIds = project['memberIds'];
        final memberIds = rawIds is List
            ? rawIds.map((id) => id.toString()).toSet().toList()
            : <String>[];

        if (ownerId.isNotEmpty && !memberIds.contains(ownerId)) {
          memberIds.insert(0, ownerId);
        }

        final rawFormerMembers = project['formerMembers'];
        final formerMembers = rawFormerMembers is List
            ? rawFormerMembers
                .map((id) => id.toString())
                .where((id) => !memberIds.contains(id))
                .toSet()
                .toList()
            : <String>[];

        final teamSize = project['teamSize'] ?? memberIds.length;
        final isLeader = currentUserId == ownerId;
        final isCurrentMember = memberIds.contains(currentUserId);

        return ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(18),
                border: Border.all(
                  color: const Color(0xFFE4EDF8),
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Team Members',
                    style: TextStyle(
                      color: _navy,
                      fontSize: 20,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    '${memberIds.length}/$teamSize members',
                    style: const TextStyle(color: _muted),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 12),

            ...memberIds.map((uid) {
              return buildMemberCard(
                uid: uid,
                ownerId: ownerId,
                isFormer: false,
                isLeader: uid == ownerId,
                isCurrentUser: uid == currentUserId,
              );
            }),

            if (isCurrentMember && !isLeader) ...[
              const SizedBox(height: 8),
              OutlinedButton.icon(
                onPressed: isProcessing
                    ? null
                    : () => changeMembership(
                          memberId: currentUserId,
                          isLeader: false,
                        ),
                icon: const Icon(Icons.logout, color: Colors.red),
                label: const Text(
                  'Leave Team',
                  style: TextStyle(color: Colors.red),
                ),
                style: OutlinedButton.styleFrom(
                  side: const BorderSide(color: Colors.red),
                  padding: const EdgeInsets.symmetric(vertical: 14),
                ),
              ),
            ],

            if (formerMembers.isNotEmpty) ...[
              const SizedBox(height: 22),
              const Text(
                'Former Members',
                style: TextStyle(
                  color: Colors.grey,
                  fontSize: 17,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 10),
              ...formerMembers.map((uid) {
                return buildMemberCard(
                  uid: uid,
                  ownerId: ownerId,
                  isFormer: true,
                  isLeader: false,
                  isCurrentUser: false,
                );
              }),
            ],

            if (isProcessing) ...[
              const SizedBox(height: 12),
              const Center(
                child: CircularProgressIndicator(color: _blue),
              ),
            ],
          ],
        );
      },
    );
  }
}

class _TeamChatSectionState extends State<_TeamChatSection> {
  final messageController = TextEditingController();
  bool isSending = false;

  @override
  void dispose() {
    messageController.dispose();
    super.dispose();
  }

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
        'senderEmail': user.email ?? '',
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
}finally {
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
          child: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
            stream: messagesStream,
            builder: (context, snapshot) {
              if (snapshot.hasError) {
                return const Center(
                  child: Text('Could not load messages. Check Firestore rules.'),
                );
              }

              if (snapshot.connectionState == ConnectionState.waiting) {
                return const Center(
                  child: CircularProgressIndicator(color: _blue),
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
                      style: TextStyle(color: _muted),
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
                  final email =
                      data['senderEmail']?.toString() ?? 'Team member';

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
                        color: isMine ? _blue : Colors.white,
                        borderRadius: BorderRadius.circular(16),
                        border: isMine
                            ? null
                            : Border.all(color: const Color(0xFFE4EDF8)),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            isMine ? 'You' : email,
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                              color: isMine ? Colors.white70 : _muted,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            text,
                            style: TextStyle(
                              color: isMine ? Colors.white : _navy,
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
              border: Border(
                top: BorderSide(color: Color(0xFFE4EDF8)),
              ),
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
                      fillColor: _background,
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
                    backgroundColor: _blue,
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


class _TeamTasksSection extends StatefulWidget {
  final String projectId;

  const _TeamTasksSection({required this.projectId});

  @override
  State<_TeamTasksSection> createState() => _TeamTasksSectionState();
}


class _TeamTasksSectionState extends State<_TeamTasksSection> {
  final titleController = TextEditingController();
  final descriptionController = TextEditingController();

  String statusFilter = 'All';
  String? assignedTo;
  bool isSaving = false;

final Map<String, Future<String>> _memberLabelFutures = {};

Future<String> _getMemberLabel(String uid) {
  return _memberLabelFutures.putIfAbsent(uid, () async {
    try {
      final doc = await FirebaseFirestore.instance
          .collection('users')
          .doc(uid)
          .get();

      final data = doc.data();

      if (data != null) {
        final displayName = data['displayName']?.toString().trim() ?? '';
        final email = data['email']?.toString().trim() ?? '';

        if (displayName.isNotEmpty) return displayName;
        if (email.isNotEmpty) return email;
      }
    } catch (_) {
      // Fall back to the UID if the profile cannot be loaded.
    }

    return uid.length > 18 ? '${uid.substring(0, 18)}...' : uid;
  });
}

  CollectionReference<Map<String, dynamic>> get tasksRef =>
      FirebaseFirestore.instance
          .collection('projects')
          .doc(widget.projectId)
          .collection('tasks');

  @override
  void dispose() {
    titleController.dispose();
    descriptionController.dispose();
    super.dispose();
  }

  Future<void> addTask(List<String> memberIds) async {
    final user = FirebaseAuth.instance.currentUser;
    final title = titleController.text.trim();
    final description = descriptionController.text.trim();

    if (user == null || title.isEmpty || isSaving) return;

    setState(() => isSaving = true);

    try {
      final assignee = assignedTo ?? user.uid;

      final task = await tasksRef.add({
        'title': title,
        'description': description,
        'status': 'To Do',
        'assignedTo': assignee,
        'createdBy': user.uid,
        'createdAt': FieldValue.serverTimestamp(),
      });

      unawaited(
        sendNotification(
          recipientId: assignee,
          type: 'task',
          sourceId: widget.projectId,
          taskId: task.id,
          title: 'New task assigned to you',
          body: title,
        ),
      );

      if (!mounted) return;

      titleController.clear();
      descriptionController.clear();
      setState(() {
        assignedTo = null;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Task added successfully!')),
      );
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Could not add task: $e')),
      );
    } finally {
      if (mounted) setState(() => isSaving = false);
    }
  }

Future<void> deleteTask(String taskId) async {
  final confirmed = await showDialog<bool>(
    context: context,
    builder: (dialogContext) {
      return AlertDialog(
        title: const Text('Delete task?'),
        content: const Text(
          'Are you sure you want to delete this task?',
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(dialogContext, false);
            },
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(dialogContext, true);
            },
            child: const Text(
              'Delete',
              style: TextStyle(color: Colors.red),
            ),
          ),
        ],
      );
    },
  );

  if (confirmed != true || !mounted) return;

  try {
    await tasksRef.doc(taskId).delete();

    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Task deleted successfully.')),
    );
  } catch (e) {
    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Could not delete task: $e')),
    );
  }
}

  Future<void> updateTaskStatus(
    String taskId,
    String status,
  ) async {
    try {
      await tasksRef.doc(taskId).update({'status': status});
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Could not update task: $e')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<DocumentSnapshot<Map<String, dynamic>>>(
      stream: FirebaseFirestore.instance
          .collection('projects')
          .doc(widget.projectId)
          .snapshots(),
      builder: (context, projectSnapshot) {
        if (projectSnapshot.hasError) {
          return const Center(child: Text('Could not load team members.'));
        }

        if (!projectSnapshot.hasData) {
          return const Center(
            child: CircularProgressIndicator(color: _blue),
          );
        }

        final project = projectSnapshot.data!.data() ?? {};
        final rawIds = project['memberIds'];
        final memberIds = rawIds is List
            ? rawIds.map((id) => id.toString()).toSet().toList()
            : <String>[];

        final ownerId = project['ownerId']?.toString() ?? '';
        final currentUserId =
    FirebaseAuth.instance.currentUser?.uid ?? '';

final isTeamLeader = currentUserId == ownerId;
        if (ownerId.isNotEmpty && !memberIds.contains(ownerId)) {
          memberIds.insert(0, ownerId);
        }

        return Column(
           children: [
    if (isTeamLeader)
      Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
                children: [
                  TextField(
                    controller: titleController,
                    decoration: const InputDecoration(
                      labelText: 'Task title',
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 8),
                  TextField(
                    controller: descriptionController,
                    maxLines: 2,
                    decoration: const InputDecoration(
                      labelText: 'Description (optional)',
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 8),
                  DropdownButtonFormField<String>(
                    initialValue: assignedTo,
                    decoration: const InputDecoration(
                      labelText: 'Assign to member',
                      border: OutlineInputBorder(),
                    ),
                    
items: memberIds.map((id) {
  return DropdownMenuItem<String>(
    value: id,
    child: FutureBuilder<String>(
      future: _getMemberLabel(id),
      builder: (context, snapshot) {
        return Text(
          snapshot.data ?? 'Loading member...',
          overflow: TextOverflow.ellipsis,
        );
      },
    ),
  );
}).toList(),

                    onChanged: (value) {
                      setState(() => assignedTo = value);
                    },
                  ),
                  const SizedBox(height: 8),
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton.icon(
                      onPressed: isSaving ? null : () => addTask(memberIds),
                      icon: const Icon(Icons.add),
                      label: Text(isSaving ? 'Saving...' : 'Add Task'),
                    ),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              child: DropdownButtonFormField<String>(
               initialValue: statusFilter,
                decoration: const InputDecoration(
                  labelText: 'Filter tasks',
                  border: OutlineInputBorder(),
                ),
                items: const ['All', 'To Do', 'In Progress', 'Done']
                    .map((status) => DropdownMenuItem(
                          value: status,
                          child: Text(status),
                        ))
                    .toList(),
                onChanged: (value) {
                  if (value != null) {
                    setState(() => statusFilter = value);
                  }
                },
              ),
            ),
            const SizedBox(height: 8),
            Expanded(
              child: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
                stream: tasksRef
                    .orderBy('createdAt', descending: true)
                    .snapshots(),
                builder: (context, snapshot) {
                  if (snapshot.hasError) {
                    return const Center(
                      child: Padding(
                        padding: EdgeInsets.all(16),
                        child: Text(
                          'Could not load tasks. Check Firestore rules.',
                          textAlign: TextAlign.center,
                        ),
                      ),
                    );
                  }

                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const Center(
                      child: CircularProgressIndicator(color: _blue),
                    );
                  }

                  final tasks = (snapshot.data?.docs ?? []).where((doc) {
                    if (statusFilter == 'All') return true;
                    return doc.data()['status'] == statusFilter;
                  }).toList();

                  if (tasks.isEmpty) {
                    return const Center(
                      child: Text('No tasks yet. Add your first task!'),
                    );
                  }

                  return ListView.builder(
                    padding: const EdgeInsets.all(12),
                    itemCount: tasks.length,
                    itemBuilder: (context, index) {
                      final taskDoc = tasks[index];
                      final task = taskDoc.data();
                      final status = task['status']?.toString() ?? 'To Do';
                      final assigned = task['assignedTo']?.toString() ?? '';
                      final canChangeStatus =
    isTeamLeader || assigned == currentUserId;

final createdBy = task['createdBy']?.toString() ?? '';

final canDeleteTask =
    isTeamLeader || createdBy == currentUserId;

                      return Card(
                        color: Colors.white,
                        child: Padding(
                          padding: const EdgeInsets.all(12),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              
Row(
  children: [
    Expanded(
      child: Text(
        task['title']?.toString() ?? 'Untitled task',
        style: const TextStyle(
          fontSize: 16,
          fontWeight: FontWeight.bold,
          color: _navy,
        ),
      ),
    ),
    if (canDeleteTask)
      IconButton(
        tooltip: 'Delete task',
        icon: const Icon(
          Icons.delete_outline,
          color: Colors.red,
        ),
        onPressed: () => deleteTask(taskDoc.id),
      ),
  ],
),

                              if ((task['description']?.toString() ?? '')
                                  .isNotEmpty) ...[
                                const SizedBox(height: 6),
                                Text(task['description'].toString()),
                              ],
                              const SizedBox(height: 8),
                              
FutureBuilder<String>(
  future: assigned.isEmpty
      ? Future.value('Unassigned')
      : _getMemberLabel(assigned),
  builder: (context, snapshot) {
    return Text(
      'Assigned to: ${snapshot.data ?? 'Loading...'}',
      style: const TextStyle(color: _muted),
    );
  },
),

                              const SizedBox(height: 8),
                              DropdownButtonFormField<String>(
                                initialValue: status,
                                decoration: const InputDecoration(
                                  labelText: 'Status',
                                  border: OutlineInputBorder(),
                                ),
                                items: const [
                                  'To Do',
                                  'In Progress',
                                  'Done',
                                ].map((value) {
                                  return DropdownMenuItem(
                                    value: value,
                                    child: Text(value),
                                  );
                                }).toList(),
                               onChanged: canChangeStatus
    ? (value) {
        if (value != null) {
          updateTaskStatus(taskDoc.id, value);
        }
      }
    : null,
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
          ],
        );
      },
    );
  }
}

class _ProjectFilesSection extends StatelessWidget {
  final String projectId;

  const _ProjectFilesSection({
    required this.projectId,
  });

  // University OneDrive accounts share links on *.sharepoint.com.
  static bool _isOneDriveLink(Uri? uri) {
    return uri != null &&
        uri.scheme == 'https' &&
        (uri.host == '1drv.ms' ||
            uri.host == 'onedrive.live.com' ||
            uri.host.endsWith('.sharepoint.com'));
  }

  Future<void> _editFolderLink(
    BuildContext context,
    String currentUrl,
  ) async {
    final formKey = GlobalKey<FormState>();
    var link = currentUrl;

    final newUrl = await showDialog<String>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('OneDrive folder link'),
        content: Form(
          key: formKey,
          child: TextFormField(
            initialValue: currentUrl,
            keyboardType: TextInputType.url,
            decoration: const InputDecoration(
              hintText: 'https://1drv.ms/...',
            ),
            onChanged: (value) => link = value,
            validator: (value) =>
                _isOneDriveLink(Uri.tryParse(value?.trim() ?? ''))
                    ? null
                    : 'Enter a valid OneDrive link.',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              if (formKey.currentState!.validate()) {
                Navigator.pop(dialogContext, link.trim());
              }
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );

    if (newUrl == null) return;

    try {
      await FirebaseFirestore.instance
          .collection('projects')
          .doc(projectId)
          .update({'filesFolderUrl': newUrl});
    } catch (e) {
      if (!context.mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Could not save link: $e')),
      );
    }
  }

  Future<void> _openFolder(
    BuildContext context,
    String folderUrl,
  ) async {
    final uri = Uri.tryParse(folderUrl);

    if (uri == null || !_isOneDriveLink(uri)) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Invalid OneDrive folder link.'),
        ),
      );
      return;
    }

    try {
      final opened = await launchUrl(
        uri,
        mode: LaunchMode.externalApplication,
      );

      if (!opened && context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Could not open OneDrive folder.'),
          ),
        );
      }
    } catch (e) {
      if (!context.mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error opening folder: $e'),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<
        DocumentSnapshot<Map<String, dynamic>>>(
      stream: FirebaseFirestore.instance
          .collection('projects')
          .doc(projectId)
          .snapshots(),
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return const Center(
            child: Text('Could not load project files.'),
          );
        }

        if (snapshot.connectionState ==
            ConnectionState.waiting) {
          return const Center(
            child: CircularProgressIndicator(
              color: _blue,
            ),
          );
        }

        if (!snapshot.hasData ||
            !snapshot.data!.exists) {
          return const Center(
            child: Text('Project not found.'),
          );
        }

        final project = snapshot.data!.data() ?? {};

        final folderUrl =
            project['filesFolderUrl']?.toString().trim() ?? '';

        final isOwner = project['ownerId'] != null &&
            project['ownerId'] == FirebaseAuth.instance.currentUser?.uid;

        if (folderUrl.isEmpty) {
          return Center(
            child: Padding(
              padding: const EdgeInsets.all(28),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(
                    Icons.folder_open_outlined,
                    size: 58,
                    color: _blue,
                  ),
                  const SizedBox(height: 16),
                  const Text(
                    'No Project Folder Yet',
                    style: TextStyle(
                      color: _navy,
                      fontSize: 21,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'The OneDrive folder has not been '
                    'connected to this project yet.',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: _muted,
                      height: 1.5,
                    ),
                  ),
                  if (isOwner) ...[
                    const SizedBox(height: 18),
                    FilledButton.icon(
                      onPressed: () => _editFolderLink(context, ''),
                      icon: const Icon(Icons.add_link_rounded),
                      label: const Text('Add folder link'),
                      style: FilledButton.styleFrom(backgroundColor: _blue),
                    ),
                  ],
                ],
              ),
            ),
          );
        }

        return Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(22),
                border: Border.all(
                  color: const Color(0xFFE4EDF8),
                ),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(
                    Icons.cloud_done_outlined,
                    size: 62,
                    color: _blue,
                  ),
                  const SizedBox(height: 16),
                  const Text(
                    'Project Files',
                    style: TextStyle(
                      color: _navy,
                      fontSize: 22,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'Your team files are stored in '
                    'the shared OneDrive folder.',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: _muted,
                      height: 1.5,
                    ),
                  ),
                  const SizedBox(height: 22),
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton.icon(
                      onPressed: () =>
                          _openFolder(context, folderUrl),
                      icon: const Icon(
                        Icons.folder_open,
                      ),
                      label: const Text(
                        'Open Project Folder',
                      ),
                      style: FilledButton.styleFrom(
                        backgroundColor: _blue,
                        padding: const EdgeInsets.symmetric(
                          vertical: 16,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  const Text(
                    'Upload, view and download files '
                    'through OneDrive.',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: _muted,
                      fontSize: 12,
                    ),
                  ),
                  if (isOwner)
                    TextButton(
                      onPressed: () => _editFolderLink(context, folderUrl),
                      child: const Text('Change link'),
                    ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}


class _TeamIdeasSection extends StatefulWidget {
  final String projectId;

  const _TeamIdeasSection({required this.projectId});

  @override
  State<_TeamIdeasSection> createState() => _TeamIdeasSectionState();
}

class _TeamIdeasSectionState extends State<_TeamIdeasSection> {
  final titleController = TextEditingController();
  final descriptionController = TextEditingController();

  bool isSaving = false;

  CollectionReference<Map<String, dynamic>> get ideasRef =>
      FirebaseFirestore.instance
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

      final displayName =
          data?['displayName']?.toString().trim() ?? '';

      if (displayName.isNotEmpty) {
        return displayName;
      }
    } catch (_) {}

    return user.email ?? 'Team member';
  }

  Future<void> addIdea() async {
    final user = FirebaseAuth.instance.currentUser;

    final title = titleController.text.trim();
    final description = descriptionController.text.trim();

    if (user == null || title.isEmpty || isSaving) return;

    if (title.length > 150 || description.length > 2000) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('The title or description is too long.'),
        ),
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

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Idea added successfully!'),
        ),
      );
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
                  label: Text(
                    isSaving ? 'Publishing...' : 'Publish',
                  ),
                ),
              ],
            );
          },
        );
      },
    );
  }

  Future<void> deleteIdea(String ideaId) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Delete idea?'),
        content: const Text(
          'Are you sure you want to delete this idea?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text(
              'Delete',
              style: TextStyle(color: Colors.red),
            ),
          ),
        ],
      ),
    );

    if (confirmed != true) return;

    try {
      await ideasRef.doc(ideaId).delete();

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Idea deleted successfully.'),
        ),
      );
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Could not delete idea: $e'),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;

    if (user == null) {
      return const Center(
        child: Text('Please sign in to view team ideas.'),
      );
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
            child: CircularProgressIndicator(color: _blue),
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
                            color: _navy,
                            fontSize: 21,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        SizedBox(height: 4),
                        Text(
                          'Share, discuss and vote for ideas.',
                          style: TextStyle(
                            color: _muted,
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                  ),
                  FilledButton.icon(
                    onPressed: showAddIdeaDialog,
                    icon: const Icon(Icons.add, size: 19),
                    label: const Text('Add Idea'),
                    style: FilledButton.styleFrom(
                      backgroundColor: _blue,
                    ),
                  ),
                ],
              ),
            ),

            Expanded(
              child: StreamBuilder<
                  QuerySnapshot<Map<String, dynamic>>>(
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

                  if (snapshot.connectionState ==
                      ConnectionState.waiting) {
                    return const Center(
                      child: CircularProgressIndicator(
                        color: _blue,
                      ),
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
                              color: _blue,
                            ),
                            const SizedBox(height: 16),
                            const Text(
                              'No Ideas Yet',
                              style: TextStyle(
                                color: _navy,
                                fontSize: 20,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                            const SizedBox(height: 8),
                            const Text(
                              'Be the first to share an idea with your team!',
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                color: _muted,
                                height: 1.5,
                              ),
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
                    padding: const EdgeInsets.fromLTRB(
                      16, 0, 16, 20,
                    ),
                    itemCount: ideas.length,
                    itemBuilder: (context, index) {
                      final ideaDoc = ideas[index];
                      final idea = ideaDoc.data();

                      final creatorId =
                          idea['createdBy']?.toString() ?? '';

                      final canDelete =
                          creatorId == user.uid || isLeader;

                      return _IdeaCard(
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


// ======================================
// IDEA CARD
// ======================================

class _IdeaCard extends StatelessWidget {
  final String projectId;
  final String ideaId;
  final Map<String, dynamic> idea;
  final bool canDelete;
  final VoidCallback onDelete;

  const _IdeaCard({
    super.key,
    required this.projectId,
    required this.ideaId,
    required this.idea,
    required this.canDelete,
    required this.onDelete,
  });

  CollectionReference<Map<String, dynamic>> get votesRef =>
      FirebaseFirestore.instance
          .collection('projects')
          .doc(projectId)
          .collection('ideas')
          .doc(ideaId)
          .collection('votes');

  CollectionReference<Map<String, dynamic>> get commentsRef =>
      FirebaseFirestore.instance
          .collection('projects')
          .doc(projectId)
          .collection('ideas')
          .doc(ideaId)
          .collection('comments');

  Future<void> toggleVote(
    BuildContext context,
    bool alreadyVoted,
  ) async {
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

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Could not update vote: $e'),
        ),
      );
    }
  }

  void openComments(BuildContext context) {
    showDialog(
      context: context,
      builder: (_) => _IdeaCommentsDialog(
        commentsRef: commentsRef,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;
    final title = idea['title']?.toString() ?? 'Untitled idea';
    final description =
        idea['description']?.toString() ?? '';
    final creatorName =
        idea['createdByName']?.toString() ?? 'Team member';

    return Card(
      color: Colors.white,
      elevation: 0,
      margin: const EdgeInsets.only(bottom: 13),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
        side: const BorderSide(
          color: Color(0xFFE4EDF8),
        ),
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
                    color: _blue,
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
                          color: _navy,
                          fontSize: 16,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'By $creatorName',
                        style: const TextStyle(
                          color: _muted,
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                ),
                if (canDelete)
                  IconButton(
                    tooltip: 'Delete idea',
                    onPressed: onDelete,
                    icon: const Icon(
                      Icons.delete_outline,
                      color: Colors.red,
                    ),
                  ),
              ],
            ),

            if (description.isNotEmpty) ...[
              const SizedBox(height: 14),
              Text(
                description,
                style: const TextStyle(
                  color: _navy,
                  height: 1.5,
                ),
              ),
            ],

            const Divider(height: 25),

            Row(
              children: [
                StreamBuilder<
                    QuerySnapshot<Map<String, dynamic>>>(
                  stream: votesRef.snapshots(),
                  builder: (context, snapshot) {
                    final votes = snapshot.data?.docs ?? [];

                    final alreadyVoted = user != null &&
                        votes.any((doc) => doc.id == user.uid);

                    return TextButton.icon(
                      onPressed: user == null
                          ? null
                          : () => toggleVote(
                                context,
                                alreadyVoted,
                              ),
                      icon: Icon(
                        alreadyVoted
                            ? Icons.thumb_up
                            : Icons.thumb_up_outlined,
                        color: alreadyVoted
                            ? _blue
                            : _muted,
                      ),
                      label: Text(
                        'Vote (${votes.length})',
                        style: TextStyle(
                          color: alreadyVoted
                              ? _blue
                              : _muted,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    );
                  },
                ),

                const Spacer(),

                StreamBuilder<
                    QuerySnapshot<Map<String, dynamic>>>(
                  stream: commentsRef.snapshots(),
                  builder: (context, snapshot) {
                    final count =
                        snapshot.data?.docs.length ?? 0;

                    return TextButton.icon(
                      onPressed: () => openComments(context),
                      icon: const Icon(
                        Icons.chat_bubble_outline,
                        color: _muted,
                      ),
                      label: Text(
                        'Comments ($count)',
                        style: const TextStyle(
                          color: _muted,
                        ),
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


// ======================================
// IDEA COMMENTS
// ======================================

class _IdeaCommentsDialog extends StatefulWidget {
  final CollectionReference<Map<String, dynamic>> commentsRef;

  const _IdeaCommentsDialog({
    required this.commentsRef,
  });

  @override
  State<_IdeaCommentsDialog> createState() =>
      _IdeaCommentsDialogState();
}

class _IdeaCommentsDialogState
    extends State<_IdeaCommentsDialog> {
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

      final name =
          doc.data()?['displayName']?.toString().trim() ?? '';

      if (name.isNotEmpty) return name;
    } catch (_) {}

    return user.email ?? 'Team member';
  }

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

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Could not send comment: $e'),
        ),
      );
    } finally {
      if (mounted) {
        setState(() => isSending = false);
      }
    }
  }

  Future<void> deleteComment(String commentId) async {
    try {
      await widget.commentsRef.doc(commentId).delete();
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Could not delete comment: $e'),
        ),
      );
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
              child: StreamBuilder<
                  QuerySnapshot<Map<String, dynamic>>>(
                stream: widget.commentsRef
                    .orderBy('createdAt')
                    .snapshots(),
                builder: (context, snapshot) {
                  if (snapshot.hasError) {
                    return const Center(
                      child: Text('Could not load comments.'),
                    );
                  }

                  if (snapshot.connectionState ==
                      ConnectionState.waiting) {
                    return const Center(
                      child: CircularProgressIndicator(
                        color: _blue,
                      ),
                    );
                  }

                  final comments = snapshot.data?.docs ?? [];

                  if (comments.isEmpty) {
                    return const Center(
                      child: Text(
                        'No comments yet. Start the discussion!',
                        textAlign: TextAlign.center,
                        style: TextStyle(color: _muted),
                      ),
                    );
                  }

                  return ListView.builder(
                    itemCount: comments.length,
                    itemBuilder: (context, index) {
                      final doc = comments[index];
                      final data = doc.data();

                      final creatorId =
                          data['createdBy']?.toString() ?? '';

                      final canDelete =
                          user != null && creatorId == user.uid;

                      return Container(
                        margin: const EdgeInsets.only(bottom: 10),
                        padding: const EdgeInsets.all(11),
                        decoration: BoxDecoration(
                          color: _background,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Column(
                          crossAxisAlignment:
                              CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Expanded(
                                  child: Text(
                                    data['createdByName']
                                            ?.toString() ??
                                        'Team member',
                                    style: const TextStyle(
                                      color: _navy,
                                      fontWeight: FontWeight.w800,
                                      fontSize: 12,
                                    ),
                                  ),
                                ),
                                if (canDelete)
                                  InkWell(
                                    onTap: () =>
                                        deleteComment(doc.id),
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
                              style: const TextStyle(
                                color: _navy,
                                height: 1.4,
                              ),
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
                    backgroundColor: _blue,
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
