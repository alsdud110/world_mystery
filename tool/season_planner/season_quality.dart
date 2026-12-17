import 'dart:convert';
import 'dart:io';

import '../season_gen/case_levels.dart';
import '../season_gen/clue_graph_check.dart';
import '../season_gen/generate_case.dart';
import '../season_gen/history_dossier.dart';
import '../season_gen/json_schema_lite.dart';
import '../season_gen/plan_check.dart';
import '../season_gen/plan_files.dart';
import '../season_gen/plan_ids.dart';
import '../season_gen/plan_models.dart';
import '../season_gen/play_check.dart';
import '../season_gen/puzzle_selection_check.dart';
import '../season_gen/validate_plan.dart' show check;
import 'asset_manifest.dart';
import 'english_check.dart';
import 'finding.dart';
import 'puzzle_selection.dart';
import 'story_bible.dart';

/// What a season's plans are worth, once checked whole (STEP 3-11).
class QualityReport {
  QualityReport(this.seasonId, this.findings, this.summary, {this.selection});

  final String seasonId;
  final List<Finding> findings;
  final Map<String, Object?> summary;

  /// A historical season's `planning/puzzle_selection.json` (Puzzle Engine
  /// 2.0 STEP 1): each mission's puzzle as the rules choose it, why, and
  /// what its checks found. Null in the standard mode.
  final Map<String, Object?>? selection;

  int count(Level level) => findings.where((f) => f.level == level).length;
  bool get hasErrors => count(Level.error) > 0;

  /// The pictures the generator still waits for (season places not on disk).
  int get picturesPending => findings.where((f) => f.code == 'image_pending').length;

  /// As `planning/quality_report.json` keeps it: the same plans always make
  /// the same report (no time, no machine), so it changes only with them.
  Map<String, Object?> toJson() => {
    'schemaVersion': 1,
    'seasonId': seasonId,
    'tool': 'tool/season_planner/plan_season.dart check',
    'counts': {'ERROR': count(Level.error), 'WARNING': count(Level.warning), 'INFO': count(Level.info)},
    'summary': summary,
    'findings': [for (final f in findings) f.toJson()],
  };
}

/// Checks a season's folder whole: the plans as `season_gen` checks them
/// (schema, structure, puzzle selection, clue graph, `PlayCheck`), the real
/// generator run on them in memory, then what only a whole season shows —
/// twelve cases, the people and places they name, the story bible, the
/// pictures' manifest and the English.
///
/// A place's picture not on disk is never an error here: it is `image_pending`
/// (INFO), the one thing the generator may still wait for. Anything else the
/// generator refuses is an ERROR. Nothing here writes a file, calls an API
/// or reads an image beyond whether it is there.
abstract final class SeasonQuality {
  static const _cities = ['london', 'paris', 'big ben', 'eiffel', 'montmartre', 'thames', 'seine'];
  static final _title = RegExp(r"\b(Mr|Mrs|Ms|Dr|Signor|Signora|Professor|Director|Nonna|Inspector)\.? ([A-Z][a-z]+)");

  static const _choiceTypes = {'multipleChoice', 'imageChoice', 'canvasChoice'};
  static const _wordTypes = {'wordInput', 'letterLock'};

