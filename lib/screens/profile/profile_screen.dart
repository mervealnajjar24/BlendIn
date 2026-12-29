// PROFİL SAYFASI
// Kullanıcının kendi bilgilerini ve hesap menüsünü gösterir.
// عربي: صفحتي الشخصية.
// Profile tab: the signed-in user's details and account options.
import 'package:blendin/screens/profile/edit_profile_screen.dart';
import 'package:blendin/screens/projects/join_requests_screen.dart';
import 'package:blendin/screens/projects/my_projects_screen.dart';
import 'package:blendin/screens/settings/settings_screen.dart';
import 'package:blendin/theme/app_colors.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;

    if (user == null) {
      return const Scaffold(body: Center(child: Text('Please sign in.')));
    }

    final userRef = FirebaseFirestore.instance
        .collection('users')
        .doc(user.uid);

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'My Profile',
          style: TextStyle(color: navy, fontWeight: FontWeight.w800),
        ),
      ),
      body: StreamBuilder<DocumentSnapshot<Map<String, dynamic>>>(
        stream: userRef.snapshots(),
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return const Center(child: Text('Could not load your profile.'));
          }

          if (!snapshot.hasData) {
            return const Center(
              child: CircularProgressIndicator(color: primaryBlue),
            );
          }

          final data = snapshot.data!.data() ?? {};

          final name =
              data['displayName']?.toString() ??
              user.email?.split('@').first ??
              'Student';

          final email = data['email']?.toString() ?? user.email ?? '';

          final university = data['university']?.toString() ?? '';

          final major = data['major']?.toString() ?? '';

          final bio = data['bio']?.toString() ?? '';

          final skills = data['skills'] is List
              ? List<String>.from(data['skills'])
              : <String>[];

          return ListView(
            padding: const EdgeInsets.all(22),
            children: [
              const SizedBox(height: 12),

              Center(
                child: Container(
                  width: 105,
                  height: 105,
                  decoration: BoxDecoration(
                    color: lightBlue,
                    borderRadius: BorderRadius.circular(35),
                  ),
                  child: const Icon(
                    Icons.person_rounded,
                    size: 58,
                    color: primaryBlue,
                  ),
                ),
              ),

              const SizedBox(height: 17),

              Text(
                name,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: navy,
                  fontSize: 24,
                  fontWeight: FontWeight.w800,
                ),
              ),

              const SizedBox(height: 6),

              Text(
                email,
                textAlign: TextAlign.center,
                style: const TextStyle(color: mutedText, fontSize: 13),
              ),

              const SizedBox(height: 22),

              SizedBox(
                height: 46,
                child: FilledButton.icon(
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => EditProfileScreen(userData: data),
                      ),
                    );
                  },
                  icon: const Icon(Icons.edit_outlined),
                  label: const Text('Edit Profile'),
                  style: FilledButton.styleFrom(
                    backgroundColor: primaryBlue,
                    foregroundColor: Colors.white,
                  ),
                ),
              ),

              const SizedBox(height: 25),

              _profileInfoCard(
                icon: Icons.school_outlined,
                title: 'University',
                value: university.isEmpty ? 'Not added yet' : university,
              ),

              _profileInfoCard(
                icon: Icons.menu_book_outlined,
                title: 'Major',
                value: major.isEmpty ? 'Not added yet' : major,
              ),

              _profileInfoCard(
                icon: Icons.person_outline,
                title: 'About me',
                value: bio.isEmpty ? 'Tell us about yourself' : bio,
              ),

              Container(
                padding: const EdgeInsets.all(17),
                margin: const EdgeInsets.only(bottom: 12),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(17),
                  border: Border.all(color: const Color(0xFFE4EDF8)),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Row(
                      children: [
                        Icon(Icons.code_rounded, color: primaryBlue),
                        SizedBox(width: 9),
                        Text(
                          'My Skills',
                          style: TextStyle(
                            color: navy,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 13),
                    if (skills.isEmpty)
                      const Text(
                        'No skills added yet.',
                        style: TextStyle(color: mutedText),
                      )
                    else
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: skills.map((skill) {
                          return Chip(
                            label: Text(skill),
                            backgroundColor: lightBlue,
                            side: BorderSide.none,
                            labelStyle: const TextStyle(
                              color: navy,
                              fontWeight: FontWeight.w600,
                            ),
                          );
                        }).toList(),
                      ),
                  ],
                ),
              ),

              const SizedBox(height: 16),

              _ProfileOption(
                icon: Icons.folder_open_outlined,
                title: 'My projects',
                subtitle: 'Manage your projects and teams',
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const MyProjectsScreen()),
                  );
                },
              ),

              _ProfileOption(
                icon: Icons.mark_email_unread_outlined,
                title: 'Join Requests',
                subtitle: 'Review requests to join your projects',
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => const JoinRequestsScreen(),
                    ),
                  );
                },
              ),

              _ProfileOption(
                icon: Icons.settings_outlined,
                title: 'Settings',
                subtitle: 'Account and app preferences',
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const SettingsScreen()),
                  );
                },
              ),

              const SizedBox(height: 24),

              OutlinedButton.icon(
                onPressed: () async {
                  try {
                    // ÇIKIŞ YAPMA: oturumu kapatır, giriş ekranına dönülür.
                    // عربي: تسجيل الخروج.
                    await FirebaseAuth.instance.signOut();
                  } catch (e) {
                    if (!context.mounted) return;

                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Could not sign out. Please try again.'),
                      ),
                    );
                  }
                },
                icon: const Icon(Icons.logout_rounded),
                label: const Text('Sign Out'),
                style: OutlinedButton.styleFrom(
                  foregroundColor: Colors.red.shade700,
                  padding: const EdgeInsets.symmetric(vertical: 15),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

Widget _profileInfoCard({
  required IconData icon,
  required String title,
  required String value,
}) {
  return Container(
    padding: const EdgeInsets.all(16),
    margin: const EdgeInsets.only(bottom: 12),
    decoration: BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(17),
      border: Border.all(color: const Color(0xFFE4EDF8)),
    ),
    child: Row(
      children: [
        Icon(icon, color: primaryBlue, size: 23),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: const TextStyle(
                  color: navy,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                value,
                style: const TextStyle(color: mutedText, fontSize: 13),
              ),
            ],
          ),
        ),
      ],
    ),
  );
}

class _ProfileOption extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback? onTap;

  const _ProfileOption({
    required this.icon,
    required this.title,
    required this.subtitle,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(17),
        border: Border.all(color: const Color(0xFFE4EDF8)),
      ),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 15, vertical: 6),
        leading: Container(
          width: 43,
          height: 43,
          decoration: BoxDecoration(
            color: lightBlue,
            borderRadius: BorderRadius.circular(13),
          ),
          child: Icon(icon, color: primaryBlue),
        ),
        title: Text(
          title,
          style: const TextStyle(color: navy, fontWeight: FontWeight.w700),
        ),
        subtitle: Text(
          subtitle,
          style: const TextStyle(color: mutedText, fontSize: 12),
        ),
        trailing: const Icon(Icons.chevron_right_rounded, color: mutedText),
        onTap:
            onTap ??
            () {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text('$title will be available soon.')),
              );
            },
      ),
    );
  }
}
