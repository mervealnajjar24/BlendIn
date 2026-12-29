
import 'dart:async';

import 'package:flutter/material.dart';
import 'screens/discover_screen.dart';
import 'package:firebase_core/firebase_core.dart';
import 'firebase_options.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'screens/auth_screen.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'screens/project_details_screen.dart';
import 'screens/notifications_screen.dart';
import 'screens/people_screen.dart';
import 'screens/private_chat_screen.dart';
import 'services/member_names.dart';
import 'services/notification_service.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  runApp(const BlendInApp());
}

// BlendIn color palette
const Color primaryBlue = Color(0xFF3478E5);
const Color lightBlue = Color(0xFFDCEEFF);
const Color navy = Color(0xFF17365D);
const Color backgroundBlue = Color(0xFFF5F9FF);
const Color mutedText = Color(0xFF74849A);

class BlendInApp extends StatelessWidget {
  const BlendInApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'BlendIn',
      theme: ThemeData(
        useMaterial3: true,
        scaffoldBackgroundColor: backgroundBlue,
        colorScheme: ColorScheme.fromSeed(
          seedColor: primaryBlue,
          surface: Colors.white,
        ),
        appBarTheme: const AppBarTheme(
          backgroundColor: backgroundBlue,
          foregroundColor: navy,
          elevation: 0,
          surfaceTintColor: Colors.transparent,
        ),
        fontFamily: 'Roboto',
      ),
      home: StreamBuilder<User?>(
        stream: FirebaseAuth.instance.authStateChanges(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Scaffold(
              body: Center(
                child: CircularProgressIndicator(
                  color: primaryBlue,
                ),
              ),
            );
          }

          if (snapshot.hasData) {
            return const MainNavigation();
          }

          return const AuthScreen();
        },
      ),
    );
  }
}

class MainNavigation extends StatefulWidget {
  const MainNavigation({super.key});

  @override
  State<MainNavigation> createState() => _MainNavigationState();
}

class _MainNavigationState extends State<MainNavigation> {
  int selectedTab = 0;

  final List<Widget> pages = const [
    HomeScreen(),
    DiscoverScreen(),
    CreateScreen(),
    MessagesScreen(),
    ProfileScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(
        index: selectedTab,
        children: pages,
      ),
      bottomNavigationBar: NavigationBar(
        backgroundColor: Colors.white,
        indicatorColor: lightBlue,
        selectedIndex: selectedTab,
        onDestinationSelected: (index) {
          setState(() {
            selectedTab = index;
          });
        },
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.home_outlined),
            selectedIcon: Icon(Icons.home_rounded),
            label: 'Home',
          ),
          NavigationDestination(
            icon: Icon(Icons.explore_outlined),
            selectedIcon: Icon(Icons.explore_rounded),
            label: 'Discover',
          ),
          NavigationDestination(
            icon: Icon(Icons.add_circle_outline_rounded),
            selectedIcon: Icon(Icons.add_circle_rounded),
            label: 'Create',
          ),
          NavigationDestination(
            icon: Icon(Icons.chat_bubble_outline_rounded),
            selectedIcon: Icon(Icons.chat_bubble_rounded),
            label: 'Messages',
          ),
          NavigationDestination(
            icon: Icon(Icons.person_outline_rounded),
            selectedIcon: Icon(Icons.person_rounded),
            label: 'Profile',
          ),
        ],
      ),
    );
  }
}

