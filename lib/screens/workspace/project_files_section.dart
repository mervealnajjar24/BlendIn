// DOSYALAR BÖLÜMÜ
// Ekibin OneDrive klasörünün bağlantısı. Dosyalar uygulamada saklanmaz.
// عربي: رابط ملفات الفريق.
// Workspace > Files: the link to the team's OneDrive folder.
import 'package:blendin/theme/app_colors.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

class ProjectFilesSection extends StatelessWidget {
  final String projectId;

  const ProjectFilesSection({super.key, required this.projectId});

  // Bağlantı gerçekten OneDrive mı diye kontrol eder.
  // University OneDrive accounts share links on *.sharepoint.com.
  static bool _isOneDriveLink(Uri? uri) {
    return uri != null &&
        uri.scheme == 'https' &&
        (uri.host == '1drv.ms' ||
            uri.host == 'onedrive.live.com' ||
            uri.host.endsWith('.sharepoint.com'));
  }

  // BAĞLANTI EKLEME / DEĞİŞTİRME: sadece proje sahibi yapabilir.
  Future<void> _editFolderLink(BuildContext context, String currentUrl) async {
    final formKey = GlobalKey<FormState>();
    var link = currentUrl;

    final newUrl = await showDialog<String>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('OneDrive folder link'),
        content: Form(
          key: formKey,
          child: TextFormField(
            initialValue: currentUrl,
            keyboardType: TextInputType.url,
            decoration: const InputDecoration(hintText: 'https://1drv.ms/...'),
            onChanged: (value) => link = value,
            validator: (value) =>
                _isOneDriveLink(Uri.tryParse(value?.trim() ?? ''))
                ? null
                : 'Enter a valid OneDrive link.',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              if (formKey.currentState!.validate()) {
                Navigator.pop(dialogContext, link.trim());
              }
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );

    if (newUrl == null) return;

    try {
      await FirebaseFirestore.instance
          .collection('projects')
          .doc(projectId)
          .update({'filesFolderUrl': newUrl});
    } catch (e) {
      if (!context.mounted) return;

      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Could not save link: $e')));
    }
  }

  // Klasörü telefonun tarayıcısında veya OneDrive uygulamasında açar.
  Future<void> _openFolder(BuildContext context, String folderUrl) async {
    final uri = Uri.tryParse(folderUrl);

    if (uri == null || !_isOneDriveLink(uri)) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Invalid OneDrive folder link.')),
      );
      return;
    }

    try {
      final opened = await launchUrl(uri, mode: LaunchMode.externalApplication);

      if (!opened && context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Could not open OneDrive folder.')),
        );
      }
    } catch (e) {
      if (!context.mounted) return;

      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Error opening folder: $e')));
    }
  }

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<DocumentSnapshot<Map<String, dynamic>>>(
      stream: FirebaseFirestore.instance
          .collection('projects')
          .doc(projectId)
          .snapshots(),
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return const Center(child: Text('Could not load project files.'));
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

        final folderUrl = project['filesFolderUrl']?.toString().trim() ?? '';

        final isOwner =
            project['ownerId'] != null &&
            project['ownerId'] == FirebaseAuth.instance.currentUser?.uid;

        if (folderUrl.isEmpty) {
          return Center(
            child: Padding(
              padding: const EdgeInsets.all(28),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(
                    Icons.folder_open_outlined,
                    size: 58,
                    color: primaryBlue,
                  ),
                  const SizedBox(height: 16),
                  const Text(
                    'No Project Folder Yet',
                    style: TextStyle(
                      color: navy,
                      fontSize: 21,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'The OneDrive folder has not been '
                    'connected to this project yet.',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: mutedText, height: 1.5),
                  ),
                  if (isOwner) ...[
                    const SizedBox(height: 18),
                    FilledButton.icon(
                      onPressed: () => _editFolderLink(context, ''),
                      icon: const Icon(Icons.add_link_rounded),
                      label: const Text('Add folder link'),
                      style: FilledButton.styleFrom(
                        backgroundColor: primaryBlue,
                      ),
                    ),
                  ],
                ],
              ),
            ),
          );
        }

        return Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(22),
                border: Border.all(color: const Color(0xFFE4EDF8)),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(
                    Icons.cloud_done_outlined,
                    size: 62,
                    color: primaryBlue,
                  ),
                  const SizedBox(height: 16),
                  const Text(
                    'Project Files',
                    style: TextStyle(
                      color: navy,
                      fontSize: 22,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'Your team files are stored in '
                    'the shared OneDrive folder.',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: mutedText, height: 1.5),
                  ),
                  const SizedBox(height: 22),
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton.icon(
                      onPressed: () => _openFolder(context, folderUrl),
                      icon: const Icon(Icons.folder_open),
                      label: const Text('Open Project Folder'),
                      style: FilledButton.styleFrom(
                        backgroundColor: primaryBlue,
                        padding: const EdgeInsets.symmetric(vertical: 16),
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  const Text(
                    'Upload, view and download files '
                    'through OneDrive.',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: mutedText, fontSize: 12),
                  ),
                  if (isOwner)
                    TextButton(
                      onPressed: () => _editFolderLink(context, folderUrl),
                      child: const Text('Change link'),
                    ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
