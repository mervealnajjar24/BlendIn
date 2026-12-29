// GÖREVLER BÖLÜMÜ
// Lider görev ekler, üye görevin durumunu değiştirir.
// عربي: مهام الفريق.
// Workspace > Tasks: the leader adds tasks, and members update their status.
import 'dart:async';

import 'package:blendin/services/member_names.dart';
import 'package:blendin/services/notification_service.dart';
import 'package:blendin/theme/app_colors.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

class TeamTasksSection extends StatefulWidget {
  final String projectId;

  const TeamTasksSection({super.key, required this.projectId});

  @override
  State<TeamTasksSection> createState() => _TeamTasksSectionState();
}

class _TeamTasksSectionState extends State<TeamTasksSection> {
  final titleController = TextEditingController();
  final descriptionController = TextEditingController();

  String statusFilter = 'All';
  String? assignedTo;
  bool isSaving = false;

  CollectionReference<Map<String, dynamic>> get tasksRef => FirebaseFirestore
      .instance
      .collection('projects')
      .doc(widget.projectId)
      .collection('tasks');

  @override
  void dispose() {
    titleController.dispose();
    descriptionController.dispose();
    super.dispose();
  }

  // GÖREV EKLEME: görev seçilen üyeye atanır ve ona bildirim gider.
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

      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Task added successfully!')));
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Could not add task: $e')));
    } finally {
      if (mounted) setState(() => isSaving = false);
    }
  }

  // GÖREV SİLME: önce onay sorulur.
  Future<void> deleteTask(String taskId) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Delete task?'),
          content: const Text('Are you sure you want to delete this task?'),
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
              child: const Text('Delete', style: TextStyle(color: Colors.red)),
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

      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Could not delete task: $e')));
    }
  }

  // GÖREV DURUMU: To Do, In Progress veya Done.
  Future<void> updateTaskStatus(String taskId, String status) async {
    try {
      await tasksRef.doc(taskId).update({'status': status});
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Could not update task: $e')));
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
            child: CircularProgressIndicator(color: primaryBlue),
          );
        }

        final project = projectSnapshot.data!.data() ?? {};
        final rawIds = project['memberIds'];
        final memberIds = rawIds is List
            ? rawIds.map((id) => id.toString()).toSet().toList()
            : <String>[];

        final ownerId = project['ownerId']?.toString() ?? '';
        final currentUserId = FirebaseAuth.instance.currentUser?.uid ?? '';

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
                            future: getMemberName(id),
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
                    .map(
                      (status) =>
                          DropdownMenuItem(value: status, child: Text(status)),
                    )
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
                      child: CircularProgressIndicator(color: primaryBlue),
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
                                      task['title']?.toString() ??
                                          'Untitled task',
                                      style: const TextStyle(
                                        fontSize: 16,
                                        fontWeight: FontWeight.bold,
                                        color: navy,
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
                                    : getMemberName(assigned),
                                builder: (context, snapshot) {
                                  return Text(
                                    'Assigned to: ${snapshot.data ?? 'Loading...'}',
                                    style: const TextStyle(color: mutedText),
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
                                items: const ['To Do', 'In Progress', 'Done']
                                    .map((value) {
                                      return DropdownMenuItem(
                                        value: value,
                                        child: Text(value),
                                      );
                                    })
                                    .toList(),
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