// --------------------------------------------------
// HOME SCREEN
// --------------------------------------------------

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
                style: TextStyle(
                  color: mutedText,
                  fontSize: 15,
                  height: 1.6,
                ),
              ),
              const SizedBox(height: 25),

              // Welcome banner
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [
                      Color(0xFF3478E5),
                      Color(0xFF70A8F5),
                    ],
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
                        style: TextStyle(
                          fontWeight: FontWeight.w800,
                        ),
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
                  style: TextStyle(
                    color: mutedText,
                    fontSize: 12,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// --------------------------------------------------
// REUSABLE HOME WIDGETS
// --------------------------------------------------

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
            border: Border.all(
              color: const Color(0xFFE4EDF8),
            ),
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
                child: Icon(
                  icon,
                  color: primaryBlue,
                  size: 25,
                ),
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
                style: const TextStyle(
                  color: mutedText,
                  fontSize: 12,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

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
        border: Border.all(
          color: const Color(0xFFE4EDF8),
        ),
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
                child: Icon(
                  icon,
                  color: primaryBlue,
                  size: 28,
                ),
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
                      style: const TextStyle(
                        color: mutedText,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 13),
          Text(
            description,
            style: const TextStyle(
              color: mutedText,
              height: 1.5,
              fontSize: 13,
            ),
          ),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.symmetric(
              horizontal: 10,
              vertical: 8,
            ),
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
                style: const TextStyle(
                  color: mutedText,
                  fontSize: 12,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

// --------------------------------------------------
// CREATE PROJECT SCREEN
// --------------------------------------------------

class CreateScreen extends StatefulWidget {
  const CreateScreen({super.key});

  @override
  State<CreateScreen> createState() => _CreateScreenState();
}

class _CreateScreenState extends State<CreateScreen> {
  final formKey = GlobalKey<FormState>();
  final nameController = TextEditingController();
  final descriptionController = TextEditingController();
  final skillsController = TextEditingController();

  String category = 'Mobile Development';
  String teamSize = '4';

  final categories = const [
    'Mobile Development',
    'Artificial Intelligence',
    'Web Development',
    'Data Science',
    'Environment',
    'Education',
    'Health',
    'Other',
  ];

  @override
  void dispose() {
    nameController.dispose();
    descriptionController.dispose();
    skillsController.dispose();
    super.dispose();
  }

 
Future<void> createProject() async {
  if (!formKey.currentState!.validate()) return;

  final user = FirebaseAuth.instance.currentUser;

  if (user == null) {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Please sign in to create a project.'),
      ),
    );
    return;
  }

  try {
    await FirebaseFirestore.instance.collection('projects').add({
      'title': nameController.text.trim(),
      'description': descriptionController.text.trim(),
      'skills': skillsController.text
          .split(',')
          .map((skill) => skill.trim())
          .where((skill) => skill.isNotEmpty)
          .toList(),
      'category': category,
      'teamSize': int.tryParse(teamSize) ?? 4,
      'ownerId': user.uid,
      'memberIds': [user.uid],
      'members': 1,
      'formerMembers': <String>[],
      'createdAt': FieldValue.serverTimestamp(),
    });

    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Project created successfully!'),
      ),
    );

    formKey.currentState!.reset();
    nameController.clear();
    descriptionController.clear();
    skillsController.clear();

    setState(() {
      category = 'Mobile Development';
      teamSize = '4';
    });
  } catch (e) {
    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Failed to create project: $e'),
      ),
    );
  }
}


  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Create a Project',
          style: TextStyle(
            color: navy,
            fontWeight: FontWeight.w800,
          ),
        ),
      ),
      body: Form(
        key: formKey,
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            const Text(
              'Have a great idea?',
              style: TextStyle(
                color: navy,
                fontSize: 27,
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              'Share it with students and find your future teammates.',
              style: TextStyle(
                color: mutedText,
                height: 1.5,
              ),
            ),
            const SizedBox(height: 25),
            _FormLabel(label: 'Project name'),
            const SizedBox(height: 8),
            TextFormField(
              controller: nameController,
              decoration: _inputDecoration(
                'Enter your project name',
                Icons.lightbulb_outline_rounded,
              ),
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return 'Please enter a project name.';
                }
                return null;
              },
            ),
            const SizedBox(height: 20),
            _FormLabel(label: 'Project description'),
            const SizedBox(height: 8),
            TextFormField(
              controller: descriptionController,
              maxLines: 4,
              decoration: _inputDecoration(
                'Describe your idea and its goal',
                Icons.description_outlined,
              ),
              validator: (value) {
                if (value == null || value.trim().length < 10) {
                  return 'Please write at least 10 characters.';
                }
                return null;
              },
            ),
            const SizedBox(height: 20),
            _FormLabel(label: 'Project category'),
            const SizedBox(height: 8),
            DropdownButtonFormField<String>(
              initialValue: category,
              decoration: _inputDecoration(
                'Choose a category',
                Icons.category_outlined,
              ),
              items: categories.map((item) {
                return DropdownMenuItem(
                  value: item,
                  child: Text(item),
                );
              }).toList(),
              onChanged: (value) {
                if (value != null) {
                  setState(() => category = value);
                }
              },
            ),
            const SizedBox(height: 20),
            _FormLabel(label: 'Required skills'),
            const SizedBox(height: 8),
            TextFormField(
              controller: skillsController,
              decoration: _inputDecoration(
                'e.g. Flutter, Python, UI/UX',
                Icons.code_rounded,
              ),
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return 'Enter at least one required skill.';
                }
                return null;
              },
            ),
            const SizedBox(height: 20),
            _FormLabel(label: 'Maximum team size'),
            const SizedBox(height: 8),
            DropdownButtonFormField<String>(
              initialValue: teamSize,
              decoration: _inputDecoration(
                'Select team size',
                Icons.people_outline_rounded,
              ),
              items: ['2', '3', '4', '5', '6', '8', '10'].map((size) {
                return DropdownMenuItem(
                  value: size,
                  child: Text('$size members'),
                );
              }).toList(),
              onChanged: (value) {
                if (value != null) {
                  setState(() => teamSize = value);
                }
              },
            ),
            const SizedBox(height: 28),
            SizedBox(
              height: 52,
              child: FilledButton.icon(
                onPressed: createProject,
                icon: const Icon(Icons.add_rounded),
                label: const Text(
                  'Create Project',
                  style: TextStyle(fontWeight: FontWeight.w800),
                ),
                style: FilledButton.styleFrom(
                  backgroundColor: primaryBlue,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(15),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 12),
          ],
        ),
      ),
    );
  }
}

class _FormLabel extends StatelessWidget {
  final String label;

  const _FormLabel({required this.label});

  @override
  Widget build(BuildContext context) {
    return Text(
      label,
      style: const TextStyle(
        color: navy,
        fontSize: 14,
        fontWeight: FontWeight.w700,
      ),
    );
  }
}

InputDecoration _inputDecoration(String hint, IconData icon) {
  return InputDecoration(
    hintText: hint,
    hintStyle: const TextStyle(
      color: mutedText,
      fontSize: 13,
    ),
    prefixIcon: Icon(icon, color: primaryBlue),
    filled: true,
    fillColor: Colors.white,
    contentPadding: const EdgeInsets.all(16),
    border: OutlineInputBorder(
      borderRadius: BorderRadius.circular(15),
      borderSide: const BorderSide(color: Color(0xFFE4EDF8)),
    ),
    enabledBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(15),
      borderSide: const BorderSide(color: Color(0xFFE4EDF8)),
    ),
    focusedBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(15),
      borderSide: const BorderSide(
        color: primaryBlue,
        width: 1.5,
      ),
    ),
  );
}

// --------------------------------------------------
// MESSAGES SCREEN
// --------------------------------------------------


class MessagesScreen extends StatefulWidget {
  const MessagesScreen({super.key});

  @override
  State<MessagesScreen> createState() => _MessagesScreenState();
}

class _MessagesScreenState extends State<MessagesScreen> {
  final TextEditingController searchController = TextEditingController();

  Stream<QuerySnapshot<Map<String, dynamic>>>? conversationsStream;

  @override
  void initState() {
  super.initState();

  final user = FirebaseAuth.instance.currentUser;

  if (user != null) {
    conversationsStream = FirebaseFirestore.instance
        .collection('private_chats')
        .where('participants', arrayContains: user.uid)
        .snapshots();
  }
}


  @override
  void dispose() {
    searchController.dispose();
    super.dispose();
  }

