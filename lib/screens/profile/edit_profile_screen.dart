// PROFİL DÜZENLEME SAYFASI
// İsim, üniversite, bölüm ve beceriler buradan değiştirilir.
// عربي: تعديل البروفايل.
// The form for changing the profile, saved privately and publicly.
import 'package:blendin/theme/app_colors.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

class EditProfileScreen extends StatefulWidget {
  final Map<String, dynamic> userData;

  const EditProfileScreen({super.key, required this.userData});

  @override
  State<EditProfileScreen> createState() => _EditProfileScreenState();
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
      text:
          data['displayName']?.toString() ??
          user?.email?.split('@').first ??
          '',
    );

    universityController = TextEditingController(
      text: data['university']?.toString() ?? '',
    );

    majorController = TextEditingController(
      text: data['major']?.toString() ?? '',
    );

    bioController = TextEditingController(text: data['bio']?.toString() ?? '');

    final skills = data['skills'] is List
        ? List<String>.from(data['skills'])
        : <String>[];

    skillsController = TextEditingController(text: skills.join(', '));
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

  // PROFİLİ KAYDETME: iki yere yazılır.
  // users: özel bilgiler. public_profiles: herkesin gördüğü bilgiler.
  // عربي: بينحفظ بمكانين لحماية الإيميل.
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
        const SnackBar(content: Text('Profile updated successfully!')),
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

  InputDecoration fieldDecoration(String label, IconData icon) {
    return InputDecoration(
      labelText: label,
      prefixIcon: Icon(icon, color: primaryBlue),
      filled: true,
      fillColor: Colors.white,
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(15)),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(15),
        borderSide: const BorderSide(color: Color(0xFFE4EDF8)),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(15),
        borderSide: const BorderSide(color: primaryBlue, width: 1.5),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Edit Profile',
          style: TextStyle(color: navy, fontWeight: FontWeight.w800),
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
              decoration: fieldDecoration('Full name', Icons.person_outline),
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return 'Please enter your name.';
                }
                return null;
              },
            ),

            const SizedBox(height: 15),

            TextFormField(
              initialValue: FirebaseAuth.instance.currentUser?.email ?? '',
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
              decoration: fieldDecoration('University', Icons.school_outlined),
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
              decoration: fieldDecoration('About me', Icons.edit_note_rounded),
            ),

            const SizedBox(height: 15),

            TextFormField(
              controller: skillsController,
              maxLength: 500,
              maxLines: 3,
              decoration: fieldDecoration('My skills', Icons.code_rounded)
                  .copyWith(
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
                    ? const CircularProgressIndicator(color: Colors.white)
                    : const Text(
                        'Save Changes',
                        style: TextStyle(fontWeight: FontWeight.w800),
                      ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
