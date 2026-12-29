// AYARLAR SAYFASI
// Şifre yenileme, bildirim tercihleri ve uygulama bilgileri.
// عربي: الإعدادات.
// Settings: password reset, notification switches and app information.
import 'package:blendin/theme/app_colors.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  // ŞİFRE YENİLEME: kullanıcının e-postasına bağlantı gönderir.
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
          content: Text('A password reset link has been sent to $email.'),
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
                                  data['displayName']?.toString() ??
                                      'BlendIn User',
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
                      initialValue:
                          data['notificationsEnabled'] as bool? ?? true,
                      userId: user.uid,
                    ),
                    _NotificationSettingTile(
                      icon: Icons.groups_outlined,
                      title: 'Project Updates',
                      subtitle: 'Receive updates about your projects',
                      field: 'projectUpdatesEnabled',
                      initialValue:
                          data['projectUpdatesEnabled'] as bool? ?? true,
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
                      subtitle:
                          'Learn how your account information is protected',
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

class _NotificationSettingTileState extends State<_NotificationSettingTile> {
  bool? pendingValue;
  bool isSaving = false;

  @override
  void didUpdateWidget(covariant _NotificationSettingTile oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.initialValue != widget.initialValue && !isSaving) {
      pendingValue = null;
    }
  }

  // BİLDİRİM TERCİHİ: açma/kapama seçimini Firestore'a kaydeder.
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
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Could not save setting: $e')));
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