  Future<List<Map<String, dynamic>>> loadConversations(
    List<QueryDocumentSnapshot<Map<String, dynamic>>> docs,
    String currentUid,
  ) async {
    final conversations = <Map<String, dynamic>>[];

    for (final doc in docs) {
      final chatData = doc.data();

      final participants =
          List<String>.from(chatData['participants'] ?? []);

      final otherUid = participants.firstWhere(
        (uid) => uid != currentUid,
        orElse: () => '',
      );

      if (otherUid.isEmpty) continue;

      final profileSnapshot = await FirebaseFirestore.instance
          .collection('public_profiles')
          .doc(otherUid)
          .get();

      final profile = profileSnapshot.data() ?? {};

      conversations.add({
        'uid': otherUid,
        'displayName': profile['displayName']?.toString() ?? 'Student',
        'university': profile['university']?.toString() ?? '',
        'major': profile['major']?.toString() ?? '',
        'bio': profile['bio']?.toString() ?? '',
        'skills': profile['skills'] ?? [],
        'lastMessage': chatData['lastMessage']?.toString() ?? '',
        'updatedAt': chatData['updatedAt'],
      });
    }

    conversations.sort((a, b) {
      final aTime = a['updatedAt'];
      final bTime = b['updatedAt'];

      final aMillis =
          aTime is Timestamp ? aTime.millisecondsSinceEpoch : 0;
      final bMillis =
          bTime is Timestamp ? bTime.millisecondsSinceEpoch : 0;

      return bMillis.compareTo(aMillis);
    });

    return conversations;
  }

  String formatMessageTime(dynamic value) {
    if (value is! Timestamp) return '';

    final date = value.toDate();
    final now = DateTime.now();

    if (date.year == now.year &&
        date.month == now.month &&
        date.day == now.day) {
      final hour = date.hour % 12 == 0 ? 12 : date.hour % 12;
      final minute = date.minute.toString().padLeft(2, '0');
      final period = date.hour >= 12 ? 'PM' : 'AM';

      return '$hour:$minute $period';
    }

    if (date.year == now.year) {
      return '${date.day}/${date.month}';
    }

    return '${date.day}/${date.month}/${date.year}';
  }

