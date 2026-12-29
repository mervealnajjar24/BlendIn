// PROJE DETAY SAYFASI
// Proje bilgileri ve ekip çalışma alanına giriş butonu.
// عربي: تفاصيل المشروع.
// One project's details, and the button that opens its team workspace.
import 'package:blendin/screens/workspace/team_workspace_screen.dart';
import 'package:blendin/theme/app_colors.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

class ProjectDetailsScreen extends StatelessWidget {
  final String projectId;

  const ProjectDetailsScreen({super.key, required this.projectId});

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;

    return Scaffold(
      backgroundColor: backgroundBlue,
      appBar: AppBar(
        title: const Text(
          'Project Details',
          style: TextStyle(color: navy, fontWeight: FontWeight.w800),
        ),
      ),
      body: StreamBuilder<DocumentSnapshot<Map<String, dynamic>>>(
        stream: FirebaseFirestore.instance
            .collection('projects')
            .doc(projectId)
            .snapshots(),
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return const Center(child: Text('Could not load project details.'));
          }

          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(
              child: CircularProgressIndicator(color: primaryBlue),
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
          final isMember = user != null && memberIds.contains(user.uid);
          final isFull = memberCount >= teamSize;
          // Ekip tamamlandı mı? Üye sayısı ekip boyutuna eşitse evet.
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
                      color: primaryBlue,
                      size: 38,
                    ),
                    const SizedBox(height: 16),
                    Text(
                      title,
                      style: const TextStyle(
                        color: navy,
                        fontSize: 25,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(category, style: const TextStyle(color: mutedText)),
                    const SizedBox(height: 18),
                    Text(
                      description,
                      style: const TextStyle(color: mutedText, height: 1.6),
                    ),
                    const SizedBox(height: 20),
                    Row(
                      children: [
                        const Icon(Icons.people_outline, color: primaryBlue),
                        const SizedBox(width: 8),
                        Text(
                          '$memberCount/$teamSize members',
                          style: const TextStyle(
                            color: navy,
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
                          color: navy,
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
                                backgroundColor: const Color(0xFFDCEEFF),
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
              // ÇALIŞMA ALANI BUTONU: sadece üyeye ve ekip tamamsa görünür.
              // عربي: ما بيفتح إلا إذا اكتمل الفريق.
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
                    backgroundColor: primaryBlue,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                  ),
                )
              else if (isMember)
                const Text(
                  'Team workspace will open when the team is full.',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: mutedText),
                )
              else if (isFull)
                const Text(
                  'This team is full and is not accepting new members.',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: mutedText),
                )
              else
                const Text(
                  'Join this project to access its team workspace after the team is complete.',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: mutedText, height: 1.5),
                ),
            ],
          );
        },
      ),
    );
  }
}
