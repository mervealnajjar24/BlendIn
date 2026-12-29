// KATILMA İSTEKLERİ SAYFASI
// Proje sahibi istekleri kabul eder veya reddeder.
// عربي: طلبات الانضمام.
// The project owner accepts or rejects join requests here. Accepting runs in
// a Firestore transaction, so a team can never exceed its size.
import 'dart:async';

import 'package:blendin/services/member_names.dart';
import 'package:blendin/services/notification_service.dart';
import 'package:blendin/theme/app_colors.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

class JoinRequestsScreen extends StatelessWidget {
  const JoinRequestsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Join Requests',
          style: TextStyle(color: navy, fontWeight: FontWeight.w800),
        ),
      ),
      body: user == null
          ? const Center(child: Text('Please sign in to view requests.'))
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
                    child: CircularProgressIndicator(color: primaryBlue),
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
                              builder: (context, name) =>
                                  Text('Applicant: ${name.data ?? '...'}'),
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

  // KABUL / RET İŞLEMİ
  // عربي: قبول أو رفض الطلب.
  Future<void> _updateStatus(
    BuildContext context,
    DocumentReference<Map<String, dynamic>> requestRef,
    String status,
  ) async {
    final user = FirebaseAuth.instance.currentUser;

    if (user == null) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Please sign in first.')));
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

      // TRANSACTION: okuma ve yazma tek işlem olarak yapılır.
      // İki istek aynı anda kabul edilse bile ekip sınırı aşılmaz.
      // عربي: بتمنع الفريق يتجاوز حجمه.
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
          transaction.update(requestRef, {'status': 'rejected'});
          return;
        }

        // Initialize the member list with the owner if needed.
        final currentMembers = List<String>.from(
          projectData['memberIds'] ?? <String>[user.uid],
        );

        if (!currentMembers.contains(user.uid)) {
          currentMembers.add(user.uid);
        }

        final maxMembers = (projectData['teamSize'] as num?)?.toInt() ?? 4;

        if (currentMembers.contains(requesterId)) {
          transaction.update(requestRef, {'status': 'accepted'});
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

        transaction.update(requestRef, {'status': 'accepted'});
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

      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(errorMessage)));
    }
  }
}