  void openChat(Map<String, dynamic> profile) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => PrivateChatScreen(
          otherProfile: profile,
        ),
      ),
    );
  }

  void openPeopleScreen() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => const PeopleScreen(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;

    if (user == null || conversationsStream == null) {
      return const Scaffold(
        body: Center(child: Text('Please sign in to view messages.')),
      );
    }

    return Scaffold(
      backgroundColor: const Color(0xFFF4F8FF),
      appBar: AppBar(
        backgroundColor: const Color(0xFFF4F8FF),
        elevation: 0,
        title: const Text(
          'Messages',
          style: TextStyle(
            color: navy,
            fontWeight: FontWeight.w800,
            fontSize: 23,
          ),
        ),
        actions: [
          IconButton(
            onPressed: openPeopleScreen,
            icon: const Icon(
              Icons.person_search_rounded,
              color: primaryBlue,
              size: 27,
            ),
            tooltip: 'Find people',
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(18, 12, 18, 24),
        children: [
          Container(
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: const Color(0xFFE4EDF8)),
            ),
            child: TextField(
              controller: searchController,
              onChanged: (_) => setState(() {}),
              decoration: const InputDecoration(
                hintText: 'Search conversations...',
                hintStyle: TextStyle(
                  color: mutedText,
                  fontSize: 14,
                ),
                prefixIcon: Icon(
                  Icons.search_rounded,
                  color: primaryBlue,
                ),
                border: InputBorder.none,
                contentPadding: EdgeInsets.symmetric(vertical: 15),
              ),
            ),
          ),

          const SizedBox(height: 28),

          const Text(
            'Recent Conversations',
            style: TextStyle(
              color: navy,
              fontSize: 18,
              fontWeight: FontWeight.w800,
            ),
          ),

          const SizedBox(height: 14),

          StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
            stream: conversationsStream,
            builder: (context, snapshot) {
              if (snapshot.hasError) {
  debugPrint('MESSAGES FIRESTORE ERROR: ${snapshot.error}');

  return Padding(
    padding: const EdgeInsets.all(20),
    child: Text(
      'Error: ${snapshot.error}',
      textAlign: TextAlign.center,
      style: const TextStyle(
        color: Colors.red,
        fontSize: 12,
      ),
    ),
  );
}

              if (snapshot.connectionState == ConnectionState.waiting) {
                return const Padding(
                  padding: EdgeInsets.all(30),
                  child: Center(
                    child: CircularProgressIndicator(
                      color: primaryBlue,
                    ),
                  ),
                );
              }

              final docs = snapshot.data?.docs ?? [];

              if (docs.isEmpty) {
                return Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 20,
                    vertical: 25,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(
                      color: const Color(0xFFE4EDF8),
                    ),
                  ),
                  child: const Column(
                    children: [
                      Icon(
                        Icons.chat_bubble_outline_rounded,
                        color: primaryBlue,
                        size: 42,
                      ),
                      SizedBox(height: 15),
                      Text(
                        'No conversations yet',
                        style: TextStyle(
                          color: navy,
                          fontSize: 16,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      SizedBox(height: 7),
                      Text(
                        'Start connecting with other students and your conversations will appear here.',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: mutedText,
                          height: 1.5,
                          fontSize: 13,
                        ),
                      ),
                    ],
                  ),
                );
              }

              return FutureBuilder<List<Map<String, dynamic>>>(
                future: loadConversations(docs, user.uid),
                builder: (context, conversationsSnapshot) {
                  if (conversationsSnapshot.connectionState ==
                      ConnectionState.waiting) {
                    return const Padding(
                      padding: EdgeInsets.all(25),
                      child: Center(
                        child: CircularProgressIndicator(
                          color: primaryBlue,
                        ),
                      ),
                    );
                  }

                  if (conversationsSnapshot.hasError) {
                    return const Text(
                      'Could not load user profiles.',
                      style: TextStyle(color: mutedText),
                    );
                  }

                  final conversations =
                      conversationsSnapshot.data ?? [];

                  final searchText =
                      searchController.text.trim().toLowerCase();

                  final filteredConversations =
                      conversations.where((conversation) {
                    final name = conversation['displayName']
                        .toString()
                        .toLowerCase();

                    final message = conversation['lastMessage']
                        .toString()
                        .toLowerCase();

                    return name.contains(searchText) ||
                        message.contains(searchText);
                  }).toList();

                  if (filteredConversations.isEmpty) {
                    return const Padding(
                      padding: EdgeInsets.all(25),
                      child: Center(
                        child: Text(
                          'No matching conversations found.',
                          style: TextStyle(color: mutedText),
                        ),
                      ),
                    );
                  }

                  return Column(
                    children: filteredConversations.map((profile) {
                      final name =
                          profile['displayName']?.toString() ?? 'Student';

                      final lastMessage =
                          profile['lastMessage']?.toString() ?? '';

                      final time =
                          formatMessageTime(profile['updatedAt']);

                      return Container(
                        margin: const EdgeInsets.only(bottom: 10),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(18),
                          border: Border.all(
                            color: const Color(0xFFE4EDF8),
                          ),
                        ),
                        child: ListTile(
                          contentPadding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 7,
                          ),
                          onTap: () => openChat(profile),
                          leading: CircleAvatar(
                            radius: 26,
                            backgroundColor: lightBlue,
                            child: Text(
                              name.isNotEmpty
                                  ? name[0].toUpperCase()
                                  : 'S',
                              style: const TextStyle(
                                color: primaryBlue,
                                fontWeight: FontWeight.w800,
                                fontSize: 19,
                              ),
                            ),
                          ),
                          title: Text(
                            name,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              color: navy,
                              fontWeight: FontWeight.w800,
                              fontSize: 14,
                            ),
                          ),
                          subtitle: Padding(
                            padding: const EdgeInsets.only(top: 5),
                            child: Text(
                              lastMessage.isEmpty
                                  ? 'Start a conversation'
                                  : lastMessage,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                color: mutedText,
                                fontSize: 12,
                              ),
                            ),
                          ),
                          trailing: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            crossAxisAlignment: CrossAxisAlignment.end,
                            children: [
                              Text(
                                time,
                                style: const TextStyle(
                                  color: mutedText,
                                  fontSize: 10,
                                ),
                              ),
                              const SizedBox(height: 7),
                              const Icon(
                                Icons.chevron_right_rounded,
                                color: primaryBlue,
                                size: 20,
                              ),
                            ],
                          ),
                        ),
                      );
                    }).toList(),
                  );
                },
              );
            },
          ),

          const SizedBox(height: 28),

          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Discover People',
                style: TextStyle(
                  color: navy,
                  fontSize: 18,
                  fontWeight: FontWeight.w800,
                ),
              ),
              TextButton(
                onPressed: openPeopleScreen,
                child: const Text(
                  'See all',
                  style: TextStyle(
                    color: primaryBlue,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),

          const SizedBox(height: 4),

          InkWell(
            onTap: openPeopleScreen,
            borderRadius: BorderRadius.circular(20),
            child: Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(
                  color: const Color(0xFFE4EDF8),
                ),
              ),
              child: const Row(
                children: [
                  Icon(
                    Icons.people_alt_outlined,
                    color: primaryBlue,
                    size: 35,
                  ),
                  SizedBox(width: 13),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Meet new students',
                          style: TextStyle(
                            color: navy,
                            fontWeight: FontWeight.w800,
                            fontSize: 14,
                          ),
                        ),
                        SizedBox(height: 5),
                        Text(
                          'Find people with similar interests and start collaborating.',
                          style: TextStyle(
                            color: mutedText,
                            fontSize: 12,
                            height: 1.4,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Icon(
                    Icons.arrow_forward_ios_rounded,
                    color: primaryBlue,
                    size: 17,
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}


// --------------------------------------------------
// PROFILE SCREEN
// --------------------------------------------------


class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;

    if (user == null) {
      return const Scaffold(
        body: Center(child: Text('Please sign in.')),
      );
    }

    final userRef = FirebaseFirestore.instance
        .collection('users')
        .doc(user.uid);

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'My Profile',
          style: TextStyle(
            color: navy,
            fontWeight: FontWeight.w800,
          ),
        ),
      ),
      body: StreamBuilder<DocumentSnapshot<Map<String, dynamic>>>(
        stream: userRef.snapshots(),
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return const Center(
              child: Text('Could not load your profile.'),
            );
          }

          if (!snapshot.hasData) {
            return const Center(
              child: CircularProgressIndicator(
                color: primaryBlue,
              ),
            );
          }

          final data = snapshot.data!.data() ?? {};

          final name = data['displayName']?.toString() ??
              user.email?.split('@').first ??
              'Student';

          final email = data['email']?.toString() ??
              user.email ??
              '';

          final university =
              data['university']?.toString() ?? '';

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
                style: const TextStyle(
                  color: mutedText,
                  fontSize: 13,
                ),
              ),

              const SizedBox(height: 22),

              SizedBox(
                height: 46,
                child: FilledButton.icon(
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => EditProfileScreen(
                          userData: data,
                        ),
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
                value: university.isEmpty
                    ? 'Not added yet'
                    : university,
              ),

              _profileInfoCard(
                icon: Icons.menu_book_outlined,
                title: 'Major',
                value: major.isEmpty ? 'Not added yet' : major,
              ),

              _profileInfoCard(
                icon: Icons.person_outline,
                title: 'About me',
                value: bio.isEmpty ? 'Tell us about yourself'
                    : bio,
              ),

              Container(
                padding: const EdgeInsets.all(17),
                margin: const EdgeInsets.only(bottom: 12),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(17),
                  border: Border.all(
                    color: const Color(0xFFE4EDF8),
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Row(
                      children: [
                        Icon(
                          Icons.code_rounded,
                          color: primaryBlue,
                        ),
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
                    MaterialPageRoute(
                      builder: (_) => const MyProjectsScreen(),
                    ),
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
                    MaterialPageRoute(
                      builder: (_) => const SettingsScreen(),
                    ),
                  );
                },
              ),

              const SizedBox(height: 24),

              OutlinedButton.icon(
                onPressed: () async {
                  try {
                    await FirebaseAuth.instance.signOut();
                  } catch (e) {
                    if (!context.mounted) return;

                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text(
                          'Could not sign out. Please try again.',
                        ),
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
      border: Border.all(
        color: const Color(0xFFE4EDF8),
      ),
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
                style: const TextStyle(
                  color: mutedText,
                  fontSize: 13,
                ),
              ),
            ],
          ),
        ),
      ],
    ),
  );
}


