// ÜYELER BÖLÜMÜ
// Şimdiki ve eski üyeler.
// عربي: أعضاء الفريق.
// Workspace > Members: the current and former members, removing and leaving.
import 'package:blendin/services/member_names.dart';
import 'package:blendin/theme/app_colors.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

class TeamMembersSection extends StatefulWidget {
  final String projectId;

  const TeamMembersSection({super.key, required this.projectId});

  @override
  State<TeamMembersSection> createState() => _TeamMembersSectionState();
}

class _TeamMembersSectionState extends State<TeamMembersSection> {
  bool isProcessing = false;

  // ÜYE ÇIKARMA / EKİPTEN AYRILMA: önce onay sorulur.
  // Lider çıkarabilir, üye sadece kendisi ayrılabilir.
  Future<void> changeMembership({
    required String memberId,
    required bool isLeader,
  }) async {
    if (isProcessing) return;

    final currentUser = FirebaseAuth.instance.currentUser;
    if (currentUser == null) return;

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(isLeader ? 'Remove member?' : 'Leave team?'),
        content: Text(
          isLeader
              ? 'Are you sure you want to remove this member from the team?'
              : 'Are you sure you want to leave this project team?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: Text(
              isLeader ? 'Remove' : 'Leave',
              style: const TextStyle(color: Colors.red),
            ),
          ),
        ],
      ),
    );

    if (confirmed != true || !mounted) return;

    setState(() => isProcessing = true);

    try {
      final projectRef = FirebaseFirestore.instance
          .collection('projects')
          .doc(widget.projectId);

      // Üye listesi transaction ile güvenli şekilde güncellenir.
      await FirebaseFirestore.instance.runTransaction((transaction) async {
        final projectSnapshot = await transaction.get(projectRef);

        if (!projectSnapshot.exists) {
          throw Exception('Project not found.');
        }

        final project = projectSnapshot.data()!;

        final ownerId = project['ownerId']?.toString() ?? '';

        final rawMemberIds = project['memberIds'];
        final memberIds = rawMemberIds is List
            ? rawMemberIds.map((id) => id.toString()).toList()
            : <String>[];

        final rawFormerMembers = project['formerMembers'];
        final formerMembers = rawFormerMembers is List
            ? rawFormerMembers.map((id) => id.toString()).toList()
            : <String>[];

        if (memberId == ownerId) {
          throw Exception('The team leader cannot be removed.');
        }

        if (!memberIds.contains(memberId)) {
          throw Exception('This user is not a current team member.');
        }

        if (isLeader && currentUser.uid != ownerId) {
          throw Exception('Only the team leader can remove members.');
        }

        if (!isLeader && currentUser.uid != memberId) {
          throw Exception('You can only leave the team yourself.');
        }

        memberIds.remove(memberId);

        if (!formerMembers.contains(memberId)) {
          formerMembers.add(memberId);
        }

        transaction.update(projectRef, {
          'memberIds': memberIds,
          'members': memberIds.length,
          'formerMembers': formerMembers,
        });
      });

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            isLeader
                ? 'Member removed successfully.'
                : 'You have left the team.',
          ),
        ),
      );
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Could not update team: $e'),
          duration: const Duration(seconds: 6),
        ),
      );
    } finally {
      if (mounted) {
        setState(() => isProcessing = false);
      }
    }
  }

  // Bir üyenin kartı: isim ve rol.
  Widget buildMemberCard({
    required String uid,
    required String ownerId,
    required bool isFormer,
    required bool isLeader,
    required bool isCurrentUser,
  }) {
    return FutureBuilder<String>(
      future: getMemberName(uid),
      builder: (context, memberSnapshot) {
        if (memberSnapshot.connectionState == ConnectionState.waiting) {
          return const Card(
            child: ListTile(
              title: Text('Loading member...'),
              leading: CircleAvatar(
                child: CircularProgressIndicator(strokeWidth: 2),
              ),
            ),
          );
        }

        final name = memberSnapshot.data ?? 'Team member';

        final initial = name.isNotEmpty
            ? name.substring(0, 1).toUpperCase()
            : '?';

        final cardColor = isFormer ? const Color(0xFFF0F1F3) : Colors.white;
        final textColor = isFormer ? Colors.grey : navy;

        return Card(
          color: cardColor,
          elevation: 0,
          margin: const EdgeInsets.only(bottom: 10),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
            side: BorderSide(
              color: isFormer
                  ? const Color(0xFFD5D8DC)
                  : const Color(0xFFE4EDF8),
            ),
          ),
          child: ListTile(
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 14,
              vertical: 8,
            ),
            leading: CircleAvatar(
              radius: 24,
              backgroundColor: isFormer
                  ? const Color(0xFFE0E0E0)
                  : const Color(0xFFDCEEFF),
              child: Text(
                initial,
                style: TextStyle(
                  color: isFormer ? Colors.grey : primaryBlue,
                  fontWeight: FontWeight.w800,
                  fontSize: 18,
                ),
              ),
            ),
            title: Text(
              name,
              style: TextStyle(color: textColor, fontWeight: FontWeight.w700),
            ),
            subtitle: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 6),
                Text(
                  isFormer
                      ? 'Former Member'
                      : isLeader
                      ? 'Team Leader'
                      : 'Team Member',
                  style: TextStyle(
                    color: isFormer
                        ? Colors.grey
                        : isLeader
                        ? primaryBlue
                        : mutedText,
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
            trailing: isFormer
                ? const Icon(Icons.person_off_outlined, color: Colors.grey)
                : isLeader
                ? const Icon(Icons.verified_rounded, color: primaryBlue)
                : isCurrentUser
                ? null
                : FirebaseAuth.instance.currentUser?.uid == ownerId
                ? IconButton(
                    tooltip: 'Remove member',
                    icon: const Icon(
                      Icons.person_remove_outlined,
                      color: Colors.red,
                    ),
                    onPressed: isProcessing
                        ? null
                        : () => changeMembership(memberId: uid, isLeader: true),
                  )
                : null,
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final currentUserId = FirebaseAuth.instance.currentUser?.uid ?? '';

    return StreamBuilder<DocumentSnapshot<Map<String, dynamic>>>(
      stream: FirebaseFirestore.instance
          .collection('projects')
          .doc(widget.projectId)
          .snapshots(),
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return const Center(child: Text('Could not load team members.'));
        }

        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(
            child: CircularProgressIndicator(color: primaryBlue),
          );
        }

        if (!snapshot.hasData || !snapshot.data!.exists) {
          return const Center(child: Text('Project not found.'));
        }

        final project = snapshot.data!.data() ?? {};

        final ownerId = project['ownerId']?.toString() ?? '';

        final rawIds = project['memberIds'];
        final memberIds = rawIds is List
            ? rawIds.map((id) => id.toString()).toSet().toList()
            : <String>[];

        if (ownerId.isNotEmpty && !memberIds.contains(ownerId)) {
          memberIds.insert(0, ownerId);
        }

        final rawFormerMembers = project['formerMembers'];
        final formerMembers = rawFormerMembers is List
            ? rawFormerMembers
                  .map((id) => id.toString())
                  .where((id) => !memberIds.contains(id))
                  .toSet()
                  .toList()
            : <String>[];

        final teamSize = project['teamSize'] ?? memberIds.length;
        final isLeader = currentUserId == ownerId;
        final isCurrentMember = memberIds.contains(currentUserId);

        return ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: const Color(0xFFE4EDF8)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Team Members',
                    style: TextStyle(
                      color: navy,
                      fontSize: 20,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    '${memberIds.length}/$teamSize members',
                    style: const TextStyle(color: mutedText),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 12),

            ...memberIds.map((uid) {
              return buildMemberCard(
                uid: uid,
                ownerId: ownerId,
                isFormer: false,
                isLeader: uid == ownerId,
                isCurrentUser: uid == currentUserId,
              );
            }),

            if (isCurrentMember && !isLeader) ...[
              const SizedBox(height: 8),
              OutlinedButton.icon(
                onPressed: isProcessing
                    ? null
                    : () => changeMembership(
                        memberId: currentUserId,
                        isLeader: false,
                      ),
                icon: const Icon(Icons.logout, color: Colors.red),
                label: const Text(
                  'Leave Team',
                  style: TextStyle(color: Colors.red),
                ),
                style: OutlinedButton.styleFrom(
                  side: const BorderSide(color: Colors.red),
                  padding: const EdgeInsets.symmetric(vertical: 14),
                ),
              ),
            ],

            if (formerMembers.isNotEmpty) ...[
              const SizedBox(height: 22),
              const Text(
                'Former Members',
                style: TextStyle(
                  color: Colors.grey,
                  fontSize: 17,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 10),
              ...formerMembers.map((uid) {
                return buildMemberCard(
                  uid: uid,
                  ownerId: ownerId,
                  isFormer: true,
                  isLeader: false,
                  isCurrentUser: false,
                );
              }),
            ],

            if (isProcessing) ...[
              const SizedBox(height: 12),
              const Center(
                child: CircularProgressIndicator(color: primaryBlue),
              ),
            ],
          ],
        );
      },
    );
  }
}
