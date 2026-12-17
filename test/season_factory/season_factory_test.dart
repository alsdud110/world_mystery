import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

import '../../tool/ai_agents/png_check.dart';
import '../../tool/asset_pipeline/asset_plan.dart';
import '../../tool/season_factory/season_factory.dart';
import '../../tool/season_factory/sheets.dart';
import '../../tool/season_gen/plan_check.dart';
import '../../tool/season_gen/plan_files.dart';
import '../../tool/season_gen/plan_models.dart';

/// The season factory (the Rome integration): what it counts as needed and
/// as measured, its sheets, and the plans' new checks (a place's location,
/// the season map), on Rome as it is in the game. No API is called.
void main() {
  const dir = 'content_pipeline/seasons/s3_rome';

  test('the pictures the game shows: every place, choice and face, the cover, the map and each evidence picture; never one no screen shows', () {
    final plan = AssetPlan.load('$dir/assets.manifest.json');
    expect(plan.ok, isTrue, reason: plan.errors.join('\n'));
    final needed = SeasonFactory.neededPictures(plan);
    String id(String name) => 's3_rome.asset.$name';
    expect(needed, containsAll([id('cover'), id('city_map'), id('pantheon_hall'), id('char_bruno_site'), id('stone_lion'), id('ev_owl_card'), id('ev_business_card')]));
    expect(needed, contains(id('prologue')), reason: 'its opening\'s city at night (prologue.hero)');
    expect(needed, isNot(contains(id('ev_gold_tiles'))), reason: 'the game writes the tiles');
    expect(needed, isNot(contains(id('scene_owl_reveal'))), reason: 'a story scene the generator has no table for');
    expect(needed, hasLength(73), reason: '61, and the 12 M2/M3 places of 2026-11-28');
    for (final a in plan.assets.where((a) => needed.contains(a.assetId))) {
      expect(File(a.outputPath).existsSync(), isTrue, reason: '${a.assetId}: Rome has every picture it shows');
    }
  });

  test('the opening\'s city at night, once in the game, is named in prologue.hero by the factory, once', () {
    final tmp = Directory.systemTemp.createTempSync('factory_opening');
    addTearDown(() => tmp.deleteSync(recursive: true));
    final s = '${tmp.path.replaceAll(r'\', '/')}/s3_rome';
    for (final f in ['season.plan.json', 'assets.manifest.json']) {
      File('$dir/$f').copySync((File('$s/$f')..createSync(recursive: true)).path);
    }
    final rome = PlanFiles.loadSeasonPlan('$dir/season.plan.json');
    final json = PlanFiles.readJson('$s/season.plan.json') as Map<String, dynamic>;
    (json['prologue'] as Map).remove('hero');
    File('$s/season.plan.json').writeAsStringSync(PlanFiles.encode(json));
    expect(SeasonFactory.nameOpening(s), rome.prologue!.hero!.file);
    // Line ends aside: a Windows checkout holds the plan with CRLF.
    String lines(String path) => File(path).readAsStringSync().replaceAll('\r\n', '\n');
    expect(lines('$s/season.plan.json'), lines('$dir/season.plan.json'),
        reason: 'named as Rome names it: its file and its pixels, nothing else changed');
    expect(SeasonFactory.nameOpening(s), isNull, reason: 'already named: nothing written');
  });

  test('Rome is measured whole: its map and its four look rounds, each on its very file', () {
    expect(SeasonFactory.unmeasured(dir), isEmpty);
  });

  test('the sheets: a review sheet of a batch, numbered; a grid sheet the size of its picture', () {
    final tmp = Directory.systemTemp.createTempSync('factory_sheets');
    addTearDown(() => tmp.deleteSync(recursive: true));
    final files = ['assets/seasons/season_03_rome/objects/owl_card.webp', 'assets/seasons/season_03_rome/locations/map/rome_map.webp', 'assets/seasons/season_03_rome/characters/pia_base.webp'];
    Sheets.review(files, '${tmp.path}/review.png', cell: 200);
    expect((PngCheck.file('${tmp.path}/review.png').width, PngCheck.file('${tmp.path}/review.png').height), (400, 400), reason: 'two a row');
    Sheets.grid('assets/seasons/season_03_rome/locations/map/rome_map.webp', '${tmp.path}/grid.png');
    expect((PngCheck.file('${tmp.path}/grid.png').width, PngCheck.file('${tmp.path}/grid.png').height), (1536, 1024), reason: 'read in the picture\'s own pixels');
  });

  test('the plans: a place\'s location, and the season map\'s landmarks, are the season\'s own and on the map', () {
    final json = PlanFiles.readJson('$dir/season.plan.json') as Map<String, dynamic>;
    expect(PlanCheck.season(SeasonPlan.fromJson(json)), isEmpty);
    Map<String, dynamic> copy() => PlanFiles.readJson('$dir/season.plan.json') as Map<String, dynamic>;
    List<String> issues(void Function(Map<String, dynamic> j) change) {
      final j = copy();
      change(j);
      return [for (final i in PlanCheck.season(SeasonPlan.fromJson(j))) '${i.path} ${i.message}'];
    }

    Map<String, dynamic> map(Map<String, dynamic> j) => (j['art'] as Map<String, dynamic>)['map'] as Map<String, dynamic>;
    expect(issues((j) => ((j['places'] as List).first as Map)['locId'] = 'nowhere'), contains(contains('nowhere is not a location')));
    expect(issues((j) => ((j['places'] as List).first as Map).remove('locId')), [contains('must be on the season map')]);
    expect(issues((j) => ((map(j)['landmarks'] as List).first as Map)['at'] = [2000, 10]), [contains('is off the 1536x1024 map')]);
    expect(issues((j) => (map(j)['landmarks'] as List).removeLast()), isNotEmpty, reason: 'a place whose location has no landmark');
    expect(() => SeasonPlan.fromJson(copy()..['art'] = {'cover': {'file': 'assets/x.png', 'pixels': {'width': 1, 'height': 1}, 'crop': [2, 0]}}),
        throwsA(isA<PlanFormatException>()), reason: 'an alignment is -1 to 1');
  });

  test('the levels step (exit 35): a skeleton for each file, a level copied from Rookie refused, the lines written kept, then on', () {
    const sandbox = 'content_pipeline/seasons/s99_sandbox';
    final tmp = Directory.systemTemp.createTempSync('factory_levels');
    addTearDown(() => tmp.deleteSync(recursive: true));
    final s = '${tmp.path.replaceAll(r'\', '/')}/s99_sandbox';
    for (final f in ['season.plan.json', 'cases/s99_ep01/case.plan.json', 'cases/s99_ep02/case.plan.json']) {
      File('$sandbox/$f').copySync((File('$s/$f')..createSync(recursive: true)).path);
    }
    final first = SeasonFactory.levelsToWrite(s, skeleton: true);
    final files = first.keys.toList();
    expect(files, containsAll(['$s/cases/s99_ep01/levels.json', '$s/cases/s99_ep02/levels.json']));
    expect(first.values.expand((f) => f), everyElement(startsWith('[levels_missing]')));
    for (final f in files) {
      expect(File(f).existsSync(), isTrue, reason: '$f: its skeleton, every line to write');
    }
    void write(String Function(String rookie, String level) words, {String? only}) {
      for (final f in files.where((f) => only == null || f == only)) {
        final json = jsonDecode(File(f).readAsStringSync()) as Map;
        for (final l in json['lines'] as List) {
          for (final level in ['junior', 'master']) {
            (l as Map)[level] = words(l['rookie'] as String, level);
          }
        }
        File(f).writeAsStringSync(jsonEncode(json));
      }
    }

    write((rookie, _) => rookie);
    final copied = SeasonFactory.levelsToWrite(s, skeleton: true);
    expect(copied['$s/cases/s99_ep01/levels.json'], [startsWith('[level_copied] junior'), startsWith('[level_copied] master')]);

    // Written: each sentence another (a one-word line, as a tile letter a puzzle spells, kept).
    String at(String rookie, String level) => rookie.contains(' ') ? '$rookie ($level)' : rookie;
    write(at);
    final ep02 = '$s/cases/s99_ep02/levels.json';
    final firstLine = ((jsonDecode(File(ep02).readAsStringSync()) as Map)['lines'] as List).first as Map;
    write((rookie, level) => rookie == firstLine['rookie'] && level == 'master' ? '' : at(rookie, level), only: ep02);
    final written = {for (final f in files) f: File(f).readAsStringSync()};
    expect(SeasonFactory.levelsToWrite(s, skeleton: true).map((f, found) => MapEntry(f, found.length)), {ep02: 1}, reason: 'the one line left');
    expect(File('$s/cases/s99_ep01/levels.json').readAsStringSync(), written['$s/cases/s99_ep01/levels.json'], reason: 'a file written is never written again');
    expect(((jsonDecode(File(ep02).readAsStringSync()) as Map)['lines'] as List).skip(1).map((l) => (l as Map)['junior']), everyElement(endsWith('(junior)')),
        reason: 'its skeleton again keeps the lines written');

    write(at, only: ep02);
    expect(SeasonFactory.levelsToWrite(s, skeleton: true), isEmpty, reason: 'every file written: the run goes on to generate');
  });

  test('status reads Rome as done: nothing to make, review or measure', () async {
    final out = await Process.run('dart', ['run', 'tool/season_factory/season_factory.dart', 'status', dir], runInShell: true);
    expect(out.exitCode, 0, reason: '${out.stdout}${out.stderr}');
    expect('${out.stdout}', contains('0 to make, 0 to review'));
    expect('${out.stdout}', contains('measured everything made'));
    expect('${out.stdout}', contains('levels   every case at Rookie, Junior and Master'));
    expect('${out.stdout}', contains('generated into lib/data/generated/s3_rome'));
  }, timeout: const Timeout(Duration(minutes: 3)));

  group('the image policy (2026-11-04): pictures made by default within the season\'s budget', () {
    test('budgets are read from content_pipeline/image_budgets.json: Seoul Pilot Case 01 at \$1.00, a season not listed has none', () {
      expect(ImageBudgets.of('s7_seoulpilot'), 1.00);
      expect(ImageBudgets.of('s5_seoul'), 12.00, reason: 'Season 5 whole, approved 2026-11-06');
      expect(ImageBudgets.of('s6_unlisted'), isNull);
      expect(ImageBudgets.of('s3_rome'), 2.1, reason: 'its 12 M2/M3 places, approved 2026-11-28');
    });

    test('a file missing, or a budget that is not a number, never gives a budget', () {
      final tmp = Directory.systemTemp.createTempSync('budgets_');
      addTearDown(() => tmp.deleteSync(recursive: true));
      expect(ImageBudgets.of('s7_seoulpilot', path: '${tmp.path}/none.json'), isNull);
      final bad = File('${tmp.path}/bad.json')..writeAsStringSync(jsonEncode({'seasons': {'x': {'usd': 'lots'}, 'y': {'usd': -1}}}));
      expect(() => ImageBudgets.of('x', path: bad.path), throwsFormatException);
      expect(() => ImageBudgets.of('y', path: bad.path), throwsFormatException);
    });

    (int, String)? stop({double? budget = 1.0, double spent = 0, double need = 0.72, bool key = true}) =>
        SeasonFactory.pictureStop(seasonId: 's7_seoulpilot', budget: budget, spentUsd: spent, needUsd: need, hasKey: key);

    test('within the budget, with a key: made without asking', () {
      expect(stop(), isNull);
      expect(stop(spent: 0.28, need: 0.72), isNull, reason: 'exactly what is left');
    });

    test('no budget set: stopped before any call, asked once, with what is needed', () {
      final (code, why) = stop(budget: null)!;
      expect(code, SeasonFactory.exitBudgetUnset);
      expect(why, allOf(contains('Ask the user once'), contains(r'$0.7200'), contains(ImageBudgets.file)));
    });

    test('no API key: stopped before any call', () {
      expect(stop(key: false)!.$1, SeasonFactory.exitAuth);
    });

    test('the pictures left passing what is left of the budget: stopped before any call, the amount said', () {
      final (code, why) = stop(spent: 0.5, need: 0.72)!;
      expect(code, SeasonFactory.exitBudget);
      expect(why, allOf(contains(r'$0.7200'), contains(r'$0.5000 is left')));
    });
  });
}