// ======================================
// EDIT PROFILE SCREEN
// ======================================

class EditProfileScreen extends StatefulWidget {
  final Map<String, dynamic> userData;

  const EditProfileScreen({
    super.key,
    required this.userData,
  });

  @override
  State<EditProfileScreen> createState() =>
      _EditProfileScreenState();
}

class _EditProfileScreenState extends State<EditProfileScreen> {
  final formKey = GlobalKey<FormState>();

  late final TextEditingController nameController;
  late final TextEditingController universityController;
  late final TextEditingController majorController;
  late final TextEditingController bioController;
  late final TextEditingController skillsController;

  bool isSaving = false;

  @override
  void initState() {
    super.initState();

    final data = widget.userData;

    final user = FirebaseAuth.instance.currentUser;

    nameController = TextEditingController(
      text: data['displayName']?.toString() ??
          user?.email?.split('@').first ??
          '',
    );

    universityController = TextEditingController(
      text: data['university']?.toString() ?? '',
    );

    majorController = TextEditingController(
      text: data['major']?.toString() ?? '',
    );

    bioController = TextEditingController(
      text: data['bio']?.toString() ?? '',
    );

    final skills = data['skills'] is List
        ? List<String>.from(data['skills'])
        : <String>[];

    skillsController = TextEditingController(
      text: skills.join(', '),
    );
  }

  @override
  void dispose() {
    nameController.dispose();
    universityController.dispose();
    majorController.dispose();
    bioController.dispose();
    skillsController.dispose();
    super.dispose();
  }

  Future<void> saveProfile() async {
    if (!formKey.currentState!.validate() || isSaving) return;

    final user = FirebaseAuth.instance.currentUser;

    if (user == null) return;

    setState(() => isSaving = true);

    try {
      final skills = skillsController.text
          .split(',')
          .map((skill) => skill.trim())
          .where((skill) => skill.isNotEmpty)
          .toSet()
          .toList();

      await FirebaseFirestore.instance
          .collection('users')
          .doc(user.uid)
          .update({
        'displayName': nameController.text.trim(),
        'university': universityController.text.trim(),
        'major': majorController.text.trim(),
        'bio': bioController.text.trim(),
        'skills': skills,
        'updatedAt': FieldValue.serverTimestamp(),
      });
      await FirebaseFirestore.instance
    .collection('public_profiles')
    .doc(user.uid)
    .set({
  'uid': user.uid,
  'displayName': nameController.text.trim(),
  'university': universityController.text.trim(),
  'major': majorController.text.trim(),
  'bio': bioController.text.trim(),
  'skills': skills,
  'updatedAt': FieldValue.serverTimestamp(),
}, SetOptions(merge: true));

      await user.updateDisplayName(nameController.text.trim());

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Profile updated successfully!'),
        ),
      );

      Navigator.pop(context);
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Could not update profile: $e'),
          duration: const Duration(seconds: 6),
        ),
      );
    } finally {
      if (mounted) {
        setState(() => isSaving = false);
      }
    }
  }

  InputDecoration fieldDecoration(
    String label,
    IconData icon,
  ) {
    return InputDecoration(
      labelText: label,
      prefixIcon: Icon(icon, color: primaryBlue),
      filled: true,
      fillColor: Colors.white,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(15),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(15),
        borderSide: const BorderSide(
          color: Color(0xFFE4EDF8),
        ),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(15),
        borderSide: const BorderSide(
          color: primaryBlue,
          width: 1.5,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Edit Profile',
          style: TextStyle(
            color: navy,
            fontWeight: FontWeight.w800,
          ),
        ),
      ),
      body: Form(
        key: formKey,
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            const Center(
              child: Icon(
                Icons.account_circle_rounded,
                size: 85,
                color: primaryBlue,
              ),
            ),
            const SizedBox(height: 24),

            TextFormField(
              controller: nameController,
              maxLength: 100,
              decoration: fieldDecoration(
                'Full name',
                Icons.person_outline,
              ),
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return 'Please enter your name.';
                }
                return null;
              },
            ),

            const SizedBox(height: 15),

            TextFormField(
              initialValue:
                  FirebaseAuth.instance.currentUser?.email ?? '',
              readOnly: true,
              decoration: fieldDecoration(
                'Email address',
                Icons.email_outlined,
              ),
            ),

            const SizedBox(height: 15),

            TextFormField(
              controller: universityController,
              maxLength: 150,
              decoration: fieldDecoration(
                'University',
                Icons.school_outlined,
              ),
            ),

            const SizedBox(height: 15),

            TextFormField(
              controller: majorController,
              maxLength: 150,
              decoration: fieldDecoration(
                'Major / Department',
                Icons.menu_book_outlined,
              ),
            ),

            const SizedBox(height: 15),

            TextFormField(
              controller: bioController,
              maxLength: 300,
              maxLines: 4,
              decoration: fieldDecoration(
                'About me',
                Icons.edit_note_rounded,
              ),
            ),

            const SizedBox(height: 15),

            TextFormField(
              controller: skillsController,
              maxLength: 500,
              maxLines: 3,
              decoration: fieldDecoration(
                'My skills',
                Icons.code_rounded,
              ).copyWith(
                hintText: 'Flutter, Python, UI/UX',
                helperText: 'Separate skills with commas.',
              ),
            ),

            const SizedBox(height: 25),

            SizedBox(
              height: 52,
              child: FilledButton(
                onPressed: isSaving ? null : saveProfile,
                style: FilledButton.styleFrom(
                  backgroundColor: primaryBlue,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(15),
                  ),
                ),
                child: isSaving
                    ? const CircularProgressIndicator(
                        color: Colors.white,
                      )
                    : const Text(
                        'Save Changes',
                        style: TextStyle(
                          fontWeight: FontWeight.w800,
                        ),
                      ),
              ),
            ),
          ],
        ),
      ),
    );
  }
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
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 15,
          vertical: 6,
        ),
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
          style: const TextStyle(
            color: navy,
            fontWeight: FontWeight.w700,
          ),
        ),
        subtitle: Text(
          subtitle,
          style: const TextStyle(
            color: mutedText,
            fontSize: 12,
          ),
        ),
        trailing: const Icon(
          Icons.chevron_right_rounded,
          color: mutedText,
        ),
        onTap: onTap ??
            () {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text('$title will be available soon.'),
                ),
              );
            },
      ),
    );
  }
}

