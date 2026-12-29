// SKILL MATCH ALGORİTMASI
// Öğrencinin becerilerini projenin istediği becerilerle karşılaştırır.
// عربي: خوارزمية توافق المهارات.

/// How well a student's skills cover the skills a project asks for.
class SkillMatch {
  final List<String> matched;
  final List<String> missing;

  const SkillMatch({required this.matched, required this.missing});

  // FORMÜL: yüzde = eşleşen / istenen x 100. Örnek: 2 / 3 = %67
  /// Required skills that the student has, as a percentage of all of them.
  int get percent {
    final total = matched.length + missing.length;

    return total == 0 ? 0 : (matched.length / total * 100).round();
  }
}

// KARŞILAŞTIRMA: beceriler Set içinde aranır, toplam O(n + m).
// عربي: الـ Set بيخلي البحث سريع.

/// Splits [needed] into the skills that are in [mine] and those that are not.
///
/// Upper and lower case, spaces and the characters . - _ / are ignored, so
/// "Node.js" matches "nodejs". "C#" and "C++" stay different.
SkillMatch matchSkills({
  required List<String> mine,
  required List<String> needed,
}) {
  final owned = mine.map(_normalize).toSet();
  final seen = <String>{};
  final matched = <String>[];
  final missing = <String>[];

  for (final skill in needed) {
    final key = _normalize(skill);

    // Skip empty entries and a skill that is listed twice.
    if (key.isEmpty || !seen.add(key)) continue;

    (owned.contains(key) ? matched : missing).add(skill);
  }

  return SkillMatch(matched: matched, missing: missing);
}

// Yazım farklarını giderir: "Node.js" ile "nodejs" aynı olur.
// عربي: بيوحّد شكل الكتابة.
String _normalize(String skill) {
  return skill.toLowerCase().replaceAll(RegExp(r'[\s._/-]+'), '');
}
