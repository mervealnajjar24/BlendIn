// ANA SAYFA
// Hızlı işlemleri ve en yeni açık projeleri gösterir.
// عربي: الصفحة الرئيسية.
// Home tab: quick actions and the latest open projects.
import 'package:blendin/screens/notifications/notifications_screen.dart';
import 'package:blendin/screens/projects/create_screen.dart';
import 'package:blendin/screens/projects/discover_screen.dart';
import 'package:blendin/theme/app_colors.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Row(
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: primaryBlue,
                borderRadius: BorderRadius.circular(13),
              ),
              child: const Icon(
                Icons.groups_rounded,
                color: Colors.white,
                size: 25,
              ),
            ),
            const SizedBox(width: 10),
            const Text(
              'BlendIn',
              style: TextStyle(
                color: navy,
                fontSize: 24,
                fontWeight: FontWeight.w800,
                letterSpacing: -0.7,
              ),
            ),
          ],
        ),
        actions: [
          // BİLDİRİM ZİLİ: okunmamış bildirim sayısını canlı gösterir.
          StreamBuilder<QuerySnapshot>(
            stream: FirebaseAuth.instance.currentUser == null
                ? null
                : FirebaseFirestore.instance
                      .collection('users')
                      .doc(FirebaseAuth.instance.currentUser!.uid)
                      .collection('notifications')
                      .where('isRead', isEqualTo: false)
                      .snapshots(),
            builder: (context, snapshot) {
              final unreadCount = snapshot.data?.docs.length ?? 0;

              return IconButton(
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => const NotificationsScreen(),
                    ),
                  );
                },
                icon: Stack(
                  clipBehavior: Clip.none,
                  children: [
                    const Icon(Icons.notifications_none_rounded, size: 27),
                    if (unreadCount > 0)
                      Positioned(
                        right: -5,
                        top: -5,
                        child: Container(
                          padding: const EdgeInsets.all(4),
                          decoration: const BoxDecoration(
                            color: Colors.red,
                            shape: BoxShape.circle,
                          ),
                          constraints: const BoxConstraints(
                            minWidth: 17,
                            minHeight: 17,
                          ),
                          child: Text(
                            unreadCount > 9 ? '9+' : '$unreadCount',
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 9,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              );
            },
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'BETTER PEOPLE. BIGGER IDEAS.',
                style: TextStyle(
                  color: primaryBlue,
                  fontSize: 12,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 1,
                ),
              ),
              const SizedBox(height: 12),
              const Text(
                'Find your next\nbig idea.',
                style: TextStyle(
                  color: navy,
                  fontSize: 36,
                  height: 1.12,
                  fontWeight: FontWeight.w800,
                  letterSpacing: -1,
                ),
              ),
              const SizedBox(height: 12),
              const Text(
                'Discover projects, meet talented students, '
                'and build something meaningful together.',
                style: TextStyle(color: mutedText, fontSize: 15, height: 1.6),
              ),
              const SizedBox(height: 25),

              // Welcome banner
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [Color(0xFF3478E5), Color(0xFF70A8F5)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(24),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Icon(
                      Icons.rocket_launch_rounded,
                      color: Colors.white,
                      size: 34,
                    ),
                    const SizedBox(height: 15),
                    const Text(
                      'Your next project starts here!',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 20,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      'Find teammates who share your interests '
                      'and turn your ideas into reality.',
                      style: TextStyle(
                        color: Colors.white,
                        height: 1.5,
                        fontSize: 13,
                      ),
                    ),
                    const SizedBox(height: 17),
                    FilledButton(
                      onPressed: () {
                        Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (_) => const DiscoverScreen(),
                          ),
                        );
                      },
                      style: FilledButton.styleFrom(
                        backgroundColor: Colors.white,
                        foregroundColor: primaryBlue,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 18,
                          vertical: 12,
                        ),
                      ),
                      child: const Text(
                        'Explore Projects',
                        style: TextStyle(fontWeight: FontWeight.w800),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 28),

              // Quick actions
              const Text(
                'What would you like to do?',
                style: TextStyle(
                  color: navy,
                  fontSize: 19,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 15),
              Row(
                children: [
                  Expanded(
                    child: _QuickActionCard(
                      icon: Icons.search_rounded,
                      title: 'Find Projects',
                      subtitle: 'Explore ideas',
                      onTap: () {
                        Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (_) => const DiscoverScreen(),
                          ),
                        );
                      },
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _QuickActionCard(
                      icon: Icons.add_circle_outline_rounded,
                      title: 'Create Project',
                      subtitle: 'Share your idea',
                      onTap: () {
                        Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (_) => const CreateScreen(),
                          ),
                        );
                      },
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 28),

              // Recommended projects
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Expanded(
                    child: Text(
                      'Latest projects',
                      style: TextStyle(
                        color: navy,
                        fontSize: 19,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                  TextButton(
                    onPressed: () {
                      Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (_) => const DiscoverScreen(),
                        ),
                      );
                    },
                    child: const Text(
                      'See all',
                      style: TextStyle(color: primaryBlue),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),

              const _LatestProjects(),
              const SizedBox(height: 20),
              const Center(
                child: Text(
                  'Great things happen when students collaborate.',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: mutedText, fontSize: 12),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _QuickActionCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  const _QuickActionCard({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(20),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(20),
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: const Color(0xFFE4EDF8)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 45,
                height: 45,
                decoration: BoxDecoration(
                  color: lightBlue,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Icon(icon, color: primaryBlue, size: 25),
              ),
              const SizedBox(height: 13),
              Text(
                title,
                style: const TextStyle(
                  color: navy,
                  fontWeight: FontWeight.w800,
                  fontSize: 14,
                ),
              ),
              const SizedBox(height: 5),
              Text(
                subtitle,
                style: const TextStyle(color: mutedText, fontSize: 12),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// EN YENİ PROJELER: Firestore'dan gelir, dolu ekipler ve kendi projelerim gösterilmez.
// Shows the newest projects that the user can still join.
class _LatestProjects extends StatefulWidget {
  const _LatestProjects();

  @override
  State<_LatestProjects> createState() => _LatestProjectsState();
}

class _LatestProjectsState extends State<_LatestProjects> {
  final projectsStream = FirebaseFirestore.instance
      .collection('projects')
      .orderBy('createdAt', descending: true)
      .limit(20)
      .snapshots();

  @override
  Widget build(BuildContext context) {
    final uid = FirebaseAuth.instance.currentUser?.uid;

    return StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
      stream: projectsStream,
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return const Text(
            'Could not load projects.',
            style: TextStyle(color: mutedText),
          );
        }

        if (!snapshot.hasData) {
          return const Center(
            child: CircularProgressIndicator(color: primaryBlue),
          );
        }

        final cards = <Widget>[];

        for (final doc in snapshot.data!.docs) {
          if (cards.length == 2) break;

          final data = doc.data();
          final rawIds = data['memberIds'];
          final memberIds = <String>{
            if (rawIds is List) ...rawIds.map((id) => id.toString()),
            if (data['ownerId'] != null) data['ownerId'].toString(),
          };
          final teamSize = (data['teamSize'] as num?)?.toInt() ?? 4;

          if (memberIds.contains(uid) || memberIds.length >= teamSize) {
            continue;
          }

          final rawSkills = data['skills'];

          cards.add(
            Padding(
              padding: const EdgeInsets.only(bottom: 14),
              child: _RecommendedProjectCard(
                name: data['title']?.toString() ?? 'Untitled Project',
                category: data['category']?.toString() ?? 'Other',
                description: data['description']?.toString() ?? '',
                skills: rawSkills is List
                    ? rawSkills.join(' · ')
                    : rawSkills?.toString() ?? '',
                members: '${memberIds.length}/$teamSize members',
                icon: Icons.lightbulb_outline_rounded,
              ),
            ),
          );
        }

        if (cards.isEmpty) {
          return const Text(
            'No open projects yet. Create the first one!',
            style: TextStyle(color: mutedText),
          );
        }

        return Column(children: cards);
      },
    );
  }
}

class _RecommendedProjectCard extends StatelessWidget {
  final String name;
  final String category;
  final String description;
  final String skills;
  final String members;
  final IconData icon;

  const _RecommendedProjectCard({
    required this.name,
    required this.category,
    required this.description,
    required this.skills,
    required this.members,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(21),
        border: Border.all(color: const Color(0xFFE4EDF8)),
        boxShadow: [
          BoxShadow(
            color: navy.withValues(alpha: 0.025),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 52,
                height: 52,
                decoration: BoxDecoration(
                  color: lightBlue,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Icon(icon, color: primaryBlue, size: 28),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      name,
                      style: const TextStyle(
                        color: navy,
                        fontSize: 16,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      category,
                      style: const TextStyle(color: mutedText, fontSize: 12),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 13),
          Text(
            description,
            style: const TextStyle(color: mutedText, height: 1.5, fontSize: 13),
          ),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
            decoration: BoxDecoration(
              color: backgroundBlue,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Text(
              skills,
              style: const TextStyle(
                color: primaryBlue,
                fontSize: 11,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              const Icon(
                Icons.people_outline_rounded,
                color: mutedText,
                size: 18,
              ),
              const SizedBox(width: 6),
              Text(
                members,
                style: const TextStyle(color: mutedText, fontSize: 12),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