class JoinRequestsScreen extends StatelessWidget {
  const JoinRequestsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Join Requests',
          style: TextStyle(
            color: navy,
            fontWeight: FontWeight.w800,
          ),
        ),
      ),
      body: user == null
          ? const Center(
              child: Text('Please sign in to view requests.'),
            )
          : StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
              stream: FirebaseFirestore.instance
                  .collection('join_requests')
                  .where('projectOwnerId', isEqualTo: user.uid)
                  .snapshots(),
              builder: (context, snapshot) {
                if (snapshot.hasError) {
                  return const Center(
                    child: Padding(
                      padding: EdgeInsets.all(24),
                      child: Text(
                        'Could not load requests. Please check Firestore rules.',
                        textAlign: TextAlign.center,
                      ),
                    ),
                  );
                }

                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(
                    child: CircularProgressIndicator(
                      color: primaryBlue,
                    ),
                  );
                }

                final requests = snapshot.data?.docs ?? [];

                if (requests.isEmpty) {
                  return const Center(
                    child: Padding(
                      padding: EdgeInsets.all(24),
                      child: Text(
                        'No join requests for your projects yet.',
                        textAlign: TextAlign.center,
                        style: TextStyle(color: mutedText),
                      ),
                    ),
                  );
                }

                return ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: requests.length,
                  itemBuilder: (context, index) {
                    final doc = requests[index];
                    final data = doc.data();
                    final status = data['status']?.toString() ?? 'pending';

                    return Card(
                      margin: const EdgeInsets.only(bottom: 12),
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              data['projectTitle']?.toString() ??
                                  'Untitled project',
                              style: const TextStyle(
                                fontSize: 17,
                                fontWeight: FontWeight.bold,
                                color: navy,
                              ),
                            ),
                            const SizedBox(height: 8),
                            FutureBuilder<String>(
                              future: getMemberName(
                                data['requesterId']?.toString() ?? '',
                              ),
                              builder: (context, name) => Text(
                                'Applicant: ${name.data ?? '...'}',
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text('Status: $status'),
                            if (status == 'pending') ...[
                              const SizedBox(height: 12),
                              Row(
                                children: [
                                  Expanded(
                                    child: OutlinedButton(
                                      onPressed: () => _updateStatus(
                                        context,
                                        doc.reference,
                                        'rejected',
                                      ),
                                      child: const Text('Reject'),
                                    ),
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: FilledButton(
                                      onPressed: () => _updateStatus(
                                        context,
                                        doc.reference,
                                        'accepted',
                                      ),
                                      child: const Text('Accept'),
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ],
                        ),
                      ),
                    );
                  },
                );
              },
            ),
    );
  }

 

Future<void> _updateStatus(
  BuildContext context,
  DocumentReference<Map<String, dynamic>> requestRef,
  String status,
) async {
  final user = FirebaseAuth.instance.currentUser;

  if (user == null) {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Please sign in first.')),
    );
    return;
  }

  if (status != 'accepted' && status != 'rejected') {
    return;
  }

  try {
    final db = FirebaseFirestore.instance;
    var notifyUserId = '';
    var notifyProjectId = '';
    var projectTitle = '';

    await db.runTransaction((transaction) async {
      // Read the request and validate its current state.
      final requestSnapshot = await transaction.get(requestRef);

      if (!requestSnapshot.exists) {
        throw Exception('This request no longer exists.');
      }

      final requestData = requestSnapshot.data()!;
      final projectId = requestData['projectId']?.toString() ?? '';
      final requesterId = requestData['requesterId']?.toString() ?? '';

      if (requestData['projectOwnerId'] != user.uid) {
        throw Exception('You cannot manage this request.');
      }

      if (requestData['status'] != 'pending') {
        throw Exception('This request has already been processed.');
      }

      if (projectId.isEmpty || requesterId.isEmpty) {
        throw Exception('The request data is incomplete.');
      }

      notifyUserId = requesterId;
      notifyProjectId = projectId;
      projectTitle = requestData['projectTitle']?.toString() ?? '';

      if (requesterId == user.uid) {
        throw Exception('You cannot join your own project.');
      }

      final projectRef = db.collection('projects').doc(projectId);
      final projectSnapshot = await transaction.get(projectRef);

      if (!projectSnapshot.exists) {
        throw Exception('The project could not be found.');
      }

      final projectData = projectSnapshot.data()!;

      if (projectData['ownerId'] != user.uid) {
        throw Exception('You are not the owner of this project.');
      }

      if (status == 'rejected') {
        transaction.update(requestRef, {
          'status': 'rejected',
        });
        return;
      }

      // Initialize the member list with the owner if needed.
      final currentMembers = List<String>.from(
        projectData['memberIds'] ?? <String>[user.uid],
      );

      if (!currentMembers.contains(user.uid)) {
        currentMembers.add(user.uid);
      }

      final maxMembers =
          (projectData['teamSize'] as num?)?.toInt() ?? 4;

      if (currentMembers.contains(requesterId)) {
        transaction.update(requestRef, {
          'status': 'accepted',
        });
        return;
      }

      if (currentMembers.length >= maxMembers) {
        throw Exception('This project team is already full.');
      }

      currentMembers.add(requesterId);

      transaction.update(projectRef, {
        'memberIds': currentMembers,
        'members': currentMembers.length,
        // Someone who returns is no longer a former member.
        'formerMembers': List<String>.from(
          projectData['formerMembers'] ?? <String>[],
        )..remove(requesterId),
      });

      transaction.update(requestRef, {
        'status': 'accepted',
      });
    });

    unawaited(
      sendNotification(
        recipientId: notifyUserId,
        type: 'project',
        sourceId: notifyProjectId,
        title: status == 'accepted'
            ? 'Join request accepted'
            : 'Join request declined',
        body: projectTitle,
      ),
    );

    if (!context.mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          status == 'accepted'
              ? 'Request accepted and member added!'
              : 'Request rejected.',
        ),
      ),
    );
  } catch (e) {
    if (!context.mounted) return;

    final errorMessage = e.toString().replaceFirst('Exception: ', '');

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(errorMessage)),
    );
  }
}}


