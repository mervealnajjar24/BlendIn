// KEŞFET SAYFASI
// Projeleri arama, filtreleme, beceriye göre sıralama ve katılma isteği gönderme.
// عربي: صفحة اكتشاف المشاريع.
// Discover tab: search, filter and ask to join projects. The projects that suit
// the student's skills best come first.
import 'dart:async';

import 'package:blendin/services/notification_service.dart';
import 'package:blendin/services/skill_match.dart';
import 'package:blendin/theme/app_colors.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

class DiscoverScreen extends StatefulWidget {
  const DiscoverScreen({super.key});

  @override
  State<DiscoverScreen> createState() => _DiscoverScreenState();
}

class _DiscoverScreenState extends State<DiscoverScreen> {
  final TextEditingController searchController = TextEditingController();

  String selectedCategory = 'All';

  List<Map<String, dynamic>> projects = [];

  StreamSubscription<QuerySnapshot<Map<String, dynamic>>>? projectsSubscription;

  // The signed-in student's own skills, from their public profile.
  List<String> mySkills = [];

  StreamSubscription<DocumentSnapshot<Map<String, dynamic>>>?
  profileSubscription;

  bool isLoading = true;
  String? loadError;

  final List<Color> projectColors = const [
    Color(0xFFDCEEFF),
    Color(0xFFE8EFFF),
    Color(0xFFE2F3FF),
    Color(0xFFE8F1FF),
  ];

  final List<IconData> projectIcons = const [
    Icons.code_rounded,
    Icons.auto_awesome_rounded,
    Icons.groups_rounded,
    Icons.lightbulb_outline_rounded,
  ];

  @override
  void initState() {
    super.initState();
    listenToProjects();
    listenToMySkills();
  }

  // Öğrencinin becerilerini canlı dinler, profil değişince yüzde de değişir.
  // Editing the skills in the profile updates the match right away.
  void listenToMySkills() {
    final user = FirebaseAuth.instance.currentUser;

    if (user == null) return;

    profileSubscription = FirebaseFirestore.instance
        .collection('public_profiles')
        .doc(user.uid)
        .snapshots()
        .listen(
          (snapshot) {
            if (!mounted) return;

            final skills = snapshot.data()?['skills'];

            setState(() {
              mySkills = skills is List
                  ? skills.map((skill) => skill.toString()).toList()
                  : [];
            });
          },
          onError: (Object error) {
            // Projects are still listed, only without a match.
            debugPrint('Could not load skills: $error');
          },
        );
  }

  // SKILL MATCH: proje için uyum yüzdesini hesaplar.
  // Hesaplama skill_match.dart dosyasında.
  // عربي: نسبة التوافق.
  // Shown for every project that lists skills, except the student's own.
  SkillMatch? matchFor(Map<String, dynamic> project) {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    final skills = project['skills'] as List<String>;

    if (mySkills.isEmpty || skills.isEmpty || project['ownerId'] == uid) {
      return null;
    }

    return matchSkills(mine: mySkills, needed: skills);
  }

  // Projeye katılabilir miyim? Üye değilsem ve ekip dolu değilse evet.
  bool canJoin(Map<String, dynamic> project) {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    final memberIds = project['memberIds'] as List<String>;

    return !memberIds.contains(uid) &&
        memberIds.length < (project['teamSize'] as int);
  }

  // PROJELERİ CANLI DİNLEME: yeni proje eklenince liste kendiliğinden güncellenir.
  // Keeps the list live: a new or edited project appears without a restart.
  void listenToProjects() {
    projectsSubscription = FirebaseFirestore.instance
        .collection('projects')
        .orderBy('createdAt', descending: true)
        .snapshots()
        .listen(
          showProjects,
          onError: (Object error) {
            if (!mounted) return;

            setState(() {
              isLoading = false;
              loadError = error.toString();
            });
          },
        );
  }

