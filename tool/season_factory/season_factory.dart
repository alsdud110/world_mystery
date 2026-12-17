import 'dart:convert';
import 'dart:io';

import '../ai_agents/env_file.dart';
import '../ai_agents/image_pricing.dart';
import '../ai_agents/openai_image.dart';
import '../asset_optimizer/asset_size_report.dart';
import '../asset_optimizer/bundle_assets.dart';
import '../asset_optimizer/image_file.dart';
import '../asset_optimizer/image_policy.dart';
import '../asset_pipeline/asset_pipeline.dart';
import '../asset_pipeline/asset_plan.dart';
import '../asset_pipeline/asset_state.dart';
import '../asset_pipeline/asset_wiring.dart';
import '../season_gen/case_levels.dart';
import '../season_gen/content_hash.dart';
import '../season_gen/generate_case.dart';
import '../season_gen/generate_season.dart';
import '../season_gen/history_dossier.dart';
import '../season_gen/json_schema_lite.dart';
import '../season_gen/plan_files.dart';
import '../season_gen/plan_ids.dart';
import '../season_gen/plan_models.dart';
import '../season_gen/season_cases.dart';
import '../season_planner/finding.dart';
import '../season_planner/puzzle_selection.dart';
import '../season_planner/season_quality.dart';
import '../season_packs/deploy.dart';
import '../season_packs/season_manifests.dart';
import '../season_packs/upload_plan.dart';
import 'sheets.dart';

/// The season factory (the Rome integration): a planned season carried
/// into the game by the tools that already do each part, one command for
/// the whole way, stopping only where a person's (or Claude's) eyes are
/// needed. A thin layer: nothing here plans, draws or generates itself.
///
///     dart run tool/season_factory/season_factory.dart status <seasonDir>
///     dart run tool/season_factory/season_factory.dart run <seasonDir> [--budget <usd>] [--batch 4] [--skip-tests] [--full-tests] [--pictures-only]
///     dart run tool/season_factory/season_factory.dart reviewed <seasonDir> (--all | <assetId>...)
///     dart run tool/season_factory/season_factory.dart reject <seasonDir> <assetId> --why <text>
///
/// `run` goes through these steps in order, each one done only when it is
/// not done yet (run it again after any stop, it goes on where it stopped):
///
///  1. plans: every check (`SeasonQuality`, as `plan_season.dart check`);
///     an ERROR stops (exit 10).
///  1b. history (a `historical_fiction_mystery` season only, brief.json's
///     `mode`): its dossier whole and every fact its puzzles and reveals
///     rest on approved as it is ([HistoryGate]); else exit 15, nothing paid
///     for. The asset pipeline holds the same gate before any API call.
///  2. doctor: this machine's picture records against the game's files,
///     only what is safe fixed (`asset_pipeline.dart --doctor --fix`).
///  3. review: pictures made here and not yet looked at: a review sheet is
///     written and the run stops (exit 20). Each is looked at, then
///     `reviewed` (or `reject`ed, its prompt fixed in the manifest).
///  4. pictures: made by default, no question asked per picture: the next
///     [--batch] the game shows (the asset pipeline, references first, one
///     call each, never past the budget: the season's budget — `--budget`,
///     else its line in [ImageBudgets.file] — minus what the factory spent
///     before, kept in `planning/factory.json`); then step 3 (exit 20). A
///     picture that fails its checks, or is `reject`ed at review, is made
///     again by the next run, within the same budget. Stopped before any
///     call ([pictureStop]): no budget set for the season (exit 45: asked
///     once), no API key (exit 41), or every picture still to make, at its
///     conservative cost, passing what is left (exit 40). An API error:
///     exit 1, nothing more sent.
///  5. into the game: every validated picture copied into `assets/`
///     (`asset_pipeline.dart --apply`); the opening's city at night, once
///     in the game, named in the plan's `prologue.hero` ([nameOpening]).
///  6. measured: the season map's landmarks and every look round's areas,
///     on the very files; anything not measured (or measured on another
///     file) gets a grid sheet and stops the run (exit 30).
///  6b. levels: every case's `levels.json` (Rookie / Junior / Master: the
///     same game, only its English) written and checked
///     (`case_levels.dart check`, a level copied from Rookie refused);
///     missing lines get a skeleton (the lines written kept) and stop the
///     run (exit 35): Claude writes them (the create-season skill), then
///     runs again.
///  7. generated (a historical season: every reveal approved and every
///     puzzle's reasoning reviewed by a person first, else exit 15):
///     `generate_season.dart --target game`: the season in
///     `lib/data/generated/`, registered (catalog, map, cover, World Map
///     city, evidence pictures); a failure stops (exit 50).
///  8. checked: `flutter analyze` and `test/generated_seasons_test.dart` (the
///     season played whole in the app, every look round on four screens);
///     `--full-tests` the whole suite; a failure stops (exit 60).
///
/// `--pictures-only` (a pilot case, not a season: the Seoul pilot): step 1
/// is its manifest's checks alone (a pilot has no twelve cases, opening or
/// bible), every picture its manifest plans is made (steps 1b–4, the same
/// gate, budget and review), only the ones a screen shows are applied
/// (step 5), and the run ends there (exit 0): measuring and generating a
/// pilot are its own (`generate_case.dart --out`).
///
///  9. season pack ([preparePack], also `packs <seasonDir>` alone): the
///     app's pack manifests written again from the pictures, this season's
///     pack checked and compared with the bucket (read-only), its new
///     objects staged; nothing sent. Its state (`planning/factory.json`
///     `deploy`) is kept apart: a failure here (exit 70) leaves the season
///     in the game. `upload <seasonDir> --approved` (only once the user
///     approves) sends the stage, pictures first and the manifest last, and
///     reads every object back over HTTPS. Nothing in the bucket is removed.
///
/// Exit 0: the season is in the game, played through (and its pack staged,
/// or held by the bucket already). 64: usage.
Future<void> main(List<String> args) async => exit(await SeasonFactory.cli(args));