class MyProjectsScreen extends StatelessWidget {
  const MyProjectsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'My Projects',
          style: TextStyle(
            color: navy,
            fontWeight: FontWeight.w800,
          ),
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
                    child: CircularProgressIndicator(
                      color: primaryBlue,
                    ),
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

                  return ownerId == user.uid ||
                      memberIds.contains(user.uid);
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
                    final description =
                        data['description']?.toString() ?? '';
                    final category =
                        data['category']?.toString() ?? 'Other';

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
                    final isMember = ownerId == user.uid ||
                        memberIds.contains(user.uid);

                    return Card(
                      margin: const EdgeInsets.only(bottom: 14),
                      color: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(20),
                        side: const BorderSide(
                          color: Color(0xFFE4EDF8),
                        ),
                      ),
                      child: InkWell(
                        borderRadius: BorderRadius.circular(20),
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => ProjectDetailsScreen(
                                projectId: project.id,
                              ),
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


// ======================================
// SETTINGS SCREEN
// ======================================

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  Future<void> _sendPasswordReset(BuildContext context) async {
    final user = FirebaseAuth.instance.currentUser;
    final email = user?.email;

    if (email == null || email.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('No email address is linked to this account.'),
        ),
      );
      return;
    }

    try {
      await FirebaseAuth.instance.sendPasswordResetEmail(email: email);

      if (!context.mounted) return;

      showDialog(
        context: context,
        builder: (dialogContext) => AlertDialog(
          icon: const Icon(
            Icons.mark_email_read_outlined,
            color: primaryBlue,
            size: 42,
          ),
          title: const Text('Check your email'),
          content: Text(
            'A password reset link has been sent to $email.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text('OK'),
            ),
          ],
        ),
      );
    } on FirebaseAuthException catch (e) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(e.message ?? 'Could not send password reset email.'),
        ),
      );
    } catch (_) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Something went wrong. Please try again.'),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Settings',
          style: TextStyle(color: navy, fontWeight: FontWeight.w800),
        ),
      ),
      body: user == null
          ? const Center(child: Text('Please sign in first.'))
          : StreamBuilder<DocumentSnapshot<Map<String, dynamic>>>(
              stream: FirebaseFirestore.instance
                  .collection('users')
                  .doc(user.uid)
                  .snapshots(),
              builder: (context, snapshot) {
                if (snapshot.hasError) {
                  return const Center(child: Text('Could not load settings.'));
                }
                if (!snapshot.hasData) {
                  return const Center(
                    child: CircularProgressIndicator(color: primaryBlue),
                  );
                }

                final data = snapshot.data!.data() ?? <String, dynamic>{};

                return ListView(
                  padding: const EdgeInsets.all(20),
                  children: [
                    Container(
                      padding: const EdgeInsets.all(18),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(color: const Color(0xFFE4EDF8)),
                      ),
                      child: Row(
                        children: [
                          Container(
                            width: 58,
                            height: 58,
                            decoration: BoxDecoration(
                              color: lightBlue,
                              borderRadius: BorderRadius.circular(18),
                            ),
                            child: const Icon(
                              Icons.person_rounded,
                              color: primaryBlue,
                              size: 32,
                            ),
                          ),
                          const SizedBox(width: 14),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  data['displayName']?.toString() ?? 'BlendIn User',
                                  style: const TextStyle(
                                    color: navy,
                                    fontSize: 16,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                                const SizedBox(height: 5),
                                Text(
                                  user.email ?? '',
                                  style: const TextStyle(
                                    color: mutedText,
                                    fontSize: 12,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 28),
                    _settingsSectionTitle('ACCOUNT'),
                    _SettingsTile(
                      icon: Icons.lock_outline_rounded,
                      title: 'Change Password',
                      subtitle: 'Receive a password reset link by email',
                      onTap: () => _sendPasswordReset(context),
                    ),
                    _SettingsTile(
                      icon: Icons.email_outlined,
                      title: 'Email Address',
                      subtitle: user.email ?? 'No email available',
                      onTap: () {
                        showDialog(
                          context: context,
                          builder: (dialogContext) => AlertDialog(
                            title: const Text('Email Address'),
                            content: Text(
                              'Your account is registered with:\n\n${user.email ?? "No email available"}',
                            ),
                            actions: [
                              TextButton(
                                onPressed: () => Navigator.pop(dialogContext),
                                child: const Text('Close'),
                              ),
                            ],
                          ),
                        );
                      },
                    ),
                    const SizedBox(height: 25),
                    _settingsSectionTitle('NOTIFICATIONS'),
                    _NotificationSettingTile(
                      icon: Icons.notifications_active_outlined,
                      title: 'Notifications',
                      subtitle: 'Enable or disable app notifications',
                      field: 'notificationsEnabled',
                      initialValue: data['notificationsEnabled'] as bool? ?? true,
                      userId: user.uid,
                    ),
                    _NotificationSettingTile(
                      icon: Icons.groups_outlined,
                      title: 'Project Updates',
                      subtitle: 'Receive updates about your projects',
                      field: 'projectUpdatesEnabled',
                      initialValue: data['projectUpdatesEnabled'] as bool? ?? true,
                      userId: user.uid,
                    ),
                    _NotificationSettingTile(
                      icon: Icons.chat_bubble_outline_rounded,
                      title: 'Message Notifications',
                      subtitle: 'Receive notifications about messages',
                      field: 'messageNotificationsEnabled',
                      initialValue:
                          data['messageNotificationsEnabled'] as bool? ?? true,
                      userId: user.uid,
                    ),
                    const SizedBox(height: 25),
                    _settingsSectionTitle('PRIVACY & SECURITY'),
                    _SettingsTile(
                      icon: Icons.shield_outlined,
                      title: 'Privacy & Security',
                      subtitle: 'Learn how your account information is protected',
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => const _SettingsInfoScreen(
                              title: 'Privacy & Security',
                              icon: Icons.shield_outlined,
                              description:
                                  'BlendIn uses Firebase Authentication to manage your account securely.\n\n'
                                  'Your profile information is stored in Cloud Firestore and access is controlled by database security rules.\n\n'
                                  'Never share your password or account verification links with anyone.',
                            ),
                          ),
                        );
                      },
                    ),
                    const SizedBox(height: 25),
                    _settingsSectionTitle('SUPPORT'),
                    _SettingsTile(
                      icon: Icons.help_outline_rounded,
                      title: 'Help & Support',
                      subtitle: 'Learn more about using BlendIn',
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => const _SettingsInfoScreen(
                              title: 'Help & Support',
                              icon: Icons.help_outline_rounded,
                              description:
                                  'Welcome to BlendIn Help Center!\n\n'
                                  '• Create projects and share your ideas.\n\n'
                                  '• Discover projects and request to join teams.\n\n'
                                  '• Collaborate using Chat, Tasks, Members and Ideas.\n\n'
                                  '• Manage your personal information from your Profile page.',
                            ),
                          ),
                        );
                      },
                    ),
                    _SettingsTile(
                      icon: Icons.info_outline_rounded,
                      title: 'About BlendIn',
                      subtitle: 'App information',
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => const _SettingsInfoScreen(
                              title: 'About BlendIn',
                              icon: Icons.groups_rounded,
                              description:
                                  'BlendIn\n\n'
                                  'Better People. Bigger Ideas.\n\n'
                                  'BlendIn is a student collaboration platform designed to help students discover projects, connect with teammates, share ideas and build meaningful experiences together.\n\n'
                                  'Version 1.0.0',
                            ),
                          ),
                        );
                      },
                    ),
                    const SizedBox(height: 28),
                    Center(
                      child: Text(
                        'Made for students, built for collaboration.',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: mutedText.withValues(alpha: 0.8),
                          fontSize: 11,
                        ),
                      ),
                    ),
                    const SizedBox(height: 15),
                  ],
                );
              },
            ),
    );
  }
}

