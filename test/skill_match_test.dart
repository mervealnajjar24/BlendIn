import 'package:blendin/services/skill_match.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('two of three required skills give 67 percent', () {
    final match = matchSkills(
      mine: ['flutter', 'Firebase', 'Java'],
      needed: ['Flutter', 'Firebase', 'UI/UX'],
    );

    expect(match.percent, 67);
    expect(match.matched, ['Flutter', 'Firebase']);
    expect(match.missing, ['UI/UX']);
  });

  test('ignores case and separators but keeps C# and C++ apart', () {
    expect(matchSkills(mine: ['nodejs'], needed: ['Node.js']).percent, 100);
    expect(matchSkills(mine: ['C#'], needed: ['C++']).percent, 0);
  });

  test('a skill listed twice counts once', () {
    final match = matchSkills(mine: ['Dart'], needed: ['Dart', 'dart', '']);

    expect(match.percent, 100);
  });

  test('no required skills gives 0 percent', () {
    expect(matchSkills(mine: ['Dart'], needed: []).percent, 0);
  });
}