abstract final class SeasonFactory {
  static const exitPlans = 10, exitHistory = 15, exitReview = 20, exitMeasure = 30, exitLevels = 35, exitBudget = 40, exitAuth = 41, exitBudgetUnset = 45, exitGenerate = 50, exitTests = 60, exitPacks = 70;

  static Future<int> cli(List<String> args) async {
    if (args.length < 2) return _usage();
    final dir = args[1].replaceAll(r'\', '/').replaceAll(RegExp(r'/$'), '');
    if (!File('$dir/season.plan.json').existsSync()) {
      stdout.writeln('error    $dir has no season.plan.json');
      return 64;
    }
    String? opt(String name) {
      final i = args.indexOf(name);
      return i >= 0 && i + 1 < args.length ? args[i + 1] : null;
    }

    switch (args[0]) {
      case 'status':
        return status(dir);
      case 'run':
        final given = opt('--budget');
        final budget = given == null ? null : double.tryParse(given);
        if (given != null && (budget == null || budget < 0)) return _usage('--budget <usd>: a number, 0 or more (0 makes no picture)');
        return run(
          dir,
          budget: budget,
          batch: int.tryParse(opt('--batch') ?? '') ?? 4,
          tests: !args.contains('--skip-tests'),
          fullTests: args.contains('--full-tests'),
          picturesOnly: args.contains('--pictures-only'),
        );
      case 'reviewed':
        final ids = [for (final a in args.skip(2)) if (!a.startsWith('--')) _assetId(dir, a)];
        return reviewed(dir, ids, all: args.contains('--all'));
      case 'packs':
        return preparePack(dir);
      case 'upload':
        return upload(dir, approved: args.contains('--approved'));
      case 'reject':
        final why = opt('--why');
        if (args.length < 3 || why == null) return _usage('reject <seasonDir> <assetId> --why <text>');
        return reject(dir, _assetId(dir, args[2]), why);
      default:
        return _usage();
    }
  }

  static int _usage([String? why]) {
    if (why != null) stdout.writeln('error    $why');
    stdout.writeln('usage: dart run tool/season_factory/season_factory.dart '
        '(status <seasonDir> | run <seasonDir> [--budget <usd>] [--batch 4] [--skip-tests] [--full-tests] [--pictures-only] | '
        'reviewed <seasonDir> (--all | <assetId>...) | reject <seasonDir> <assetId> --why <text> | '
        'packs <seasonDir> | upload <seasonDir> [--approved])');
    return 64;
  }

  /// `ev_owl_card` → `s3_rome.asset.ev_owl_card` (a full id stays as it is).
  static String _assetId(String dir, String id) {
    if (PlanIds.asset.hasMatch(id)) return id;
    final seasonId = (PlanFiles.readJson('$dir/season.plan.json') as Map)['seasonId'];
    return '$seasonId.asset.$id';
  }

  // ── The factory's own record ─────────────────────────────────────────

  /// `planning/factory.json` (in Git, so every machine sees it): the budget
  /// given last, what the factory spent on pictures, the pictures looked at.
  static Map<String, dynamic> _record(String dir) {
    final f = File('$dir/planning/factory.json');
    if (!f.existsSync()) return {'schemaVersion': 1, 'spentUsd': 0.0, 'reviewed': <String>[], 'rejected': <Object>[], 'runs': <Object>[]};
    return (jsonDecode(f.readAsStringSync()) as Map).cast<String, dynamic>();
  }

  static void _save(String dir, Map<String, dynamic> record) {
    (record['reviewed'] as List).sort();
    File('$dir/planning/factory.json')
      ..parent.createSync(recursive: true)
      ..writeAsStringSync('${const JsonEncoder.withIndent('  ').convert(record)}\n');
  }

  static Set<String> _reviewed(Map<String, dynamic> r) => {...(r['reviewed'] as List).cast<String>()};

  // ── What the season needs ────────────────────────────────────────────

  static AssetPipeline _pipeline(AssetPlan plan, {void Function(String)? log}) {
    final openAi = OpenAiImageApi();
    return AssetPipeline(
      plan: plan,
      studio: ImageStudio(api: openAi, editApi: openAi, findKey: () => ApiKey.find()),
      log: log,
      optimizer: AssetPipeline.findOptimizer(),
    );
  }

  /// The pictures the game shows, by asset id: every one a case shows
  /// (the generator writes it in), the cover, the map, the opening's city at
  /// night (named in the plan's `prologue.hero` once made), and each picture
  /// made for an evidence (its notebook card). Not the ones no screen shows
  /// (`not_supported`), nor a story scene the generator has no table for.
  static Set<String> neededPictures(AssetPlan plan) {
    final evidence = <String>{};
    for (final path in SeasonCases.of('${plan.seasonDir}/season.plan.json')) {
      for (final m in PlanFiles.loadCasePlan(path).allMissions) {
        evidence.add(m.clueOutputs.evidence);
      }
    }
    return {
      for (final w in AssetWiring.of(plan))
        if (w.status == WiringStatus.wired ||
            w.status == WiringStatus.wiredWhenMade ||
            w.asset.type == 'cover' ||
            w.asset.type == 'map' ||
            w.asset.type == 'prologue' ||
            evidence.contains(w.asset.subject))
          w.asset.assetId,
    };
  }

  /// What is left to measure on the made pictures: the map's landmarks and
  /// every look round's areas, each on the file the game shows. A line each.
  static List<(String what, String file)> unmeasured(String dir) {
    final out = <(String, String)>[];
    final season = PlanFiles.readJson('$dir/season.plan.json') as Map;
    final map = (season['art'] as Map?)?['map'] as Map?;
    final mapAsset = _assetsOfType(dir, 'map').firstOrNull;
    if (mapAsset != null && File(mapAsset).existsSync()) {
      if (map == null) {
        out.add(('the season map\'s landmarks (season.plan.json art.map: each location\'s drawing centre, every place\'s locId)', mapAsset));
      } else if (map['measuredOn'] != ContentHash.ofBytes(File('${map['file']}').readAsBytesSync())) {
        out.add(('the season map\'s landmarks, measured on another file (art.map.measuredOn)', '${map['file']}'));
      }
    }
    for (final path in SeasonCases.of('$dir/season.plan.json')) {
      final plan = PlanFiles.loadCasePlan(path);
      for (final m in plan.allMissions) {
        final e = m.play?.explore;
        if (e == null || !File(e.picture.file).existsSync()) continue;
        final measured = e.picture.measuredOn == ContentHash.ofBytes(File(e.picture.file).readAsBytesSync());
        if (!measured || m.puzzle.notes.any((n) => n.contains('UNMEASURED'))) {
          out.add(('${m.missionId}\'s look round (play.explore areas, marks, guideAt, opening; picture.measuredOn; the UNMEASURED note)', e.picture.file));
        }
      }
    }
    return out;
  }

  /// Names the opening's city at night (the manifest's `prologue` picture)
  /// in the season plan's `prologue.hero`, with its pixel size, once it is
  /// in the game and the plan does not name it yet; returns its file, or
  /// null when nothing was written (no opening planned, the picture not in
  /// the game yet, or already named).
  static String? nameOpening(String dir, {String root = '.'}) {
    final path = '$dir/season.plan.json';
    final plan = PlanFiles.loadSeasonPlan(path);
    final p = plan.prologue;
    final files = _assetsOfType(dir, 'prologue');
    if (p == null || files.length != 1) return null;
    final file = files.single;
    final picture = File('$root/$file');
    if (!picture.existsSync() || p.hero?.file == file) return null;
    // The game's file (WebP once optimized), its size read from its own bytes.
    final info = ImageFileCheck.file(picture.path);
    final (width, height) = (info.width, info.height);
    PlanFiles.saveSeasonPlan(
      SeasonPlan.fromJson({
        ...plan.toJson(),
        'prologue': {
          ...p.toJson(),
          'hero': {
            'file': file,
            'pixels': {'width': width, 'height': height},
          },
        },
      }),
      path,
    );
    return file;
  }

  static List<String> _assetsOfType(String dir, String type) => [
    for (final a in (PlanFiles.readJson('$dir/assets.manifest.json') as Map)['assets'] as List)
      if ((a as Map)['type'] == type) '${a['outputPath']}',
  ];

  // ── levels ───────────────────────────────────────────────────────────

  /// Each levels file of the season at [dir] not yet written (by its path),
  /// with what is wrong with it: a case's `levels.json` or the season's
  /// `season.levels.json`, held to `case_levels.dart check` (every line at
  /// Junior and Master, the same game, not copied from Rookie). The common
  /// plan is written first and is Rookie's; each levels file gives each of
  /// its lines again at each level. [skeleton]: a file missing lines (or
  /// with lines the plan no longer has) is written again with every line,
  /// the lines written kept, so a stopped writing goes on where it stopped.
  static Map<String, List<String>> levelsToWrite(String dir, {bool skeleton = false}) {
    final schemas = SchemaSet.load('tool/season_gen/schema');
    final season = PlanFiles.loadSeasonPlan('$dir/season.plan.json');
    bool unfinished(List<String> found) =>
        found.any((f) => f.startsWith('[levels_missing]') || f.startsWith('[level_stale]') || f.startsWith('[level_missing]'));
    final out = <String, List<String>>{};
    for (final path in SeasonCases.of('$dir/season.plan.json')) {
      final found = CaseLevels.checkWritten(path, season, schemas);
      if (found.isEmpty) continue;
      if (skeleton && unfinished(found)) CaseLevels.writeSkeleton(path);
      out[CaseLevels.pathFor(path)] = found;
    }
    // The season's own lines (its outro and finale), the same way.
    final own = SeasonLevels.checkWritten('$dir/season.plan.json');
    if (own.isNotEmpty) {
      if (skeleton && unfinished(own)) SeasonLevels.writeSkeleton('$dir/season.plan.json');
      out[SeasonLevels.pathFor('$dir/season.plan.json')] = own;
    }
    return out;
  }

  /// What the season under [assetRoot] adds to the app (the bundle as
  /// `pubspec.yaml` lists it, against `size_baseline.json`) and the size
  /// report's warnings about it: diagnostics, never a stop.
  static List<String> sizeLines(String assetRoot) {
    final area = assetRoot.split('/').last;
    final baselineFile = File('tool/asset_optimizer/size_baseline.json');
    final report = SizeReport.of(
      BundleAssets.list(),
      policy: ImagePolicy.load(),
      baseline: baselineFile.existsSync() ? jsonDecode(baselineFile.readAsStringSync()) as Map<String, Object?> : null,
    );
    final mine = (report.json['areas'] as Map)[area] as Map?;
    return [
      if (mine == null) '$area: nothing of it in the bundle yet'
      else '$area: ${mine['files']} files, ${SizeReport.mb(mine['bytes'] as int)} MB in the app'
          '${mine['growthBytes'] == null ? ' (new since the size baseline)' : ', ${SizeReport.mb(mine['growthBytes'] as int)} MB since the size baseline'}; '
          'the whole bundle ${SizeReport.mb(report.json['bytes'] as int)} MB',
      for (final w in report.warnings) if (w.contains(area) || w.startsWith('the bundle')) '! $w',
    ];
  }

  // ── status ───────────────────────────────────────────────────────────

  static int status(String dir) {
    final report = SeasonQuality.run(dir);
    stdout.writeln('season   $dir: ${report.seasonId}');
    stdout.writeln('plans    ${report.count(Level.error)} ERROR, ${report.count(Level.warning)} WARNING');
    final plan = AssetPlan.load('$dir/assets.manifest.json');
    if (!plan.ok) {
      stdout.writeln('pictures the manifest has errors: plan_season.dart check');
      return 1;
    }
    final state = PipelineState.load('${AssetPlan.workDirFor(plan.seasonId)}/${PipelineState.fileName}', plan.seasonId);
    final record = _record(dir);
    final needed = neededPictures(plan);
    final inGame = {for (final a in plan.assets) if (File(a.outputPath).existsSync()) a.assetId};
    final madeHere = {for (final a in plan.assets) if (state.statusOf(a.assetId) == AssetStatus.validated) a.assetId};
    final toMake = needed.difference(inGame).difference(madeHere);
    final toReview = madeHere.difference(inGame).difference(_reviewed(record));
    stdout.writeln('pictures ${needed.length} the game shows: ${inGame.intersection(needed).length} in the game, '
        '${madeHere.difference(inGame).length} made here, ${toMake.length} to make, ${toReview.length} to review');
    stdout.writeln('budget   ${(record['spentUsd'] as num).toStringAsFixed(4)} spent by the factory (budget given last: ${record['budgetUsd'] ?? '-'})');
    final measure = unmeasured(dir);
    stdout.writeln('measured ${measure.isEmpty ? 'everything made' : '${measure.length} to measure'}');
    final levels = report.hasErrors ? const <String, List<String>>{} : levelsToWrite(dir);
    stdout.writeln('levels   ${levels.isEmpty ? 'every case at Rookie, Junior and Master' : '${levels.length} files to write: ${levels.keys.join(', ')}'}');
    final seasonId = report.seasonId;
    final gameDir = '${GameRegistry.dir}/$seasonId';
    final inLib = File('$gameDir/$manifestName').existsSync();
    stdout.writeln('game     ${inLib ? 'generated into $gameDir' : 'not in the game yet'}');
    final deploy = deployOf(dir);
    stdout.writeln('bucket   ${deploy == null ? 'no pack prepared (season_factory.dart packs)' : '${deploy['status']}'
        '${deploy['version'] == null ? '' : ' v${deploy['version']}'}'
        '${deploy['status'] == 'staged' ? ': ${deploy['newPictures']} new pictures, ${deploy['newBytes']} bytes, awaiting approval to upload' : ''}'}');
    final next = report.hasErrors
        ? 'fix the plans: plan_season.dart check $dir'
        : toReview.isNotEmpty
        ? 'look at the pictures made, then: season_factory.dart reviewed $dir <assetId>... (or reject)'
        : toMake.isNotEmpty
        ? 'season_factory.dart run $dir (its budget: ${ImageBudgets.of(seasonId)?.toStringAsFixed(2) ?? 'none set in ${ImageBudgets.file}: approve one'})'
        : measure.isNotEmpty
        ? 'measure (season_factory.dart run writes the grid sheets)'
        : levels.isNotEmpty
        ? 'write Junior and Master in each levels file (create-season § Levels), then season_factory.dart run $dir --budget 0'
        : 'season_factory.dart run $dir --budget 0 (generate, register, test)';
    stdout.writeln('next     $next');
    return 0;
  }

  // ── reviewed / reject ────────────────────────────────────────────────

  static int reviewed(String dir, List<String> ids, {bool all = false}) {
    final plan = AssetPlan.load('$dir/assets.manifest.json');
    final state = PipelineState.load('${AssetPlan.workDirFor(plan.seasonId)}/${PipelineState.fileName}', plan.seasonId);
    final record = _record(dir);
    final made = {for (final a in plan.assets) if (state.statusOf(a.assetId) == AssetStatus.validated) a.assetId};
    final marking = all ? made.difference(_reviewed(record)) : ids.toSet();
    for (final id in marking) {
      if (!made.contains(id)) {
        stdout.writeln('error    $id is not a picture made here');
        return 1;
      }
    }
    (record['reviewed'] as List).addAll(marking.difference(_reviewed(record)));
    _save(dir, record);
    stdout.writeln('reviewed ${marking.length}: ${(marking.toList()..sort()).join(', ')}');
    return 0;
  }

  /// [assetId]'s picture set aside (never deleted: `superseded/` in the
  /// work folder, with its record) so the next run makes it again, from
  /// its manifest prompt as fixed since. [why] is kept.
  static int reject(String dir, String assetId, String why) {
    final plan = AssetPlan.load('$dir/assets.manifest.json');
    final work = AssetPlan.workDirFor(plan.seasonId);
    final state = PipelineState.load('$work/${PipelineState.fileName}', plan.seasonId);
    final r = state.records[assetId];
    final asset = plan.assets.where((a) => a.assetId == assetId).firstOrNull;
    if (r?.raw == null || asset == null) {
      stdout.writeln('error    $assetId has no picture made here');
      return 1;
    }
    if (File(asset.outputPath).existsSync()) {
      stdout.writeln('error    $assetId is in the game already (${asset.outputPath}): move it away by hand first, it is never written over');
      return 1;
    }
    final raw = File(r!.raw!.path);
    final name = asset.outputPath.split('/').last.replaceAll(RegExp(r'\.(png|webp)$'), '');
    final aside = Directory('$work/superseded/${name}_${r.raw!.sha256.substring(7, 23)}')..createSync(recursive: true);
    if (raw.existsSync()) raw.renameSync('${aside.path}/${raw.uri.pathSegments.last}');
    // Its game copy (fitted, or the WebP made from it) goes with it: the next
    // picture's would otherwise meet it in game/ and never be written.
    final game = r.game == null || r.game!.path == r.raw!.path ? null : File(r.game!.path);
    if (game != null && game.existsSync()) game.renameSync('${aside.path}/game_${game.uri.pathSegments.last}');
    File('${aside.path}/state_record.json').writeAsStringSync(
      '${const JsonEncoder.withIndent('  ').convert({'assetId': assetId, 'record': r.toJson(), 'why': why})}\n',
    );
    state.records.remove(assetId);
    state.save();
    final record = _record(dir);
    (record['reviewed'] as List).remove(assetId);
    (record['rejected'] as List).add({'assetId': assetId, 'sha256': r.raw!.sha256, 'why': why});
    _save(dir, record);
    stdout.writeln('rejected $assetId: set aside in ${aside.path}; fix its prompt in assets.manifest.json, then run again');
    return 0;
  }

  // ── run ──────────────────────────────────────────────────────────────

  /// Why no picture may be sent now (its exit code and line), or null:
  /// the image policy of 2026-11-04, checked before any call. [needUsd]:
  /// every picture still to make, at its conservative cost.
  static (int, String)? pictureStop({required String seasonId, required double? budget, required double spentUsd, required double needUsd, required bool hasKey}) {
    if (budget == null) {
      return (exitBudgetUnset, 'no image budget set for $seasonId: nothing sent. Ask the user once to approve one '
          '(${ImagePricing.usd(needUsd)} needed at the conservative cost), then add it to ${ImageBudgets.file} (or run with --budget <usd>)');
    }
    if (!hasKey) return (exitAuth, 'no API key: OPENAI_API_KEY is in neither the environment nor .env; nothing sent');
    final left = budget - spentUsd;
    if (needUsd > left + 1e-9) {
      return (exitBudget, 'the pictures to make need ${ImagePricing.usd(needUsd)} (conservative), '
          '${ImagePricing.usd(left)} is left of ${ImagePricing.usd(budget)}: nothing sent; report it and ask for a larger budget');
    }
    return null;
  }

  static Future<int> run(String dir, {double? budget, int batch = 4, bool tests = true, bool fullTests = false, bool picturesOnly = false}) async {
    void say(String step, String line) => stdout.writeln('${step.padRight(9)}$line');

    // 1. The plans (a pilot's: its manifest's checks, below).
    final report = picturesOnly ? null : SeasonQuality.run(dir);
    if (report != null) SeasonQuality.write(dir, report);
    if (report != null && report.hasErrors) {
      for (final f in report.findings.where((f) => f.isError)) {
        stdout.writeln(f);
      }
      say('plans', '${report.count(Level.error)} ERROR: fix the plans, then run again');
      return exitPlans;
    }
    if (report != null) say('plans', 'no ERROR (${report.count(Level.warning)} WARNING)');
    if (report?.selection?['missions'] case final List<Object?> picks) {
      final same = picks.whereType<Map>().where((m) => m['plannedIsSelected'] == true).length;
      final none = picks.whereType<Map>().where((m) => m['selected'] == null).length;
      say('puzzles', '${picks.length} chosen by rule: $same as planned, ${picks.length - same - none} planned otherwise, $none fitting none '
          '(${PuzzleSelector.fileName}: why, facts, checks, what a person reads)');
    }
    final seasonId = report?.seasonId ?? (PlanFiles.readJson('$dir/season.plan.json') as Map)['seasonId'] as String;

    // 1b. A historical season's facts, approved before anything is paid for.
    final blockers = HistoryGate.blockers(dir);
    if (blockers.isNotEmpty) {
      for (final b in blockers) {
        stdout.writeln('  $b');
      }
      say('history', '${blockers.length} blocker(s): fix the dossier (planning/history_dossier.json) until its checks pass, then run again');
      return exitHistory;
    }

    // 2. This machine's records against the game's files.
    final plan = AssetPlan.load('$dir/assets.manifest.json');
    if (!plan.ok) {
      plan.errors.forEach(stdout.writeln);
      say('plans', 'its manifest has errors: fix assets.manifest.json, then run again');
      return exitPlans;
    }
    final pipeline = _pipeline(plan, log: (l) => stdout.writeln('  $l'));
    pipeline.doctor(fix: true);

    final work = AssetPlan.workDirFor(seasonId);
    PipelineState state() => PipelineState.load('$work/${PipelineState.fileName}', seasonId);
    final budgetFrom = budget != null ? '--budget' : ImageBudgets.of(seasonId) != null ? ImageBudgets.file : null;
    budget ??= ImageBudgets.of(seasonId);
    final record = _record(dir)
      ..['budgetUsd'] = budget
      ..['budgetFrom'] = budgetFrom;
    _save(dir, record);
    final needed = neededPictures(plan);
    // A pilot's manifest plans only what it asked for: all of it is made.
    final toDraw = picturesOnly ? {for (final a in plan.assets) a.assetId} : needed;
    bool inGame(PipelineAsset a) => File(a.outputPath).existsSync();

    // 3. Pictures made here and not looked at.
    int review(Iterable<PipelineAsset> made) {
      final files = [for (final a in made) state().records[a.assetId]!.game!.path];
      final sheet = '$work/review/factory_${DateTime.now().toUtc().toIso8601String().replaceAll(RegExp(r'[:.]'), '-')}.png';
      Sheets.review(files, sheet);
      say('review', 'look at each picture before it goes into the game: $sheet');
      for (final (i, a) in made.indexed) {
        stdout.writeln('  ${i + 1}. ${a.assetId}: ${a.description}');
      }
      say('review', 'then: season_factory.dart reviewed $dir <assetId>... (or --all), or reject <assetId> --why <text>');
      return exitReview;
    }

    final unreviewed = [
      for (final a in plan.assets)
        if (state().statusOf(a.assetId) == AssetStatus.validated && !inGame(a) && !_reviewed(_record(dir)).contains(a.assetId)) a,
    ];
    if (unreviewed.isNotEmpty) return review(unreviewed);

    // 4. The next pictures the game shows, within the budget.
    final toMake = [for (final a in plan.assets) if (toDraw.contains(a.assetId) && !inGame(a) && state().statusOf(a.assetId) != AssetStatus.validated) a];
    if (toMake.isNotEmpty) {
      final spent = (_record(dir)['spentUsd'] as num).toDouble();
      final need = toMake.fold(0.0, (sum, a) => sum + plan.costOf(a).conservativeUsd);
      say('pictures', '${toMake.length} to make, ${ImagePricing.usd(need)} at their conservative cost (dry run); '
          '${ImagePricing.usd(spent)} of ${budget == null ? 'no budget' : ImagePricing.usd(budget)} spent');
      // The user's choice (2026-12-07): the budget is a hard ceiling checked
      // batch by batch, not the whole season's conservative cost up front, so
      // a run goes on until the money left cannot pay the next pictures.
      final costs = [for (final a in toMake) plan.costOf(a).conservativeUsd]..sort((a, b) => b.compareTo(a));
      final nextBatch = costs.take(batch).fold(0.0, (sum, c) => sum + c);
      if (pictureStop(seasonId: seasonId, budget: budget, spentUsd: spent, needUsd: budget == null ? need : nextBatch, hasKey: pipeline.studio.findKey() != null) case (final code, final why)) {
        say('budget', why);
        return code;
      }
      final left = budget! - spent;
      final before = {for (final a in toMake) a.assetId: state().statusOf(a.assetId)};
      final code = await pipeline.run(generate: true, maxBudget: left, maxCalls: batch, only: {for (final a in toMake) a.assetId});
      final runs = state().runs;
      final last = runs.isEmpty ? null : runs.last;
      final cost = (last?['spentUsd'] as num?)?.toDouble() ?? 0;
      final r = _record(dir);
      r['spentUsd'] = ((r['spentUsd'] as num).toDouble() + cost);
      (r['runs'] as List).add({'at': DateTime.now().toUtc().toIso8601String(), 'calls': last?['apiCalls'] ?? 0, 'spentUsd': cost});
      _save(dir, r);
      final made = [for (final a in toMake) if (before[a.assetId] != AssetStatus.validated && state().statusOf(a.assetId) == AssetStatus.validated) a];
      if (code == 3) return exitHistory;
      if (code == 2) {
        say('budget', 'the next picture passes what is left: nothing sent');
        if (made.isEmpty) return exitBudget;
      }
      if (code == 1) {
        say('stopped', 'an API error or a picture not readable: nothing more sent (see the lines above)');
        return made.isEmpty ? 1 : review(made);
      }
      if (made.isNotEmpty) return review(made);
    }

    // 5. Into the game.
    if (pipeline.apply(only: needed) != 0) {
      say('apply', 'a picture could not go into the game (see above)');
      return 1;
    }
    if (picturesOnly) {
      pipeline.wiring(write: true);
      say('done', 'every picture made and reviewed; the ones a screen shows are in the game. A pilot is measured and generated by hand');
      return 0;
    }
    if (nameOpening(dir) case final named?) say('opening', 'its city at night named in season.plan.json prologue.hero: $named');
    pipeline.wiring(write: true);
    sizeLines(plan.assetRoot).forEach((l) => say('size', l));

    // 6. Measured on the made pictures.
    final measure = unmeasured(dir);
    if (measure.isNotEmpty) {
      for (final (what, file) in measure) {
        // Its folder too: two cases may each have a hall_explore.webp.
        final parts = file.split('/');
        final sheet = '$work/review/grid_${parts[parts.length - 2]}_${parts.last}';
        Sheets.grid(file, sheet);
        say('measure', '$what\n           on $file: grid sheet $sheet (sha256 ${ContentHash.ofBytes(File(file).readAsBytesSync())})');
      }
      say('measure', 'write each into the plans as read off its sheet, then run again');
      return exitMeasure;
    }

    // 6b. Every case at Junior and Master: the same game, other English.
    final unwritten = levelsToWrite(dir, skeleton: true);
    if (unwritten.isNotEmpty) {
      unwritten.forEach((file, found) {
        say('levels', '$file: ${found.length} to fix');
        for (final f in found.take(5)) {
          stdout.writeln('  $f');
        }
      });
      say('levels', 'write Junior and Master for every empty line (the same meaning, answers and names; only the English; '
          'the lines written are kept), check with case_levels.dart check, read case_levels.dart review, then run again');
      return exitLevels;
    }
    say('levels', 'every case written at Rookie, Junior and Master');

    // 7. Generated into the game, registered. A historical season only with
    // every reveal approved and every puzzle's reasoning reviewed by a person.
    final beforeGame = HistoryGate.blockers(dir, game: true);
    if (beforeGame.isNotEmpty) {
      for (final b in beforeGame) {
        stdout.writeln('  $b');
      }
      say('history', '${beforeGame.length} blocker(s) before the game: fix the dossier or the levels '
          '(planning/history_dossier.json, levels.json) until its checks pass, then run again');
      return exitHistory;
    }
    final generated = generateSeason('$dir/season.plan.json', target: 'game');
    if (generated != 0) return exitGenerate;
    SeasonQuality.write(dir, SeasonQuality.run(dir));

    // 8. Checked in the app.
    if (tests) {
      for (final command in [
        ['analyze'],
        ['test', if (!fullTests) 'test/generated_seasons_test.dart'],
      ]) {
        say('check', 'flutter ${command.join(' ')}');
        final p = await Process.start('flutter', command, runInShell: true, mode: ProcessStartMode.inheritStdio);
        if (await p.exitCode != 0) {
          say('check', 'flutter ${command.first} failed: read it above, fix, run again');
          return exitTests;
        }
      }
    } else {
      say('check', 'skipped (--skip-tests): run flutter analyze and flutter test test/generated_seasons_test.dart');
    }
    final r = _record(dir);
    say('done', '$seasonId is in the game (${GameRegistry.dir}/$seasonId); pictures ${(r['spentUsd'] as num).toStringAsFixed(4)} spent by the factory');

    // 9. Its season pack made ready for the bucket (a step of its own: the
    // season stays in the game whatever happens to it).
    return preparePack(dir);
  }

  // ── season packs: the bucket ─────────────────────────────────────────

  /// `planning/factory.json` `deploy`: the season pack's way to the bucket,
  /// kept apart from making the season (a season in the game may still be
  /// `staged`, or have its upload fail, and stays in the game).
  static Map<String, dynamic>? deployOf(String dir) => (_record(dir)['deploy'] as Map?)?.cast<String, dynamic>();

  static void _deploy(String dir, Map<String, dynamic> deploy) {
    final record = _record(dir)..['deploy'] = {...deploy, 'at': DateTime.now().toUtc().toIso8601String()};
    _save(dir, record);
  }

  /// Step 9, or `packs <seasonDir>`: the app's season pack manifests written
  /// again from the pictures on disk (when they changed), then this season's
  /// pack checked (each picture readable, at its size and SHA-256), compared
  /// with what the bucket holds (read-only, over HTTPS) and its new objects
  /// staged in upload order under [stageRoot] (tool/season_packs/deploy.dart).
  /// Nothing is sent: `upload` does that, once the user approves. London
  /// ships in the app: nothing to stage. Exit 0, or [exitPacks] (the season
  /// itself untouched) with why.
  static Future<int> preparePack(
    String dir, {
    String stageRoot = 'build/season_packs',
    Future<Set<String>> Function(Map<String, int> keys)? held,
  }) async {
    void say(String step, String line) => stdout.writeln('${step.padRight(9)}$line');
    final folder = '${(PlanFiles.readJson('$dir/assets.manifest.json') as Map)['assetRoot']}'.split('/').last;
    int blocked(List<String> why) {
      why.take(20).forEach((w) => stdout.writeln('  $w'));
      if (why.length > 20) stdout.writeln('  … ${why.length - 20} more');
      _deploy(dir, {'folder': folder, 'status': 'blocked', 'why': why.take(20).toList()});
      say('packs', 'not ready for the bucket (the season is still in the game): fix the above, then season_factory.dart packs $dir');
      return exitPacks;
    }

    final packs = measureSeasonPacks();
    final source = renderManifests(packs);
    final generated = File(generatedPath);
    if (!generated.existsSync() || generated.readAsStringSync().replaceAll('\r\n', '\n') != source) {
      generated.writeAsStringSync(source);
      say('manifest', 'updated $generatedPath (the app update must carry it)');
    }
    final pack = packs.where((p) => p.folder == folder).firstOrNull;
    if (folder == bundledSeasonFolder) {
      _deploy(dir, {'folder': folder, 'status': 'in_app', if (pack != null) 'version': pack.version});
      say('packs', '$folder ships in the app: nothing for the bucket');
      return 0;
    }
    if (pack == null) return blocked(['no pictures under assets/seasons/$folder']);
    if (!File('lib/core/assets/season_pack_bundle.dart').readAsStringSync().contains("'$folder'")) {
      return blocked(['the app has no SeasonPack for $folder: add it to SeasonPack.all (lib/core/assets/season_pack_bundle.dart)']);
    }
    final stage = await stagePack(pack, stageRoot: stageRoot, held: held);
    if (!stage.ok) return blocked(stage.problems);
    _deploy(dir, {
      'folder': folder,
      'version': pack.version,
      'status': stage.nothingToSend ? 'deployed' : 'staged',
      'files': pack.files.length,
      'newPictures': stage.newPictures,
      'newBytes': stage.newBytes,
      'newManifest': stage.newManifest,
      'stageDir': stage.stageDir,
    });
    say('packs', '$folder v${pack.version}: ${pack.files.length} pictures, ${stage.held} held by the bucket already');
    if (stage.nothingToSend) {
      say('packs', 'the bucket holds all of it: nothing to upload');
    } else {
      say('packs', 'to upload: ${stage.newPictures} new pictures (${stage.newBytes} bytes)'
          '${stage.newManifest ? ' and its manifest ${pack.objectKey}' : ''}; staged in ${stage.stageDir}');
      say('packs', 'nothing sent: ask the user to approve, then season_factory.dart upload $dir --approved');
    }
    say('app', 'the next app update must carry ${GameRegistry.dir}/${(PlanFiles.readJson('$dir/season.plan.json') as Map)['seasonId']} '
        'and $generatedPath: the app downloads only the version it is built with');
    return 0;
  }

  /// `upload <seasonDir> [--approved]`: the staged pack ([preparePack]) put
  /// in the bucket, pictures first and the manifest last, each then read
  /// back over HTTPS (200, size, SHA-256). Without [approved]: what would be
  /// sent, nothing sent. Nothing in the bucket is ever removed. A failure
  /// leaves the season in the game and the stage in place (run it again).
  static Future<int> upload(
    String dir, {
    required bool approved,
    PutObject put = wranglerPut,
    Future<List<String>> Function(String stageDir)? verify,
  }) async {
    void say(String step, String line) => stdout.writeln('${step.padRight(9)}$line');
    final d = deployOf(dir);
    final status = d?['status'];
    if (status == 'deployed' || status == 'in_app') {
      say('upload', 'nothing to upload: ${d!['folder']} is $status');
      return 0;
    }
    if (d == null || !const {'staged', 'upload_failed', 'verify_failed'}.contains(status)) {
      say('upload', 'nothing staged (${status ?? 'no pack prepared'}): season_factory.dart packs $dir first');
      return exitPacks;
    }
    final stageDir = d['stageDir'] as String;
    final problems = Directory(stageDir).existsSync() ? checkStage(stageDir) : ['$stageDir is gone'];
    if (problems.isNotEmpty) {
      for (final p in problems) {
        stdout.writeln('  $p');
      }
      say('upload', 'the stage is not as prepared: season_factory.dart packs $dir again');
      return exitPacks;
    }
    final objects = readStage(stageDir);
    say('upload', '${d['folder']} v${d['version']}: ${objects.length} objects, ${objects.fold(0, (s, o) => s + o.bytes)} bytes to $packBucket '
        '(pictures first, the manifest last)');
    if (!approved) {
      say('upload', 'nothing sent: the user approves first, then season_factory.dart upload $dir --approved');
      return 0;
    }
    _deploy(dir, {...d, 'status': 'uploading'});
    final sent = await uploadStage(stageDir, put: put, skip: status == 'upload_failed' ? (d['sent'] as int? ?? 0) : 0);
    if (sent.failed != null) {
      _deploy(dir, {...d, 'status': 'upload_failed', 'sent': sent.sent, 'failedKey': sent.failed});
      say('upload', '${sent.sent} sent, then ${sent.failed} failed: the season stays in the game; run upload again '
          '(what is held already is not sent twice by packs)');
      return exitPacks;
    }
    final wrong = await (verify ?? (s) => verifyLive(Uri.parse(packPublicUrl), s))(stageDir);
    if (wrong.isNotEmpty) {
      wrong.take(20).forEach((w) => stdout.writeln('  $w'));
      _deploy(dir, {...d, 'status': 'verify_failed', 'sent': sent.sent, 'why': wrong.take(20).toList()});
      say('verify', 'the bucket does not serve what was sent: run upload again');
      return exitPacks;
    }
    _deploy(dir, {...d, 'status': 'deployed', 'sent': sent.sent, 'verified': 'HTTPS 200, size and SHA-256 of every object'});
    say('upload', '${sent.sent} objects sent and read back over HTTPS: ${d['folder']} v${d['version']} deployed');
    return 0;
  }
}

/// Each season's image budget in US dollars, kept in [file] (in Git): a
/// season with a line is drawn by the factory within it without asking; a
/// season without one is asked about once, before any paid call
/// ([SeasonFactory.exitBudgetUnset]).
abstract final class ImageBudgets {
  static const file = 'content_pipeline/image_budgets.json';

  /// [seasonId]'s budget, or null when none is set (or the file is missing).
  static double? of(String seasonId, {String path = file}) {
    final f = File(path);
    if (!f.existsSync()) return null;
    final seasons = (jsonDecode(f.readAsStringSync()) as Map)['seasons'];
    final entry = seasons is Map ? seasons[seasonId] : null;
    final usd = entry is Map ? entry['usd'] : null;
    if (usd == null) return null;
    if (usd is! num || usd < 0) throw FormatException('$path: $seasonId usd must be a number, 0 or more', usd);
    return usd.toDouble();
  }
}