  void showProjects(QuerySnapshot<Map<String, dynamic>> snapshot) {
    try {
      final loadedProjects = snapshot.docs.map((doc) {
        final data = doc.data();

        final rawSkills = data['skills'];
        final List<String> skills = rawSkills is List
            ? rawSkills.map((item) => item.toString()).toList()
            : rawSkills is String
            ? rawSkills
                  .split(',')
                  .map((s) => s.trim())
                  .where((s) => s.isNotEmpty)
                  .toList()
            : <String>[];

        final teamSize = data['teamSize'] is num
            ? (data['teamSize'] as num).toInt()
            : 4;

        final rawMemberIds = data['memberIds'];
        final List<String> memberIds = rawMemberIds is List
            ? rawMemberIds.map((id) => id.toString()).toSet().toList()
            : <String>[];

        final ownerId = data['ownerId']?.toString() ?? '';

        if (ownerId.isNotEmpty && !memberIds.contains(ownerId)) {
          memberIds.insert(0, ownerId);
        }

        final memberCount = memberIds.isNotEmpty
            ? memberIds.length
            : (data['members'] is num ? (data['members'] as num).toInt() : 1);

        return <String, dynamic>{
          'id': doc.id,
          'name': data['title']?.toString() ?? 'Untitled Project',
          'description': data['description']?.toString() ?? '',
          'category': data['category']?.toString() ?? 'Other',
          'skills': skills,
          'members': '$memberCount/$teamSize',
          'icon': projectIcons[doc.id.hashCode.abs() % projectIcons.length],
          'color': projectColors[doc.id.hashCode.abs() % projectColors.length],
          'ownerId': ownerId,
          'memberIds': memberIds,
          'teamSize': teamSize,
        };
      }).toList();

      if (!mounted) return;

      setState(() {
        projects = loadedProjects;
        isLoading = false;
        loadError = null;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        isLoading = false;
        loadError = e.toString();
      });
    }
  }

  final List<String> categories = [
    'All',
    'AI',
    'Mobile',
    'Web',
    'Data Science',
    'Education',
    'Environment',
    'Health',
    'Other',
  ];

  // Compares whole words, so "ai" matches "AI" but not "email".
  bool hasWord(String text, String word) {
    return text.split(RegExp(r'[^a-z0-9]+')).contains(word);
  }

  // ARAMA VE FİLTRE: arama metnine ve seçilen kategoriye göre projeleri süzer.
  // عربي: البحث والفلترة.
  List<Map<String, dynamic>> get filteredProjects {
    final query = searchController.text.trim().toLowerCase();

    final results = projects.where((project) {
      final name = (project['name'] as String).toLowerCase();
      final description = (project['description'] as String).toLowerCase();
      final category = (project['category'] as String).toLowerCase();

      final skills = (project['skills'] as List)
          .map((skill) => skill.toString())
          .join(' ')
          .toLowerCase();

      final matchesSearch =
          query.isEmpty ||
          name.contains(query) ||
          description.contains(query) ||
          category.contains(query) ||
          skills.contains(query);

      final matchesCategory = switch (selectedCategory) {
        'All' => true,
        'AI' =>
          category == 'artificial intelligence' ||
              hasWord(skills, 'ai') ||
              skills.contains('machine learning'),
        'Mobile' =>
          category == 'mobile development' || hasWord(skills, 'flutter'),
        'Web' => category == 'web development',
        _ => category == selectedCategory.toLowerCase(),
      };

      return matchesSearch && matchesCategory;
    }).toList();

    // SIRALAMA: önce katılabileceğim projeler, yüksek yüzdeden düşüğe.
    // عربي: ترتيب المشاريع حسب النسبة.
    // Best match first, among the projects that the student can still join.
    // The others follow, and equal ones stay newest first.
    final percents = {
      for (final project in results)
        project['id']: canJoin(project) ? matchFor(project)?.percent ?? -1 : -2,
    };
    final newestFirst = {
      for (final (index, project) in results.indexed) project['id']: index,
    };

    return results..sort((a, b) {
      final byMatch = percents[b['id']]!.compareTo(percents[a['id']]!);

      return byMatch != 0
          ? byMatch
          : newestFirst[a['id']]!.compareTo(newestFirst[b['id']]!);
    });
  }

