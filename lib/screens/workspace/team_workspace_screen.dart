// EKİP ÇALIŞMA ALANI
// Beş bölüm: Chat, Tasks, Members, Files, Ideas.
// عربي: مساحة عمل الفريق.
// The team workspace and its tabs: Chat, Tasks, Members, Files and Ideas.
import 'package:blendin/screens/workspace/project_files_section.dart';
import 'package:blendin/screens/workspace/team_chat_section.dart';
import 'package:blendin/screens/workspace/team_ideas_section.dart';
import 'package:blendin/screens/workspace/team_members_section.dart';
import 'package:blendin/screens/workspace/team_tasks_section.dart';
import 'package:blendin/theme/app_colors.dart';
import 'package:flutter/material.dart';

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
        backgroundColor: backgroundBlue,
        appBar: AppBar(
          title: Text(
            projectTitle,
            style: const TextStyle(color: navy, fontWeight: FontWeight.w800),
          ),
          // Bölümlerin sekmeleri.
          bottom: const TabBar(
            isScrollable: true,
            labelColor: primaryBlue,
            unselectedLabelColor: mutedText,
            tabs: [
              Tab(icon: Icon(Icons.chat_bubble_outline), text: 'Chat'),
              Tab(icon: Icon(Icons.checklist), text: 'Tasks'),
              Tab(icon: Icon(Icons.people_alt_outlined), text: 'Members'),
              Tab(icon: Icon(Icons.folder_outlined), text: 'Files'),
              Tab(icon: Icon(Icons.lightbulb_outline), text: 'Ideas'),
            ],
          ),
        ),
        // Her sekmenin içeriği ayrı bir dosyada.
        body: TabBarView(
          children: [
            TeamChatSection(projectId: projectId),
            TeamTasksSection(projectId: projectId),
            TeamMembersSection(projectId: projectId),
            ProjectFilesSection(projectId: projectId),
            TeamIdeasSection(projectId: projectId),
          ],
        ),
      ),
    );
  }
}
