import 'package:flutter/foundation.dart';

import 'difficulty.dart';
import 'mission.dart';
import 'season.dart' show SeasonIds;

@immutable
class Episode {
  const Episode({
    required this.id,
    required this.number,
    required this.title,
    required this.synopsis,
    required this.objectives,
    required this.intro,
    required this.missions,
    required this.finalMission,
    this.glossary = const {},
    this.caseSummary,
    this.keyWords = const [],
    this.hook,
    this.introScene,
    this.place,
    this.seasonId = SeasonIds.london,
    this.difficulty = Difficulty.standard,
  });

  /// The level whose words this case carries (its missions carry it too).
  /// Never part of [toJson] (see [Mission.difficulty]).
  final Difficulty difficulty;

  final String id;

  /// The season the case belongs to ([SeasonIds]). Season 1's cases do not
  /// say it: it is the default.
  final String seasonId;
  final int number;
  final String title;
  final List<String> synopsis;
  final List<String> objectives;

  /// Lines shown one by one with a typewriter effect before the game starts.
  final List<String> intro;

  /// Regular missions, in play order.
  final List<Mission> missions;
  final Mission finalMission;

  /// Tap-to-reveal meanings for harder words (lower-case word → Korean meaning).
  final Map<String, String> glossary;

  /// One English sentence for the case report (null: the report's default).
  final String? caseSummary;

  /// A few key English words of the case, named in the parent report.
  final List<String> keyWords;

  /// Season story hook: what the case leaves unanswered ("what happens
  /// next?"). The final case's post-case scene tells it on screen; the case
  /// report does not repeat it.
  final String? hook;

  /// The place the story intro opens on, shown behind its lines (the
  /// picture of that place, or the London map while it has none).
  final Artwork? introScene;

  /// Where the case happens, as its case file prints it ("GARE DU NORD ·
  /// PARIS"). A case with one shows its whole briefing in its file (the
  /// place, the story so far, the objectives); without, its first line.
  final String? place;

  List<Mission> get allMissions => [...missions, finalMission];

  List<Clue> get allClues => [for (final m in allMissions) ?m.clue];

  List<Evidence> get allEvidence => [for (final m in allMissions) ?m.evidence];

  static final _nonWord = RegExp(r"[^a-z']");
  static final _endingS = RegExp(r"'?s$");

  // Irregular past forms whose spelling means nothing else (not rose, lay,
  // left, saw, felt, lit: each is also a word of its own).
  static const _irregular = {
    'bought': 'buy', 'brought': 'bring', 'caught': 'catch', 'taught': 'teach', 'thought': 'think', 'sought': 'seek',
    'told': 'tell', 'sold': 'sell', 'meant': 'mean', 'kept': 'keep', 'slept': 'sleep', 'swept': 'sweep', 'crept': 'creep', 'wept': 'weep',
    'took': 'take', 'taken': 'take', 'shook': 'shake', 'hid': 'hide', 'hidden': 'hide', 'seen': 'see', 'heard': 'hear',
    'wrote': 'write', 'written': 'write', 'drew': 'draw', 'drawn': 'draw', 'broke': 'break', 'broken': 'break',
    'stole': 'steal', 'stolen': 'steal', 'spoke': 'speak', 'spoken': 'speak', 'chose': 'choose', 'chosen': 'choose',
    'froze': 'freeze', 'frozen': 'freeze', 'tore': 'tear', 'torn': 'tear', 'wore': 'wear', 'worn': 'wear',
    'threw': 'throw', 'thrown': 'throw', 'grew': 'grow', 'grown': 'grow', 'flew': 'fly', 'flown': 'fly', 'blew': 'blow', 'blown': 'blow',
    'fled': 'flee', 'knelt': 'kneel', 'hung': 'hang', 'stuck': 'stick', 'dug': 'dig', 'slid': 'slide', 'struck': 'strike',
    'sank': 'sink', 'sunk': 'sink', 'swore': 'swear', 'sworn': 'swear', 'forgot': 'forget', 'forgotten': 'forget',
    'paid': 'pay', 'laid': 'lay', 'sent': 'send', 'spent': 'spend', 'bitten': 'bite', 'woke': 'wake', 'woken': 'wake',
    'found': 'find', 'led': 'lead', 'fell': 'fall', 'fallen': 'fall', 'began': 'begin', 'begun': 'begin', 'ran': 'run',
  };

