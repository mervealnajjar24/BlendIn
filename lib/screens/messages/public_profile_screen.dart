// BAŞKA BİR ÖĞRENCİNİN PROFİLİ
// Sadece herkese açık bilgiler görünür, e-posta görünmez.
// عربي: بروفايل طالب تاني.
// Another student's public profile.
import 'package:blendin/screens/messages/private_chat_screen.dart';
import 'package:blendin/theme/app_colors.dart';
import 'package:flutter/material.dart';

class PublicProfileScreen extends StatelessWidget {
  final Map<String, dynamic> profile;

  const PublicProfileScreen({super.key, required this.profile});

  @override
  Widget build(BuildContext context) {
    final name = (profile['displayName'] ?? 'Student').toString();
    final university = (profile['university'] ?? '').toString();
    final major = (profile['major'] ?? '').toString();
    final bio = (profile['bio'] ?? '').toString();

    final skills = profile['skills'] is List
        ? (profile['skills'] as List).map((skill) => skill.toString()).toList()
        : <String>[];

    return Scaffold(
      backgroundColor: const Color(0xFFF5F9FF),
      appBar: AppBar(
        title: const Text(
          'Student Profile',
          style: TextStyle(color: navy, fontWeight: FontWeight.w800),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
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
              child: Center(
                child: Text(
                  name.isNotEmpty ? name[0].toUpperCase() : 'S',
                  style: const TextStyle(
                    color: primaryBlue,
                    fontSize: 43,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            ),
          ),

          const SizedBox(height: 17),

          Text(
            name,
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: navy,
              fontSize: 23,
              fontWeight: FontWeight.w800,
            ),
          ),

          if (major.isNotEmpty) ...[
            const SizedBox(height: 6),
            Text(
              major,
              textAlign: TextAlign.center,
              style: const TextStyle(color: mutedText, fontSize: 14),
            ),
          ],

          const SizedBox(height: 25),

          _infoCard(
            icon: Icons.school_outlined,
            title: 'University',
            value: university.isEmpty ? 'Not added yet' : university,
          ),

          _infoCard(
            icon: Icons.menu_book_outlined,
            title: 'Major',
            value: major.isEmpty ? 'Not added yet' : major,
          ),

          _infoCard(
            icon: Icons.person_outline_rounded,
            title: 'About me',
            value: bio.isEmpty ? 'No bio added yet.' : bio,
          ),

          Container(
            padding: const EdgeInsets.all(17),
            margin: const EdgeInsets.only(bottom: 13),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(18),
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
                      'Skills',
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

          const SizedBox(height: 12),

          SizedBox(
            height: 50,
            child: FilledButton.icon(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => PrivateChatScreen(otherProfile: profile),
                  ),
                );
              },
              icon: const Icon(Icons.chat_bubble_outline_rounded),
              label: const Text(
                'Message',
                style: TextStyle(fontWeight: FontWeight.w800),
              ),
              style: FilledButton.styleFrom(
                backgroundColor: primaryBlue,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _infoCard({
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
        crossAxisAlignment: CrossAxisAlignment.start,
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
                const SizedBox(height: 5),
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
}
