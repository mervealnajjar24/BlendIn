// ÜYE İSİMLERİ SERVİSİ
// İsimleri public_profiles'tan okur, e-postaya erişmez.
// Bir kez okunan isim bellekte tutulur (cache).
// عربي: بيجيب أسماء الأعضاء.
import 'package:cloud_firestore/cloud_firestore.dart';

const _fallbackName = 'Team member';

final Map<String, Future<String>> _names = {};

/// Another user's display name, read from their public profile.
///
/// The private 'users' document holds the email, so only its owner can read
/// it. Each name is loaded once and reused until the app restarts.
Future<String> getMemberName(String uid) {
  if (uid.isEmpty) return Future.value(_fallbackName);

  return _names.putIfAbsent(uid, () => _loadName(uid));
}

Future<String> _loadName(String uid) async {
  try {
    final doc = await FirebaseFirestore.instance
        .collection('public_profiles')
        .doc(uid)
        .get();
    final name = doc.data()?['displayName']?.toString().trim() ?? '';

    if (name.isNotEmpty) return name;
  } catch (_) {
    // Use the fallback name below.
  }

  // Forget the failed attempt, so the next one tries again.
  _names.remove(uid);
  return _fallbackName;
}
