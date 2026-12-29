// KİŞİ ARAMA SAYFASI
// Diğer öğrencileri bulup profillerini açmayı sağlar.
// عربي: البحث عن طلاب.
// Search for other students.
import 'package:blendin/screens/messages/public_profile_screen.dart';
import 'package:blendin/theme/app_colors.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

class PeopleScreen extends StatefulWidget {
  const PeopleScreen({super.key});

  @override
  State<PeopleScreen> createState() => _PeopleScreenState();
}

class _PeopleScreenState extends State<PeopleScreen> {
  final TextEditingController searchController = TextEditingController();

  String searchQuery = '';

  @override
  void dispose() {
    searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final currentUser = FirebaseAuth.instance.currentUser;

    return Scaffold(
      backgroundColor: backgroundBlue,
      appBar: AppBar(
        title: const Text(
          'Discover People',
          style: TextStyle(color: navy, fontWeight: FontWeight.w800),
        ),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(18, 12, 18, 16),
            child: TextField(
              controller: searchController,
              onChanged: (value) {
                setState(() {
                  searchQuery = value.trim().toLowerCase();
                });
              },
              decoration: InputDecoration(
                hintText: 'Search by name, university, major...',
                hintStyle: const TextStyle(color: mutedText, fontSize: 13),
                prefixIcon: const Icon(
                  Icons.search_rounded,
                  color: primaryBlue,
                ),
                suffixIcon: searchQuery.isNotEmpty
                    ? IconButton(
                        icon: const Icon(Icons.close_rounded),
                        onPressed: () {
                          searchController.clear();
                          setState(() => searchQuery = '');
                        },
                      )
                    : null,
                filled: true,
                fillColor: Colors.white,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(16),
                  borderSide: const BorderSide(color: Color(0xFFE4EDF8)),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(16),
                  borderSide: const BorderSide(color: Color(0xFFE4EDF8)),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(16),
                  borderSide: const BorderSide(color: primaryBlue, width: 1.4),
                ),
              ),
            ),
          ),

          Expanded(
            child: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
              stream: FirebaseFirestore.instance
                  .collection('public_profiles')
                  .snapshots(),
              builder: (context, snapshot) {
                if (snapshot.hasError) {
                  return const Center(
                    child: Padding(
                      padding: EdgeInsets.all(24),
                      child: Text(
                        'Could not load students.\n'
                        'Please check your Firestore rules.',
                        textAlign: TextAlign.center,
                        style: TextStyle(color: mutedText),
                      ),
                    ),
                  );
                }

                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(
                    child: CircularProgressIndicator(color: primaryBlue),
                  );
                }

                final currentUid = currentUser?.uid;

                final profiles = snapshot.data!.docs.where((doc) {
                  final data = doc.data();

                  // Do not show the currently signed-in user.
                  if (doc.id == currentUid) return false;

                  final name = (data['displayName'] ?? '')
                      .toString()
                      .toLowerCase();

                  final university = (data['university'] ?? '')
                      .toString()
                      .toLowerCase();

                  final major = (data['major'] ?? '').toString().toLowerCase();

                  final bio = (data['bio'] ?? '').toString().toLowerCase();

                  final skills = data['skills'] is List
                      ? (data['skills'] as List)
                            .map((skill) => skill.toString().toLowerCase())
                            .join(' ')
                      : '';

                  final searchableText =
                      '$name $university $major $bio $skills';

                  return searchableText.contains(searchQuery);
                }).toList();

                if (profiles.isEmpty) {
                  return Center(
                    child: Padding(
                      padding: const EdgeInsets.all(28),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Container(
                            width: 75,
                            height: 75,
                            decoration: BoxDecoration(
                              color: lightBlue,
                              borderRadius: BorderRadius.circular(25),
                            ),
                            child: const Icon(
                              Icons.people_outline_rounded,
                              color: primaryBlue,
                              size: 38,
                            ),
                          ),
                          const SizedBox(height: 16),
                          Text(
                            searchQuery.isEmpty
                                ? 'No other students yet'
                                : 'No students found',
                            style: const TextStyle(
                              color: navy,
                              fontSize: 17,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          const SizedBox(height: 7),
                          const Text(
                            'Students with public profiles will appear here.',
                            textAlign: TextAlign.center,
                            style: TextStyle(color: mutedText, height: 1.5),
                          ),
                        ],
                      ),
                    ),
                  );
                }

                return ListView.builder(
                  padding: const EdgeInsets.fromLTRB(18, 0, 18, 24),
                  itemCount: profiles.length,
                  itemBuilder: (context, index) {
                    final doc = profiles[index];
                    final data = doc.data();

                    final name = (data['displayName'] ?? 'Student').toString();

                    final university = (data['university'] ?? '').toString();

                    final major = (data['major'] ?? '').toString();

                    final skills = data['skills'] is List
                        ? (data['skills'] as List)
                              .map((skill) => skill.toString())
                              .toList()
                        : <String>[];

                    return Container(
                      margin: const EdgeInsets.only(bottom: 13),
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(19),
                        border: Border.all(color: const Color(0xFFE4EDF8)),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Container(
                                width: 53,
                                height: 53,
                                decoration: BoxDecoration(
                                  color: lightBlue,
                                  borderRadius: BorderRadius.circular(17),
                                ),
                                child: Center(
                                  child: Text(
                                    name.isNotEmpty
                                        ? name[0].toUpperCase()
                                        : 'S',
                                    style: const TextStyle(
                                      color: primaryBlue,
                                      fontSize: 23,
                                      fontWeight: FontWeight.w800,
                                    ),
                                  ),
                                ),
                              ),
                              const SizedBox(width: 13),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      name,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: const TextStyle(
                                        color: navy,
                                        fontSize: 16,
                                        fontWeight: FontWeight.w800,
                                      ),
                                    ),
                                    if (major.isNotEmpty) ...[
                                      const SizedBox(height: 4),
                                      Text(
                                        major,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: const TextStyle(
                                          color: mutedText,
                                          fontSize: 12,
                                        ),
                                      ),
                                    ],
                                  ],
                                ),
                              ),
                              const Icon(
                                Icons.person_outline_rounded,
                                color: primaryBlue,
                              ),
                            ],
                          ),

                          if (university.isNotEmpty) ...[
                            const SizedBox(height: 13),
                            Row(
                              children: [
                                const Icon(
                                  Icons.school_outlined,
                                  color: primaryBlue,
                                  size: 17,
                                ),
                                const SizedBox(width: 7),
                                Expanded(
                                  child: Text(
                                    university,
                                    style: const TextStyle(
                                      color: mutedText,
                                      fontSize: 12,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ],

                          if (skills.isNotEmpty) ...[
                            const SizedBox(height: 12),
                            Wrap(
                              spacing: 7,
                              runSpacing: 7,
                              children: skills.take(4).map((skill) {
                                return Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 10,
                                    vertical: 6,
                                  ),
                                  decoration: BoxDecoration(
                                    color: lightBlue,
                                    borderRadius: BorderRadius.circular(9),
                                  ),
                                  child: Text(
                                    skill,
                                    style: const TextStyle(
                                      color: navy,
                                      fontSize: 11,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                );
                              }).toList(),
                            ),
                          ],

                          const SizedBox(height: 14),

                          SizedBox(
                            width: double.infinity,
                            child: OutlinedButton(
                              onPressed: () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (_) => PublicProfileScreen(
                                      profile: {...data, 'uid': doc.id},
                                    ),
                                  ),
                                );
                              },
                              style: OutlinedButton.styleFrom(
                                foregroundColor: primaryBlue,
                                side: const BorderSide(color: primaryBlue),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                              ),
                              child: const Text('View Profile'),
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
        ],
      ),
    );
  }
}
