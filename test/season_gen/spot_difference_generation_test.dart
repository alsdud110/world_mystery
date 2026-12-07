import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

import '../../tool/season_gen/content_hash.dart';
import '../../tool/season_gen/dart_literal.dart';
import '../../tool/season_gen/generate_case.dart';
import '../../tool/season_gen/json_schema_lite.dart';
import '../../tool/season_gen/plan_files.dart';
import '../../tool/season_gen/plan_models.dart';
import '../../tool/season_gen/play_check.dart';

/// `spot_difference` made by the generator from a plan (`play.compare`,
/// table `compares`, `CompareScene`): the game's engine since Paris Case 02,
/// planned by Tokyo. Tried on the sandbox's Case 02 with its third mission
/// played on Paris's own two pictures (one size, measured): the plan read
/// and written back, a broken one refused, the scene written as the game
/// reads it.
void main() {
  const plans = 'test/sandbox/plans/s88_timeline';
  const casePath = '$plans/cases/s88_ep02/case.plan.json';
  const street = 'assets/seasons/season_02_paris/cases/case_02/montmartre_street_real.webp';
  const painting = 'assets/seasons/season_02_paris/cases/case_02/montmartre_street_painted.webp';
  final season = PlanFiles.loadSeasonPlan('$plans/season.plan.json');
  final (width, height) = PlayCheck.imageSize(File(street))!;
  String hashOf(String file) => ContentHash.ofBytes(File(file).readAsBytesSync());

  /// The sandbox's case, its third mission the two Paris pictures compared.
  Map<String, dynamic> raw() {
    final plan = jsonDecode(File(casePath).readAsStringSync()) as Map<String, dynamic>;
    final m = (plan['missions'] as List)[2] as Map<String, dynamic>;
    final puzzle = m['puzzle'] as Map<String, dynamic>;
    puzzle
      ..['paletteId'] = 'spot_difference'
      ..['engineTable'] = 'compares'
      ..['missionType'] = 'spotDifferences'
      ..['answerSpec'] = {
        'answer': 'clock,window,lamp',
        'options': [
          {'id': 'clock', 'label': 'A clock is above the door'},
          {'id': 'window', 'label': 'A window is missing'},
          {'id': 'lamp', 'label': 'The lamp is bright'},
        ],
      };
    final play = m['play'] as Map<String, dynamic>;
    play
      ..remove('traces')
      ..['compare'] = {
        'before': {'file': street, 'measuredOn': hashOf(street)},
        'after': {'file': painting, 'measuredOn': hashOf(painting)},
        'pixels': {'width': width, 'height': height},
        'beforeLabel': 'THE STREET',
        'afterLabel': 'THE PAINTING',
        'task': 'Find the three changes.',
        'missLine': 'The same on both. Look again.',
        'changes': [
          {'optionId': 'clock', 'area': [648, 305, 745, 420], 'found': 'A small clock. The street has none.', 'checklist': 'Look above the red door.'},
          {'optionId': 'window', 'area': [745, 90, 895, 340], 'found': 'The window is missing.', 'checklist': 'Find the missing window.', 'label': 'The upstairs window'},
          {'optionId': 'lamp', 'area': [395, 135, 550, 330], 'found': 'The lamp is bright here.', 'checklist': 'Check the lamp.'},
        ],
      };
    return plan;
  }

  Map<String, dynamic> mission(Map<String, dynamic> plan) => (plan['missions'] as List)[2] as Map<String, dynamic>;
  Map<String, dynamic> compare(Map<String, dynamic> plan) => mission(plan)['play']['compare'] as Map<String, dynamic>;

  /// The blocking codes [PlayCheck] finds once [change] is made.
  Set<String> codesAfter(void Function(Map<String, dynamic> plan) change) {
    final plan = raw();
    change(plan);
    return {for (final x in PlayCheck.casePlan(CasePlan.fromJson(plan), season)) if (x.blocking) x.code};
  }

  test('the plan as written: read, written back the same, in the schema, nothing to refuse', () {
    final plan = CasePlan.fromJson(raw());
    expect(plan.missions[2].play!.compare!.toJson(), compare(raw()));
    expect(SchemaSet.load('tool/season_gen/schema').validate(raw(), 'case_plan.schema.json'), isEmpty);
    expect([for (final x in PlayCheck.casePlan(plan, season)) if (x.blocking) '$x'], isEmpty);
    expect(PlayCheck.puzzlePictureFiles(plan.missions[2]), [('.play.compare.before.file', street), ('.play.compare.after.file', painting)]);
  });

  test('a broken plan is refused', () {
    expect(codesAfter((p) => (compare(p)['changes'] as List).removeLast()), contains('scene_answer_mismatch'));
    expect(codesAfter((p) => (compare(p)['changes'] as List).insert(0, (compare(p)['changes'] as List).removeLast())), contains('scene_answer_mismatch'));
    expect(codesAfter((p) => mission(p)['puzzle']['answerSpec']['answer'] = 'clock,window'), contains('scene_answer_mismatch'));
    expect(codesAfter((p) => compare(p)['changes'][0]['area'] = [648, 305, 668, 420]), contains('scene_area_invalid'));
    expect(codesAfter((p) => compare(p)['changes'][0]['area'] = [648, 305, 5000, 420]), contains('scene_area_invalid'));
    expect(codesAfter((p) => compare(p)['changes'][1]['area'] = [700, 300, 895, 420]), contains('scene_ambiguous'));
    expect(codesAfter((p) => compare(p)['after']['measuredOn'] = 'sha256:${'0' * 64}'), contains('coordinates_stale'));
    expect(codesAfter((p) => (compare(p)['before'] as Map).remove('measuredOn')), contains('coordinates_unmeasured'));
    expect(codesAfter((p) => compare(p)['after']['file'] = street), contains('scene_invalid'));
    expect(codesAfter((p) => compare(p)['pixels'] = {'width': width + 2, 'height': height}), contains('asset_size_mismatch'));
    expect(codesAfter((p) => mission(p)['puzzle']['missionType'] = 'multipleChoice'), isNotEmpty);
    final extra = raw();
    compare(extra)['answer'] = 'clock';
    expect(() => CasePlan.fromJson(extra), throwsA(isA<PlanFormatException>()));
    expect(SchemaSet.load('tool/season_gen/schema').validate(extra, 'case_plan.schema.json'), isNotEmpty);
  });

  test('generated: the scene as the game reads it', () {
    final plan = CasePlan.fromJson(raw());
    expect(CaseGenerator.scenesOf([plan]), containsPair('compares', 'CompareScene'));
    final scene = DartLiteral.of(CaseGenerator.scene(plan.missions[2], season));
    expect(
      scene,
      allOf([
        startsWith('CompareScene('),
        contains("real: '$street'"),
        contains("painted: '$painting'"),
        contains('pixels: ScenePixels(\n    $width.0,\n    $height.0,\n  )'),
        contains("realLabel: 'THE STREET'"),
        contains("'clock',\n      Rect.fromLTRB(648 / $width, 305 / $height, 745 / $width, 420 / $height),\n      label: 'Look above the red door.'"),
        contains("label: 'The upstairs window'"),
        contains("'lamp': 'The lamp is bright here.'"),
        contains("'window': 'Find the missing window.'"),
        contains("noteLabel: 'The Note'"),
        contains("paintedSemantics: 'THE PAINTING'"),
      ]),
    );
    expect(scene, isNot(contains('opening:')));
  });
}
