// MESAJLAR SAYFASI
// Özel sohbetlerin listesini gösterir.
// عربي: قائمة المحادثات الخاصة.
// Messages tab: the list of private conversations.
import 'package:blendin/screens/messages/people_screen.dart';
import 'package:blendin/screens/messages/private_chat_screen.dart';
import 'package:blendin/theme/app_colors.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

class MessagesScreen extends StatefulWidget {
  const MessagesScreen({super.key});

  @override
  State<MessagesScreen> createState() => _MessagesScreenState();
}

class _MessagesScreenState extends State<MessagesScreen> {
  final TextEditingController searchController = TextEditingController();

  // Sohbetleri canlı dinleyen veri akışı (stream).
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

  // Her sohbet için karşı tarafın profilini ve son mesajı yükler.
  Future<List<Map<String, dynamic>>> loadConversations(
    List<QueryDocumentSnapshot<Map<String, dynamic>>> docs,
    String currentUid,
  ) async {
    final conversations = <Map<String, dynamic>>[];

    for (final doc in docs) {
      final chatData = doc.data();

      final participants = List<String>.from(chatData['participants'] ?? []);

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

    // Sohbetleri sıralar: en son mesaj gelen en üstte.
    conversations.sort((a, b) {
      final aTime = a['updatedAt'];
      final bTime = b['updatedAt'];

      final aMillis = aTime is Timestamp ? aTime.millisecondsSinceEpoch : 0;
      final bMillis = bTime is Timestamp ? bTime.millisecondsSinceEpoch : 0;

      return bMillis.compareTo(aMillis);
    });

    return conversations;
  }

  // MESAJ SAATİ: bugünse saat (5:30 PM), eskiyse tarih gösterir.
  // عربي: هون شكل الساعة.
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
        builder: (_) => PrivateChatScreen(otherProfile: profile),
      ),
    );
  }

  void openPeopleScreen() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const PeopleScreen()),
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
                hintStyle: TextStyle(color: mutedText, fontSize: 14),
                prefixIcon: Icon(Icons.search_rounded, color: primaryBlue),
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
                    style: const TextStyle(color: Colors.red, fontSize: 12),
                  ),
                );
              }

              if (snapshot.connectionState == ConnectionState.waiting) {
                return const Padding(
                  padding: EdgeInsets.all(30),
                  child: Center(
                    child: CircularProgressIndicator(color: primaryBlue),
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
                    border: Border.all(color: const Color(0xFFE4EDF8)),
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
                        child: CircularProgressIndicator(color: primaryBlue),
                      ),
                    );
                  }

                  if (conversationsSnapshot.hasError) {
                    return const Text(
                      'Could not load user profiles.',
                      style: TextStyle(color: mutedText),
                    );
                  }

                  final conversations = conversationsSnapshot.data ?? [];

                  final searchText = searchController.text.trim().toLowerCase();

                  final filteredConversations = conversations.where((
                    conversation,
                  ) {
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

                      final time = formatMessageTime(profile['updatedAt']);

                      return Container(
                        margin: const EdgeInsets.only(bottom: 10),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(18),
                          border: Border.all(color: const Color(0xFFE4EDF8)),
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
                              name.isNotEmpty ? name[0].toUpperCase() : 'S',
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
                border: Border.all(color: const Color(0xFFE4EDF8)),
              ),
              child: const Row(
                children: [
                  Icon(Icons.people_alt_outlined, color: primaryBlue, size: 35),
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
