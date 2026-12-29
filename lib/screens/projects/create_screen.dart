// PROJE OLUŞTURMA SAYFASI
// Yeni proje formu.
// عربي: إنشاء مشروع جديد.
// Create tab: the form that adds a new project to Firestore.
import 'package:blendin/theme/app_colors.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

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

  // PROJEYİ KAYDETME: form kontrol edilir, proje Firestore'daki projects koleksiyonuna eklenir.
  // İlk üye, projeyi oluşturan kişidir.
  Future<void> createProject() async {
    if (!formKey.currentState!.validate()) return;

    final user = FirebaseAuth.instance.currentUser;

    if (user == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please sign in to create a project.')),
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
        const SnackBar(content: Text('Project created successfully!')),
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

      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Failed to create project: $e')));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Create a Project',
          style: TextStyle(color: navy, fontWeight: FontWeight.w800),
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
              style: TextStyle(color: mutedText, height: 1.5),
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
                return DropdownMenuItem(value: item, child: Text(item));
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
    hintStyle: const TextStyle(color: mutedText, fontSize: 13),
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
      borderSide: const BorderSide(color: primaryBlue, width: 1.5),
    ),
  );
}