  @override
  void dispose() {
    projectsSubscription?.cancel();
    profileSubscription?.cancel();
    searchController.dispose();
    super.dispose();
  }

  // PROJE DETAY PENCERESİ: eksik beceriler ve katılma butonu burada.
  void showProjectDetails(Map<String, dynamic> project) {
    final user = FirebaseAuth.instance.currentUser;
    final projectId = project['id']?.toString() ?? '';
    final ownerId = project['ownerId']?.toString() ?? '';
    final memberIds = (project['memberIds'] as List? ?? [])
        .map((id) => id.toString())
        .toSet();

    if (ownerId.isNotEmpty) {
      memberIds.add(ownerId);
    }

    final teamSize = project['teamSize'] is num
        ? (project['teamSize'] as num).toInt()
        : 4;

    final memberCount = memberIds.length;
    final isOwner = user != null && user.uid == ownerId;
    final isMember = user != null && memberIds.contains(user.uid);
    final isFull = memberCount >= teamSize;
    final match = matchFor(project);

    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      backgroundColor: Colors.white,
      builder: (sheetContext) {
        final skills = (project['skills'] as List)
            .map((skill) => skill.toString())
            .toList();

        String buttonText;
        if (isOwner) {
          buttonText = 'Your Project';
        } else if (isMember) {
          buttonText = 'Already a Member';
        } else if (isFull) {
          buttonText = 'Team Full';
        } else {
          buttonText = 'Request to Join';
        }

        return Padding(
          padding: const EdgeInsets.fromLTRB(24, 12, 24, 32),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 60,
                height: 60,
                decoration: BoxDecoration(
                  color: project['color'] as Color,
                  borderRadius: BorderRadius.circular(18),
                ),
                child: Icon(
                  project['icon'] as IconData,
                  color: primaryBlue,
                  size: 32,
                ),
              ),
              const SizedBox(height: 18),
              Text(
                project['name'] as String,
                style: const TextStyle(
                  color: navy,
                  fontSize: 24,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 10),
              Text(
                project['description'] as String,
                style: const TextStyle(
                  color: mutedText,
                  height: 1.6,
                  fontSize: 14,
                ),
              ),
              const SizedBox(height: 20),
              const Text(
                'Required skills',
                style: TextStyle(
                  color: navy,
                  fontWeight: FontWeight.w700,
                  fontSize: 16,
                ),
              ),
              const SizedBox(height: 10),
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
              if (match != null) ...[
                const SizedBox(height: 12),
                Text(
                  match.missing.isEmpty
                      ? '${match.percent}% match. You have every skill!'
                      : '${match.percent}% match. '
                            'Missing: ${match.missing.join(', ')}',
                  style: const TextStyle(
                    color: primaryBlue,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
              const SizedBox(height: 12),
              Row(
                children: [
                  const Icon(Icons.people_outline_rounded, color: primaryBlue),
                  const SizedBox(width: 8),
                  Text(
                    '$memberCount/$teamSize team members',
                    style: const TextStyle(color: mutedText),
                  ),
                ],
              ),
              const SizedBox(height: 24),
              SizedBox(
                width: double.infinity,
                height: 50,
                child: FilledButton(
                  onPressed: (isOwner || isMember || isFull)
                      ? null
                      : () async {
                          final currentUser = FirebaseAuth.instance.currentUser;
                          final messenger = ScaffoldMessenger.of(context);

                          if (currentUser == null) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text('Please sign in first.'),
                              ),
                            );
                            return;
                          }

                          try {
                            final requestRef = FirebaseFirestore.instance
                                .collection('join_requests')
                                .doc('${projectId}_${currentUser.uid}');

                            final existingRequest = await requestRef.get();

                            // Bekleyen istek varsa ikinci istek gönderilmez.
                            // Only a pending request blocks a new one. Someone
                            // who was rejected or left may ask again.
                            if (existingRequest.data()?['status'] ==
                                'pending') {
                              if (!mounted) return;
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                                  content: Text(
                                    'You have already requested to join this project.',
                                  ),
                                ),
                              );
                              return;
                            }

                            await requestRef.set({
                              'projectId': projectId,
                              'projectTitle': project['name']?.toString() ?? '',
                              'projectOwnerId': ownerId,
                              'requesterId': currentUser.uid,
                              'status': 'pending',
                              'createdAt': FieldValue.serverTimestamp(),
                            });

                            unawaited(
                              sendNotification(
                                recipientId: ownerId,
                                type: 'join_request',
                                sourceId: projectId,
                                title: 'New join request',
                                body:
                                    '${currentUserName()} wants to join '
                                    '${project['name']}',
                              ),
                            );

                            if (!mounted || !sheetContext.mounted) return;

                            Navigator.of(sheetContext).pop();

                            messenger.showSnackBar(
                              const SnackBar(
                                content: Text(
                                  'Your join request was sent successfully!',
                                ),
                              ),
                            );
                          } catch (e) {
                            if (!mounted) return;

                            messenger.showSnackBar(
                              SnackBar(
                                content: Text('Could not send request: $e'),
                              ),
                            );
                          }
                        },
                  style: FilledButton.styleFrom(
                    backgroundColor: primaryBlue,
                    foregroundColor: Colors.white,
                    disabledBackgroundColor: const Color(0xFFE4EDF8),
                    disabledForegroundColor: mutedText,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(15),
                    ),
                  ),
                  child: Text(
                    buttonText,
                    style: const TextStyle(fontWeight: FontWeight.w700),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final results = filteredProjects;

    return Scaffold(
      backgroundColor: backgroundBlue,
      appBar: AppBar(
        backgroundColor: backgroundBlue,
        surfaceTintColor: Colors.transparent,
        title: const Text(
          'Discover',
          style: TextStyle(
            color: navy,
            fontWeight: FontWeight.w800,
            fontSize: 25,
          ),
        ),
        actions: [
          IconButton(
            onPressed: () {
              searchController.clear();
              setState(() => selectedCategory = 'All');
            },
            tooltip: 'Reset search and filters',
            icon: const Icon(Icons.refresh_rounded, color: primaryBlue),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
        children: [
          const Text(
            'Find your people. Build something great.',
            style: TextStyle(color: mutedText, fontSize: 14),
          ),
          const SizedBox(height: 22),

          // Search field
          TextField(
            controller: searchController,
            onChanged: (_) => setState(() {}),
            decoration: InputDecoration(
              hintText: 'Search projects, skills...',
              hintStyle: const TextStyle(color: mutedText, fontSize: 13),
              prefixIcon: const Icon(Icons.search_rounded, color: primaryBlue),
              filled: true,
              fillColor: Colors.white,
              contentPadding: const EdgeInsets.symmetric(vertical: 17),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(17),
                borderSide: const BorderSide(color: Color(0xFFE4EDF8)),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(17),
                borderSide: const BorderSide(color: Color(0xFFE4EDF8)),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(17),
                borderSide: const BorderSide(color: primaryBlue, width: 1.5),
              ),
            ),
          ),
          const SizedBox(height: 22),

          const Text(
            'Explore categories',
            style: TextStyle(
              color: navy,
              fontSize: 17,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 12),

          // Category filters
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: categories.map((category) {
                final selected = selectedCategory == category;

                return Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: ChoiceChip(
                    label: Text(category),
                    selected: selected,
                    onSelected: (_) {
                      setState(() => selectedCategory = category);
                    },
                    selectedColor: primaryBlue,
                    backgroundColor: Colors.white,
                    side: BorderSide(
                      color: selected ? primaryBlue : const Color(0xFFE4EDF8),
                    ),
                    labelStyle: TextStyle(
                      color: selected ? Colors.white : navy,
                      fontWeight: FontWeight.w600,
                      fontSize: 12,
                    ),
                  ),
                );
              }).toList(),
            ),
          ),
          const SizedBox(height: 24),

          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Explore projects',
                style: TextStyle(
                  color: navy,
                  fontSize: 19,
                  fontWeight: FontWeight.w800,
                ),
              ),
              Text(
                '${results.length} found',
                style: const TextStyle(color: mutedText, fontSize: 12),
              ),
            ],
          ),
          const SizedBox(height: 14),

          if (mySkills.isEmpty && !isLoading)
            const Padding(
              padding: EdgeInsets.only(bottom: 14),
              child: Text(
                'Add your skills in Profile to see how well each project '
                'suits you.',
                style: TextStyle(color: mutedText, fontSize: 13),
              ),
            ),

          if (isLoading)
            const Padding(
              padding: EdgeInsets.all(28),
              child: Center(
                child: CircularProgressIndicator(color: primaryBlue),
              ),
            )
          else if (loadError != null)
            const Padding(
              padding: EdgeInsets.all(28),
              child: Text(
                'Could not load projects. Please try again later.',
                textAlign: TextAlign.center,
                style: TextStyle(color: mutedText),
              ),
            )
          else if (results.isEmpty)
            Container(
              padding: const EdgeInsets.all(28),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(20),
              ),
              child: const Column(
                children: [
                  Icon(Icons.search_off_rounded, color: primaryBlue, size: 42),
                  SizedBox(height: 12),
                  Text(
                    'No projects found',
                    style: TextStyle(color: navy, fontWeight: FontWeight.w700),
                  ),
                  SizedBox(height: 6),
                  Text(
                    'Try another keyword or category.',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: mutedText),
                  ),
                ],
              ),
            ),