  /// Looks up [word] ignoring case and surrounding punctuation; a plural,
  /// possessive or past/-ing form falls back to the glossary's base word
  /// (vowels, thief's, copies, witnesses, signed, carried, swapped, hiding).
  String? meaningOf(String word) {
    final key = word.toLowerCase().replaceAll(_nonWord, '');
    if (glossary[key] case final m?) return m;
    final bare = key.replaceFirst(_endingS, '');
    if (glossary[bare] case final m?) return m;
    for (final base in _bases(key)) {
      if (glossary[base] case final m?) return m;
    }
    return null;
  }

  /// The base words an inflected [w] may come from, most likely first; only
  /// a base the glossary holds is ever used, so a wrong guess finds nothing.
  static Iterable<String> _bases(String w) sync* {
    if (_irregular[w] case final base?) yield base;
    // quickly → quick, stickily → sticky: the word card shows its adjective.
    for (final (end, add) in const [('ies', 'y'), ('ied', 'y'), ('es', ''), ('ed', ''), ('ed', 'e'), ('ing', ''), ('ing', 'e'), ('ily', 'y'), ('ly', '')]) {
      if (w.length < end.length + 3 || !w.endsWith(end)) continue;
      final stem = w.substring(0, w.length - end.length);
      yield '$stem$add';
      // swapped → swap, running → run
      if (add.isEmpty && stem.length > 2 && stem[stem.length - 1] == stem[stem.length - 2]) {
        yield stem.substring(0, stem.length - 1);
      }
    }
  }

  Mission? missionById(String id) {
    for (final m in allMissions) {
      if (m.id == id) return m;
    }
    return null;
  }

  String get numberLabel => number.toString().padLeft(2, '0');

  /// [difficulty]: the level the JSON's words were chosen for (see
  /// `DifficultyContent.episodeAt`), carried by the case and its missions.
  factory Episode.fromJson(Map<String, dynamic> json, {Difficulty difficulty = Difficulty.standard}) => Episode(
        difficulty: difficulty,
        id: json['id'] as String,
        number: json['number'] as int,
        title: json['title'] as String,
        synopsis: (json['synopsis'] as List).cast<String>(),
        objectives: (json['objectives'] as List).cast<String>(),
        intro: (json['intro'] as List).cast<String>(),
        missions: [
          for (final m in json['missions'] as List) Mission.fromJson(m as Map<String, dynamic>, difficulty: difficulty),
        ],
        finalMission: Mission.fromJson(json['finalMission'] as Map<String, dynamic>, finale: true, difficulty: difficulty),
        glossary: {
          for (final e in (json['glossary'] as Map? ?? const {}).entries)
            e.key.toString().toLowerCase(): e.value.toString(),
        },
        caseSummary: json['caseSummary'] as String?,
        keyWords: (json['keyWords'] as List? ?? const []).cast<String>(),
        hook: json['hook'] as String?,
        introScene: json['introScene'] is String ? Artwork.fromJson(json['introScene'] as String) : null,
        place: json['place'] as String?,
        seasonId: json['seasonId'] is String ? json['seasonId'] as String : SeasonIds.london,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'number': number,
        'title': title,
        'synopsis': synopsis,
        'objectives': objectives,
        'intro': intro,
        'missions': [for (final m in missions) m.toJson()],
        'finalMission': finalMission.toJson(),
        'glossary': glossary,
        if (caseSummary != null) 'caseSummary': caseSummary,
        if (keyWords.isNotEmpty) 'keyWords': keyWords,
        if (hook != null) 'hook': hook,
        if (introScene != null) 'introScene': introScene!.name,
        if (place != null) 'place': place,
        if (seasonId != SeasonIds.london) 'seasonId': seasonId,
      };
}