Widget _settingsSectionTitle(String title) {
  return Padding(
    padding: const EdgeInsets.only(bottom: 12),
    child: Text(
      title,
      style: const TextStyle(
        color: primaryBlue,
        fontSize: 12,
        fontWeight: FontWeight.w800,
        letterSpacing: 1,
      ),
    ),
  );
}

class _SettingsTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  const _SettingsTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(17),
        border: Border.all(color: const Color(0xFFE4EDF8)),
      ),
      child: ListTile(
        onTap: onTap,
        contentPadding: const EdgeInsets.symmetric(horizontal: 15, vertical: 7),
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
          style: const TextStyle(color: mutedText, fontSize: 11),
        ),
        trailing: const Icon(Icons.chevron_right_rounded, color: mutedText),
      ),
    );
  }
}

class _NotificationSettingTile extends StatefulWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final String field;
  final bool initialValue;
  final String userId;

  const _NotificationSettingTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.field,
    required this.initialValue,
    required this.userId,
  });

  @override
  State<_NotificationSettingTile> createState() =>
      _NotificationSettingTileState();
}

class _NotificationSettingTileState
    extends State<_NotificationSettingTile> {
  bool? pendingValue;
  bool isSaving = false;

  @override
  void didUpdateWidget(covariant _NotificationSettingTile oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.initialValue != widget.initialValue && !isSaving) {
      pendingValue = null;
    }
  }

  Future<void> updateSetting(bool value) async {
    if (isSaving) return;

    setState(() {
      isSaving = true;
      pendingValue = value;
    });

    try {
      await FirebaseFirestore.instance
          .collection('users')
          .doc(widget.userId)
          .update({
        widget.field: value,
        'updatedAt': FieldValue.serverTimestamp(),
      });
      if (!mounted) return;
      setState(() => pendingValue = null);
    } catch (e) {
      if (!mounted) return;
      setState(() => pendingValue = null);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Could not save setting: $e')),
      );
    } finally {
      if (mounted) setState(() => isSaving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final value = pendingValue ?? widget.initialValue;

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(17),
        border: Border.all(color: const Color(0xFFE4EDF8)),
      ),
      child: SwitchListTile(
        secondary: Container(
          width: 43,
          height: 43,
          decoration: BoxDecoration(
            color: lightBlue,
            borderRadius: BorderRadius.circular(13),
          ),
          child: Icon(widget.icon, color: primaryBlue),
        ),
        title: Text(
          widget.title,
          style: const TextStyle(color: navy, fontWeight: FontWeight.w700),
        ),
        subtitle: Text(
          widget.subtitle,
          style: const TextStyle(color: mutedText, fontSize: 11),
        ),
        value: value,
        activeThumbColor: primaryBlue,
        onChanged: isSaving ? null : updateSetting,
      ),
    );
  }
}

class _SettingsInfoScreen extends StatelessWidget {
  final String title;
  final IconData icon;
  final String description;

  const _SettingsInfoScreen({
    required this.title,
    required this.icon,
    required this.description,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          title,
          style: const TextStyle(color: navy, fontWeight: FontWeight.w800),
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.all(22),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 90,
                height: 90,
                decoration: BoxDecoration(
                  color: lightBlue,
                  borderRadius: BorderRadius.circular(28),
                ),
                child: Icon(icon, color: primaryBlue, size: 45),
              ),
            ),
            const SizedBox(height: 28),
            Text(
              title,
              style: const TextStyle(
                color: navy,
                fontSize: 23,
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 16),
            Text(
              description,
              style: const TextStyle(
                color: mutedText,
                fontSize: 15,
                height: 1.8,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