          ...results.map((project) {
            final match = matchFor(project);
            final skills = (project['skills'] as List)
                .map((skill) => skill.toString())
                .toList();

            return Container(
              margin: const EdgeInsets.only(bottom: 15),
              padding: const EdgeInsets.all(17),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(22),
                border: Border.all(color: const Color(0xFFE4EDF8)),
                boxShadow: [
                  BoxShadow(
                    color: navy.withValues(alpha: 0.035),
                    blurRadius: 16,
                    offset: const Offset(0, 5),
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        width: 54,
                        height: 54,
                        decoration: BoxDecoration(
                          color: project['color'] as Color,
                          borderRadius: BorderRadius.circular(17),
                        ),
                        child: Icon(
                          project['icon'] as IconData,
                          color: primaryBlue,
                          size: 29,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              project['name'] as String,
                              style: const TextStyle(
                                color: navy,
                                fontSize: 16,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                            const SizedBox(height: 5),
                            Text(
                              project['category'] as String,
                              style: const TextStyle(
                                color: mutedText,
                                fontSize: 12,
                              ),
                            ),
                          ],
                        ),
                      ),
                      if (match != null) ...[
                        const SizedBox(width: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 6,
                          ),
                          decoration: BoxDecoration(
                            color: primaryBlue,
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Text(
                            '${match.percent}% match',
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                      ],
                      const Icon(
                        Icons.arrow_forward_ios_rounded,
                        color: primaryBlue,
                        size: 17,
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  Text(
                    project['description'] as String,
                    style: const TextStyle(
                      color: mutedText,
                      fontSize: 13,
                      height: 1.5,
                    ),
                  ),
                  const SizedBox(height: 13),
                  Wrap(
                    spacing: 7,
                    runSpacing: 7,
                    children: skills.map((skill) {
                      return Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 7,
                        ),
                        decoration: BoxDecoration(
                          color: backgroundBlue,
                          borderRadius: BorderRadius.circular(9),
                        ),
                        child: Text(
                          skill,
                          style: const TextStyle(
                            color: primaryBlue,
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      const Icon(
                        Icons.people_outline_rounded,
                        color: mutedText,
                        size: 18,
                      ),
                      const SizedBox(width: 6),
                      Text(
                        '${project['members']} members',
                        style: const TextStyle(color: mutedText, fontSize: 12),
                      ),
                      const Spacer(),
                      TextButton(
                        onPressed: () => showProjectDetails(project),
                        child: const Text(
                          'View details',
                          style: TextStyle(
                            color: primaryBlue,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            );
          }),
        ],
      ),
    );
  }
}