  /// [seasonDir]: `content_pipeline/seasons/<seasonId>`. [root]: the
  /// repository (pictures, schemas). The report of everything found.
  static QualityReport run(String seasonDir, {String root = '.', String? schemaDir}) {
    final dir = seasonDir.replaceAll(r'\', '/').replaceAll(RegExp(r'/$'), '');
    final out = Findings();
    final schemas = SchemaSet.load(schemaDir ?? '$root/tool/season_gen/schema');
    final seasonPath = '$dir/season.plan.json';
    final summary = <String, Object?>{};

    // 1. The season plan.
    if (!File(seasonPath).existsSync()) {
      out.error('season_plan_missing', seasonPath, 'no season plan', source: Source.plan);
      return QualityReport('?', out.all, summary);
    }
    final seasonCheck = check(seasonPath, schemas);
    for (final e in seasonCheck.errors) {
      out.error('plan', 'season.plan.json', e, source: Source.plan);
    }
    final SeasonPlan season;
    try {
      season = PlanFiles.loadSeasonPlan(seasonPath);
    } on PlanFormatException catch (e) {
      out.error('plan', 'season.plan.json ${e.path}', e.message, source: Source.plan);
      return QualityReport('?', out.all, summary);
    }
    if (seasonCheck.errors.isNotEmpty) return QualityReport(season.seasonId, out.all, summary);

    // 2. Twelve cases, each in its folder.
    final plans = <CasePlan>[];
    final paths = <String, String>{};
    final folders = Directory('$dir/cases').existsSync()
        ? [for (final d in Directory('$dir/cases').listSync().whereType<Directory>()) d.uri.pathSegments.where((s) => s.isNotEmpty).last]
        : <String>[];
    for (final f in folders) {
      if (!season.caseIds.contains(f)) out.error('case_not_in_season', 'cases/$f', 'not a case of ${season.seasonId}', source: Source.season);
    }
    for (final id in season.caseIds) {
      final path = '$dir/cases/$id/case.plan.json';
      if (!File(path).existsSync()) {
        out.error('case_missing', 'cases/$id', 'no case.plan.json: the season has ${season.plannedCases} cases', source: Source.season);
        continue;
      }
      paths[id] = path;
      final r = check(path, schemas, season: season);
      for (final e in r.errors) {
        out.error(_codeOf(e, 'plan'), 'cases/$id', e, source: Source.plan);
      }
      for (final w in r.warnings) {
        out.warning(_codeOf(w, 'plan'), 'cases/$id', w, source: Source.plan);
      }
      if (r.casePlan case final c?) {
        if (c.caseId != id) {
          out.error('case_misplaced', 'cases/$id', 'its caseId is ${c.caseId}', source: Source.season);
        } else {
          plans.add(c);
        }
      }
    }

    // 3. The season's clues and puzzles across cases (as validate_plan --season).
    if (PlanCheck.season(season).isEmpty && plans.isNotEmpty) {
      final clues = ClueGraphCheck.season(season, plans);
      for (final i in clues.issues.where((i) => i.acrossCases)) {
        (i.isError ? out.error : out.warning)(i.code, 'cases/${i.caseId} ${i.path}', i.message, source: Source.plan);
      }
    }
    for (final i in PuzzleSelectionCheck.season(plans)) {
      out.warning(i.code, i.path, i.message, source: Source.plan);
    }

    // 4. What the generator needs of each case; a picture not made yet apart.
    final pendingPlaces = <String>{};
    for (final c in plans) {
      for (final i in PlayCheck.casePlan(c, season, root: root)) {
        if (i.code == 'place_file_missing') {
          if (pendingPlaces.add(i.path)) out.info('image_pending', 'season.plan.json ${i.path}', '${i.message}: a picture still to be made (assets.manifest.json)', source: Source.play);
        } else if (i.code == PlayCheck.storyPictureMissing) {
          // A talk's or an ending's face (STEP 3-15A): the case is made without it.
          out.info('story_picture_pending', 'cases/${c.caseId} ${i.path}', '${i.message} (assets.manifest.json)', source: Source.play);
        } else if (i.code == 'asset_file_missing') {
          // A puzzle's picture (STEP 3-13): the generator waits for it as for a place's.
          if (pendingPlaces.add('cases/${c.caseId} ${i.path}')) {
            out.info('image_pending', 'cases/${c.caseId} ${i.path}', '${i.message} (assets.manifest.json)', source: Source.play);
          }
        } else {
          out.error(i.code, '${i.inSeason ? 'season.plan.json' : 'cases/${c.caseId}'} ${i.path}', i.message, source: Source.play);
        }
      }
    }

    // 5. The season's own rules: people, places, puzzles, words.
    _people(season, plans, out);
    _prologue(season, out);
    _puzzles(plans, out);
    _clueDistance(season, plans, out);
    _placePictures(season, plans, out);
    _blankLength(season, plans, out);
    _play(plans, out);
    _story(plans, out);
    // A timeline's one order is checked (PlayCheck: TimelineRules); whether a
    // player reads their way to it is a person's reading.
    for (final c in plans) {
      for (final m in c.allMissions) {
        if (m.puzzle.engineTable == 'timelines') {
          out.info('timeline_reasoning_review', 'cases/${c.caseId} ${m.missionId}',
              'its one order is checked; whether its words lead a player there is a person\'s reading (englishReview)',
              source: Source.puzzle);
        }
      }
    }
    EnglishCheck.check(plans, out);

    // 6. The story bible and the pictures.
    final biblePath = '$dir/${StoryBible.path}';
    summary['bible'] = File(biblePath).existsSync()
        ? StoryBible.check(_json(biblePath, out), season, plans, out)
        : (() {
            out.error('bible_missing', StoryBible.path, 'no story bible', source: Source.bible);
            return null;
          })();
    final manifestPath = '$dir/${AssetManifest.fileName}';
    summary['assets'] = File(manifestPath).existsSync()
        ? AssetManifest.check(_json(manifestPath, out), season, plans, out, root: root)
        : (() {
            out.error('asset_manifest_missing', AssetManifest.fileName, 'no asset manifest', source: Source.assets);
            return null;
          })();

    if (summary['assets'] != null) _evidencePictures(season, plans, _json(manifestPath, out), out);

    // 6b. A historical season's dossier (brief.json's `mode`; never in the standard mode).
    Map<String, Object?>? selection;
    try {
      if (SeasonMode.of(dir) == SeasonMode.historicalFictionMystery) {
        final history = HistoryDossier.check(dir, season, paths);
        for (final i in history.issues) {
          switch (i.level) {
            case HistoryLevel.error:
              out.error(i.code, i.where, i.message, source: Source.history);
            case HistoryLevel.pending:
              out.info(i.code, i.where, i.message, source: Source.history);
          }
        }
        summary['history'] = history.summary;
        // 6c. Each mission's puzzle as the rules choose it (STEP 1).
        selection = _selection(dir, season, plans, paths, history, schemas, root, out);
      }
    } on FormatException catch (e) {
      out.error('season_mode_unknown', SeasonMode.briefPath, e.message, source: Source.history);
    }

    // 7. The real generator, in memory, once the plans hold.
    summary['generator'] = _generator(seasonPath, season, plans, paths, root, schemaDir ?? '$root/tool/season_gen/schema', out);

    summary.addAll(_counts(season, plans));
    summary['picturesPending'] = pendingPlaces.length;
    summary['apiCalls'] = 0;
    return QualityReport(season.seasonId, out.all, summary, selection: selection);
  }

  static String _codeOf(String line, String fallback) => RegExp(r'\[([a-z_]+)\]').firstMatch(line)?[1] ?? fallback;

  static Object? _json(String path, Findings out) {
    try {
      return jsonDecode(File(path).readAsStringSync());
    } on FormatException catch (e) {
      out.error('json_invalid', path, 'not JSON: ${e.message}');
      return null;
    }
  }

  /// The people and places a case names: of the season, after they come in,
  /// and no name of another season's story.
  static void _people(SeasonPlan season, List<CasePlan> plans, Findings out) {
    final order = season.caseIds;
    final people = {for (final c in season.characters) c.charId: c};
    final names = <String>{
      for (final c in season.characters) ...c.name.replaceAll('.', '').split(' ').where((w) => w.length > 2),
    };
    final city = season.city.toLowerCase();
    for (final c in plans) {
      for (final (i, id) in c.characters.indexed) {
        final p = people[id];
        if (p != null && order.indexOf(c.caseId) < order.indexOf(p.firstCase)) {
          out.error('character_before_first_case', 'cases/${c.caseId} \$.characters[$i]', '$id comes in at ${p.firstCase}', source: Source.season);
        }
      }
      for (final (path, text) in EnglishCheck.texts(c)) {
        for (final m in _title.allMatches(text)) {
          if (!names.contains(m[2])) {
            out.warning('story_unknown_name', 'cases/${c.caseId} $path', '"${m[0]}" is no character of season.plan.json', source: Source.season);
          }
        }
        final lower = text.toLowerCase();
        for (final other in _cities) {
          if (!city.contains(other) && lower.contains(other)) {
            out.warning('story_other_season', 'cases/${c.caseId} $path', '"$other": another season\'s story', source: Source.season);
          }
        }
      }
    }
  }

  /// A clue is used in its own case or the very next one (the user,
  /// 2026-12-07; PLAYBOOK standing rule 2). Seasons before 8 shipped under
  /// older rules and are left as they are.
  static void _clueDistance(SeasonPlan season, List<CasePlan> plans, Findings out) {
    if (season.number < 8) return;
    final order = season.caseIds;
    for (final c in plans) {
      final at = order.indexOf(c.caseId);
      for (final m in c.allMissions) {
        for (final i in m.clueInputs) {
          final from = order.indexOf(PlanIds.caseOfChild(i.ref) ?? '');
          if (from >= 0 && at - from > 1) {
            out.error('clue_too_far', 'cases/${c.caseId} ${m.missionId}', '${i.ref} is ${at - from} cases back: give it again in this case or the one before', source: Source.season);
          }
        }
      }
    }
  }

  /// Missions in different places show different place pictures: one
  /// `placeId` is always one place name (the user, 2026-12-07; PLAYBOOK
  /// standing rule 7). Seasons before 8 are left as they are.
  static void _placePictures(SeasonPlan season, List<CasePlan> plans, Findings out) {
    if (season.number < 8) return;
    final names = <String, Map<String, String>>{};
    for (final c in plans) {
      for (final m in c.allMissions) {
        if (m.play?.location case final name?) (names[m.placeId] ??= {}).putIfAbsent(name, () => m.missionId);
      }
    }
    for (final MapEntry(key: place, value: byName) in names.entries) {
      if (byName.length < 2) continue;
      out.error('place_picture_shared', place, '${byName.length} places share its picture (${byName.entries.map((e) => '${e.key}: ${e.value}').join(', ')}): give each place its own', source: Source.season);
    }
  }

  /// A typed answer's blank (`play.prompt`'s run of `_`) has one `_` per
  /// letter of the answer, so its length never misleads; so does a blank
  /// for it in the mission's other lines (question, letter, hints, wrong-answer
  /// lines) (the user, 2026-12-07 and 2026-12-18; PLAYBOOK standing rule 9).
  static void _blankLength(SeasonPlan season, List<CasePlan> plans, Findings out) {
    for (final c in plans) {
      for (final m in c.allMissions) {
        final w = m.play;
        if (w == null || !_wordTypes.contains(m.puzzle.missionType)) continue;
        final want = m.puzzle.answerSpec.answer.replaceAll(RegExp('[^A-Za-z0-9]'), '').length;
        final lines = {
          'prompt': w.prompt, 'question': w.question, 'letter': w.letter, 'orderFeedback': w.orderFeedback,
          for (final (i, h) in w.hints.indexed) 'hints[$i]': h,
          for (final e in w.feedback.entries) 'feedback[${e.key}]': e.value,
        };
        for (final MapEntry(:key, :value) in lines.entries) {
          final blanks = RegExp(r'_{2,}').allMatches(value ?? '').map((b) => b.group(0)!.length).toList();
          // One blank for the word, or one per word of it ("UNDER ___ ___": BIG BEN).
          if (blanks.isEmpty || blanks.length == 1 && blanks.single == want || blanks.reduce((a, b) => a + b) == want) continue;
          out.error('blank_length', 'cases/${c.caseId} ${m.missionId} play.$key', 'its blank has ${blanks.join('+')} _ but the answer ${m.puzzle.answerSpec.answer} has $want letters', source: Source.puzzle);
        }
      }
    }
  }

  /// Every evidence card has its own made picture (an asset whose `subject`
  /// is its id), never the ink-icon fallback (the user, 2026-12-07; PLAYBOOK
  /// standing rule 6). Seasons before 8 are left as they are.
  static void _evidencePictures(SeasonPlan season, List<CasePlan> plans, Object? manifest, Findings out) {
    if (season.number < 8 || manifest is! Map) return;
    final subjects = {for (final a in manifest['assets'] as List? ?? const []) if (a is Map) '${a['subject']}'};
    for (final c in plans) {
      for (final m in c.allMissions) {
        final id = m.clueOutputs.evidence;
        if (!subjects.contains(id)) {
          out.error('evidence_picture_missing', 'cases/${c.caseId} ${m.missionId}', '$id has no picture of its own (an asset with subject $id)', source: Source.assets);
        }
      }
    }
  }

  /// Each puzzle's answer, wrong answers and hints.
  static void _puzzles(List<CasePlan> plans, Findings out) {
    // As `AnswerChecker.normalize`: Hangul kept.
    String norm(String s) => s.toUpperCase().replaceAll(RegExp(r'[^A-Z0-9\u3131-\u318E\uAC00-\uD7A3]'), '');
    for (final c in plans) {
      for (final (i, m) in c.allMissions.indexed) {
        final at = 'cases/${c.caseId} ${m.isFinal ? r'$.final' : '\$.missions[$i]'}';
        final p = m.puzzle;
        final a = p.answerSpec;
        final w = m.play;
        if (a.answer.trim().isEmpty) out.error('answer_missing', '$at.puzzle.answerSpec.answer', 'no answer', source: Source.puzzle);
        if (_choiceTypes.contains(p.missionType)) {
          for (final (j, o) in a.options.indexed) {
            if (o.id != a.answer && (o.feedback == null || o.feedback!.trim().isEmpty)) {
              out.error('feedback_missing', '$at.puzzle.answerSpec.options[$j]', '"${o.label}" is wrong, and says nothing to think again with', source: Source.puzzle);
            }
          }
        } else if (p.missionType == 'spotDifferences') {
          // Changes found: a tap on none is never wrong, and says its scene's own line (`play.compare.missLine`).
        } else if (w != null && w.feedback.isEmpty && w.orderFeedback == null) {
          out.warning('feedback_missing', '$at.play', 'no wrong-answer line (feedback, orderFeedback): only the game\'s own', source: Source.puzzle);
        }
        if (w == null) continue;
        if (w.hints.length < PlayCheck.maxHints) {
          out.info('hint_single', '$at.play.hints', 'one hint: a second, closer one helps a stuck reader', source: Source.puzzle);
        }
        // A hint never says the answer itself.
        final answers = <String>{
          if (_wordTypes.contains(p.missionType)) ...[a.answer, ...a.acceptedAnswers].map(norm),
          if (_choiceTypes.contains(p.missionType)) ...[for (final o in a.options) if (o.id == a.answer) norm(o.label)],
        }..removeWhere((s) => s.length < 3);
        for (final (j, h) in w.hints.indexed) {
          final words = norm(h);
          for (final ans in answers) {
            if (words.contains(ans)) {
              out.warning('hint_reveals_answer', '$at.play.hints[$j]', 'the hint says the answer ($ans)', source: Source.puzzle);
            }
          }
        }
        // Wrong-answer lines are for wrong answers.
        for (final key in w.feedback.keys) {
          if ([a.answer, ...a.acceptedAnswers].map(norm).contains(norm(key))) {
            out.error('feedback_for_answer', '$at.play.feedback.$key', 'a wrong-answer line for the right answer', source: Source.puzzle);
          }
        }
      }
    }
  }

  /// How the season is played, as a whole (STEP 3-13): not reading alone.
  /// No quota per kind: the story chooses (PLAYBOOK §2); a season with no
  /// mission on pictures, or a case all of one kind, is said.
  /// The season's opening (`prologue`): every scene written, four kinds of
  /// trouble each with its picture, the mood only — never one of its people.
  /// Its city at night (`hero`) is named by the factory once made.
  static void _prologue(SeasonPlan season, Findings out) {
    const at = r'season.plan.json $.prologue';
    final p = season.prologue;
    if (p == null) {
      out.error('prologue_missing', at, 'the season opens with its opening: city, four cases, separate, question, bigger, promise, '
          'firstCase {picture, line} and four pieces (pictures of the manifest)', source: Source.season);
      return;
    }
    if (p.city == null || p.question == null || p.bigger == null || p.separate.isEmpty || p.promise.isEmpty || p.firstCase == null) {
      out.error('prologue_words_missing', at, 'city, separate, question, bigger, promise and firstCase are all written', source: Source.season);
    }
    if (p.cases.length != 4) out.error('prologue_words_missing', '$at.cases', '${p.cases.length} kinds of trouble, not 4', source: Source.season);
    if (p.pieces.length != p.cases.length) {
      out.error('prologue_pictures_missing', '$at.pieces', '${p.pieces.length} pictures for ${p.cases.length} kinds of trouble: one each', source: Source.season);
    }
    final names = {
      for (final c in season.characters) ...c.name.replaceAll('.', '').toLowerCase().split(' ').where((w) => w.length > 2),
    };
    for (final line in p.lines) {
      final words = line.toLowerCase().split(RegExp(r'[^a-z]+'));
      for (final n in names.where(words.contains)) {
        out.warning('prologue_names_someone', at, '"$line" names $n: the opening tells the mood only', source: Source.season);
      }
    }
  }

  static void _play(List<CasePlan> plans, Findings out) {
    if (plans.isEmpty) return;
    final onPictures = [for (final c in plans) for (final m in c.allMissions) if (PlayCheck.pictured.contains(m.puzzle.paletteId)) m.missionId];
    if (onPictures.isEmpty) {
      out.warning('season_play_text_only', 'season',
          'every mission is read and answered: no look round, search, talk with witnesses or picture choice (tool/season_gen/GAMEPLAY_CATALOG.md)',
          source: Source.puzzle);
    }
    for (final c in plans) {
      final kinds = {for (final m in c.allMissions) m.puzzle.paletteId};
      if (kinds.length == 1) out.warning('case_play_one_kind', 'cases/${c.caseId}', 'every mission is ${kinds.single}', source: Source.puzzle);
    }
  }

  /// The story around the puzzles (STEP 3-13B), where a case has it: each
  /// Discovery Moment says what this mission found (never the success line
  /// again, never another mission's words), and a talk's person speaks.
  /// Nothing asks for a talk or a discovery: the story chooses where.
  static void _story(List<CasePlan> plans, Findings out) {
    final titles = <String, String>{};
    for (final c in plans) {
      for (final (i, m) in c.allMissions.indexed) {
        final at = 'cases/${c.caseId} ${m.isFinal ? r'$.final' : '\$.missions[$i]'}.play';
        final w = m.play;
        if (w == null) continue;
        if (w.discovery case final d?) {
          final key = d.title.trim().toLowerCase();
          if (w.successMessage?.trim().toLowerCase() == key) {
            out.warning('story_discovery_generic', '$at.discovery.title', 'the success line again: say what was found', source: Source.play);
          }
          if (titles[key] case final first?) {
            out.warning('story_discovery_repeated', '$at.discovery.title', '"${d.title}" is $first\'s too: each discovery says its own find', source: Source.play);
          } else {
            titles[key] = m.missionId;
          }
        }
        if (w.talk case final t?) {
          for (final (part, p) in [('before', t.before), ('after', t.after)]) {
            if (p != null && !p.lines.any((l) => l.by == TalkBy.speaker)) {
              out.warning('story_talk_silent', '$at.talk.$part', '${t.speaker} says nothing in the talk: their own words, or no talk', source: Source.play);
            }
          }
        }
      }
    }
  }

  /// The real generator, in memory: `CaseGenerator.sandbox` on the case
  /// plans (nothing written), and each case's game JSON. Its only failures
  /// allowed are the pictures not made yet.
  static Map<String, Object?> _generator(String seasonPath, SeasonPlan season, List<CasePlan> plans, Map<String, String> paths,
      String root, String schemaDir, Findings out) {
    if (out.all.any((f) => f.isError) || plans.length != season.caseIds.length) {
      out.info('generator_skipped', 'generate_season', 'not run: the plans have errors to fix first', source: Source.generator);
      return {'run': false};
    }
    for (final c in plans) {
      try {
        final json = CaseGenerator.episodeJson(c);
        if ((json['missions'] as List).length != c.missions.length) throw StateError('missions lost');
      } on Object catch (e) {
        out.error('generator_episode', 'cases/${c.caseId}', 'its game JSON cannot be made: $e', source: Source.generator);
      }
    }
    try {
      final made = CaseGenerator.sandbox(seasonPath: seasonPath, casePaths: [for (final id in season.caseIds) paths[id]!], root: root, schemaDir: schemaDir, staticOnly: true);
      out.info('generator_ok', 'generate_season', '${made.files.length} files made in memory (nothing written)', source: Source.generator);
      return {'run': true, 'compatible': true, 'files': made.files.length, 'blockedByPictures': 0};
    } on GenerateFailure catch (e) {
      final errors = [for (final l in e.lines) if (l.trimLeft().startsWith('error')) l.trim()];
      bool waits(String l) => l.contains('[place_file_missing]') || l.contains('[asset_file_missing]');
      final pictures = errors.where(waits).length;
      final other = errors.where((l) => !waits(l)).toList();
      for (final l in other) {
        out.error('generator', 'generate_season', l, source: Source.generator);
      }
      if (other.isEmpty) {
        final puzzles = errors.where((l) => l.contains('[asset_file_missing]')).length;
        final what = puzzles == 0 ? '$pictures place pictures' : '${pictures - puzzles} place and $puzzles puzzle pictures';
        out.info('generator_waits_for_pictures', 'generate_season',
            'every check of the generator passes but one: $what are not on disk yet', source: Source.generator);
      }
      return {'run': true, 'compatible': other.isEmpty, 'blockedByPictures': pictures, 'otherFailures': other.length};
    }
  }

  static Map<String, Object?> _counts(SeasonPlan season, List<CasePlan> plans) {
    final byKind = <String, int>{};
    final finals = <String, int>{};
    var crossCase = 0, recalls = 0, links = 0;
    for (final c in plans) {
      for (final m in c.allMissions) {
        final k = m.puzzle.paletteId ?? 'none';
        byKind[k] = (byKind[k] ?? 0) + 1;
        if (m.isFinal) finals[k] = (finals[k] ?? 0) + 1;
        for (final i in m.clueInputs) {
          if (PlanIds.caseOfChild(i.ref) != c.caseId) crossCase++;
          if (i.use == ClueUse.recall) recalls++;
          if (i.use == ClueUse.evidenceLink) links++;
        }
      }
    }
    return {
      'cases': plans.length,
      'plannedCases': season.plannedCases,
      'acts': season.acts.length,
      'missions': plans.fold<int>(0, (n, c) => n + c.missions.length),
      'finals': plans.length,
      'puzzlesByKind': byKind,
      'puzzlesOnPictures': [for (final MapEntry(:key, :value) in byKind.entries) if (PlayCheck.pictured.contains(key)) value].fold<int>(0, (s, n) => s + n),
      'finalsByKind': finals,
      'crossCaseClueInputs': crossCase,
      'recallSteps': recalls,
      'evidenceLinks': links,
      'characters': season.characters.length,
      'locations': season.locations.length,
      'places': season.places.length,
    };
  }

  /// Writes [report] to `<seasonDir>/planning/quality_report.json`, whole
  /// (beside it first, then moved over it).
  /// The puzzle each mission of a historical season is played on, as
  /// [PuzzleSelector] chooses it, against the plan's own; each with what its
  /// checks found (`PlayCheck`: one answer, playable; the levels: the same
  /// game at each) and what a person still reads. A mission no puzzle fits,
  /// a choice its words do not call for, a kind past a third of the season
  /// or a case played with no hands-on puzzle is said, never fixed here.
  static Map<String, Object?> _selection(
    String dir,
    SeasonPlan season,
    List<CasePlan> plans,
    Map<String, String> paths,
    HistoryReport history,
    SchemaSet schemas,
    String root,
    Findings out,
  ) {
    final ordered = [for (final id in season.caseIds) ...plans.where((p) => p.caseId == id)];
    final dossier = File('$dir/${HistoryDossier.path}');
    Object? json;
    try {
      json = dossier.existsSync() ? jsonDecode(dossier.readAsStringSync()) : null;
    } on FormatException {
      json = null; // the dossier's own check says why
    }
    final statements = {for (final MapEntry(:key, :value) in HistoryDossier.factsOf(json).entries) key: '${value['statement'] ?? ''}'};
    final facts = <String, Map<String, String>>{
      if (json is Map && json['cases'] is List)
        for (final c in (json['cases'] as List).whereType<Map>())
          for (final p in (c['puzzles'] is List ? c['puzzles'] as List : const []).whereType<Map>())
            if (p['puzzleId'] is String)
              p['puzzleId'] as String: {
                for (final id in (p['factIds'] is List ? p['factIds'] as List : const []).whereType<String>()) id: statements[id] ?? '',
              },
    };
    final picks = PuzzleSelector.select(ordered, facts: facts);
    final total = picks.length;
    final cap = (total / 3).ceil();
    final planned = <String, int>{};
    for (final x in picks) {
      if (x.planned case final id?) planned[id] = (planned[id] ?? 0) + 1;
    }

    final missions = <Map<String, Object?>>[];
    for (final c in ordered) {
      final play = PlayCheck.casePlan(c, season, root: root).where((i) => i.blocking && !i.inSeason).toList();
      final levelsFile = File(CaseLevels.pathFor(paths[c.caseId]!));
      final levels = levelsFile.existsSync() ? CaseLevels.checkCase(paths[c.caseId]!, season, schemas, root: root) : null;
      final mine = picks.where((x) => x.caseId == c.caseId).toList();
      if (!mine.any((x) => PuzzleSelector.handsOn.contains(x.planned))) {
        out.warning('puzzle_case_no_hands_on', 'cases/${c.caseId}', 'no puzzle of the case is played with the hands (CLAUDE.md §20): ${mine.map((x) => x.planned).join(', ')}',
            source: Source.puzzle);
      }
      for (final (i, x) in mine.indexed) {
        final at = i == c.missions.length ? r'$.final' : '\$.missions[$i]';
        final where = 'cases/${c.caseId} $at';
        final ids = [for (final k in x.candidates) k.paletteId];
        if (x.selected == null) {
          out.warning('puzzle_selection_none', where, '${x.missionId}: ${x.reason}', source: Source.puzzle);
        } else if (!ids.contains(x.planned)) {
          out.warning('puzzle_selection_unmatched', where,
              '${x.missionId} is planned as ${x.planned}, which its words do not call for (${ids.join(', ')}; chosen: ${x.selected})', source: Source.puzzle);
        } else if (x.planned != x.selected) {
          out.info('puzzle_selection_alternative', where, '${x.missionId}: planned ${x.planned}, the rules chose ${x.selected} (${x.reason})', source: Source.puzzle);
        }
        final problems = [for (final p in play) if (p.path.startsWith(at)) '$p'];
        missions.add({
          ...x.toJson(),
          'checks': {
            'answerAndPlay': problems.isEmpty ? 'pass' : problems,
            'levels': levels == null ? 'not written' : (levels.isEmpty ? 'pass' : levels),
          },
          'personReview': [
            PuzzleSelector.reviewOf(x.planned),
            for (final i in history.issues)
              if (i.target == x.missionId && i.level == HistoryLevel.pending) '[${i.code}] ${i.message}',
          ],
        });
      }
    }
    for (final MapEntry(key: id, value: n) in planned.entries) {
      if (n > cap) out.warning('puzzle_type_overused', 'season', '$id plays $n of $total puzzles: a third at most ($cap)', source: Source.puzzle);
    }
    return {
      'schemaVersion': 1,
      'seasonId': season.seasonId,
      'tool': 'tool/season_planner/plan_season.dart check (PuzzleSelector)',
      'rules': {
        'byTrait': {for (final MapEntry(:key, :value) in PuzzleSelector.byTrait.entries) key.name: value},
        'onlyGeneratable': PlayCheck.generatable.keys.toList(),
        'atMostShare': '1/3',
      },
      'counts': {'planned': planned, 'selected': {for (final id in {for (final x in picks) ?x.selected}) id: picks.where((x) => x.selected == id).length}},
      'missions': missions,
    };
  }

  static String write(String seasonDir, QualityReport report) {
    if (report.selection case final s?) {
      final part = File('$seasonDir/${PuzzleSelector.fileName}.part')..parent.createSync(recursive: true);
      part.writeAsStringSync(PlanFiles.encode(s), flush: true);
      part.renameSync('$seasonDir/${PuzzleSelector.fileName}');
    }
    final path = '$seasonDir/planning/quality_report.json';
    final part = File('$path.part')..parent.createSync(recursive: true);
    part.writeAsStringSync(PlanFiles.encode(report.toJson()), flush: true);
    part.renameSync(path);
    return path;
  }
}
