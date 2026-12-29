// PROJELERİM SAYFASI
// Sahibi veya üyesi olduğum projeler.
// عربي: مشاريعي.
// The projects that the user owns or has joined.
import 'package:blendin/screens/projects/project_details_screen.dart';
import 'package:blendin/theme/app_colors.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

class MyProjectsScreen extends StatelessWidget {
  const MyProjectsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'My Projects',
          style: TextStyle(color: navy, fontWeight: FontWeight.w800),
        ),
      ),
      body: user == null
          ? const Center(child: Text('Please sign in first.'))
          : StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
              stream: FirebaseFirestore.instance
                  .collection('projects')
                  .snapshots(),
              builder: (context, snapshot) {
                if (snapshot.hasError) {
                  return const Center(
                    child: Padding(
                      padding: EdgeInsets.all(24),
                      child: Text(
                        'Could not load projects. Please check Firestore rules.',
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

                final allProjects = snapshot.data?.docs ?? [];

                final projects = allProjects.where((doc) {
                  final data = doc.data();
                  final ownerId = data['ownerId']?.toString() ?? '';
                  final rawIds = data['memberIds'];

                  final memberIds = rawIds is List
                      ? rawIds.map((id) => id.toString()).toSet()
                      : <String>{};

                  return ownerId == user.uid || memberIds.contains(user.uid);
                }).toList();

                if (projects.isEmpty) {
                  return const Center(
                    child: Padding(
                      padding: EdgeInsets.all(24),
                      child: Text(
                        'You have not created or joined any projects yet.',
                        textAlign: TextAlign.center,
                        style: TextStyle(color: mutedText),
                      ),
                    ),
                  );
                }

                return ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: projects.length,
                  itemBuilder: (context, index) {
                    final project = projects[index];
                    final data = project.data();

                    final title =
                        data['title']?.toString() ?? 'Untitled Project';
                    final description = data['description']?.toString() ?? '';
                    final category = data['category']?.toString() ?? 'Other';

                    final teamSize = data['teamSize'] is num
                        ? (data['teamSize'] as num).toInt()
                        : 4;

                    final rawIds = data['memberIds'];
                    final memberIds = rawIds is List
                        ? rawIds.map((id) => id.toString()).toSet()
                        : <String>{};

                    final ownerId = data['ownerId']?.toString() ?? '';

                    if (ownerId.isNotEmpty) {
                      memberIds.add(ownerId);
                    }

                    final memberCount = memberIds.length;
                    final isFull = memberCount >= teamSize;
                    final isMember =
                        ownerId == user.uid || memberIds.contains(user.uid);

                    return Card(
                      margin: const EdgeInsets.only(bottom: 14),
                      color: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(20),
                        side: const BorderSide(color: Color(0xFFE4EDF8)),
                      ),
                      child: InkWell(
                        borderRadius: BorderRadius.circular(20),
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) =>
                                  ProjectDetailsScreen(projectId: project.id),
                            ),
                          );
                        },
                        child: Padding(
                          padding: const EdgeInsets.all(18),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  const Icon(
                                    Icons.groups_rounded,
                                    color: primaryBlue,
                                    size: 28,
                                  ),
                                  const SizedBox(width: 10),
                                  Expanded(
                                    child: Text(
                                      title,
                                      style: const TextStyle(
                                        color: navy,
                                        fontSize: 18,
                                        fontWeight: FontWeight.w800,
                                      ),
                                    ),
                                  ),
                                  const Icon(
                                    Icons.chevron_right_rounded,
                                    color: mutedText,
                                  ),
                                ],
                              ),
                              const SizedBox(height: 8),
                              Text(
                                description,
                                style: const TextStyle(
                                  color: mutedText,
                                  height: 1.5,
                                ),
                              ),
                              const SizedBox(height: 14),
                              Row(
                                children: [
                                  const Icon(
                                    Icons.people_outline_rounded,
                                    color: primaryBlue,
                                  ),
                                  const SizedBox(width: 8),
                                  Text(
                                    '$memberCount/$teamSize members',
                                    style: const TextStyle(
                                      color: mutedText,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 8),
                              Text(
                                'Category: $category',
                                style: const TextStyle(color: mutedText),
                              ),
                              const SizedBox(height: 10),
                              Text(
                                isMember && isFull
                                    ? 'Team workspace available'
                                    : 'View project details',
                                style: const TextStyle(
                                  color: primaryBlue,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ],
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
