import 'package:flutter_test/flutter_test.dart';
import 'package:world_mystery/core/constants/app_constants.dart';
import 'package:world_mystery/core/utils/answer_checker.dart';
import 'package:world_mystery/data/models/episode.dart';
import 'package:world_mystery/data/models/mission.dart';
import 'package:world_mystery/data/repositories/episode_repository.dart';

import 'helpers.dart';

void main() {
  final e = episode01;

  test('repository serves episode 01 first, then the season', () async {
    const repo = MockEpisodeRepository();
    final ids = await repo.availableEpisodeIds();
    expect(ids.first, 'ep01');
    expect(ids, containsAllInOrder(['ep01', 'ep02', 'ep03', 'ep04', 'ep05']));
    expect((await repo.fetchEpisode('ep01')).title, 'The Missing Crown');
    expect(() => repo.fetchEpisode('nope'), throwsArgumentError);
  });

  // M3 (Big Ben) is a place chosen in its scene since 2026-10-19 (a choice,
  // like M1's poster): the number code is left to the final case's locks.
  // M5 (the palace gate) is a card examined in its scene since 2026-10-19,
  // no longer a real QR code to scan.
  test('has 5 missions over 4 puzzle types, plus a final code', () {
    expect(e.missions, hasLength(5));
    expect(e.missions.map((m) => m.type).toSet(), {
      MissionType.multipleChoice,
      MissionType.wordInput,
      MissionType.imageChoice,
      MissionType.examine,
    });
    expect(e.missionById('m03')!.type, MissionType.multipleChoice);
    expect(e.missionById('m05')!.type, MissionType.examine);
    expect(e.finalMission.type, MissionType.finalCode);
    expect(e.missions.first.location, "KING'S CROSS");
  });

  test('mission ids are unique and nextMissionId forms the play order', () {
    final ids = e.allMissions.map((m) => m.id).toList();
    expect(ids.toSet(), hasLength(ids.length));
    for (var i = 0; i < e.missions.length; i++) {
      final expectedNext = i + 1 < e.missions.length ? e.missions[i + 1].id : e.finalMission.id;
      expect(e.missions[i].nextMissionId, expectedNext, reason: e.missions[i].id);
    }
  });

  test('every mission is solvable, has 1-2 hints, evidence and a story transition', () {
    for (final m in e.allMissions) {
      expect(AnswerChecker.isCorrect(m, m.answer), isTrue, reason: m.id);
      expect(m.hints.length, inInclusiveRange(1, AppConstants.maxHints), reason: m.id);
      expect(m.evidence, isNotNull, reason: m.id);
      if (!m.isFinal) {
        expect(m.clue, isNotNull, reason: m.id);
        expect(m.transition, isNotEmpty, reason: m.id);
      }
      if (m.type == MissionType.multipleChoice || m.type == MissionType.imageChoice) {
        expect(m.options.map((o) => o.id), contains(m.answer), reason: m.id);
      }
      if (m.type == MissionType.imageChoice) {
        expect(m.options.every((o) => o.artwork != null), isTrue, reason: m.id);
      }
      if (m.codeLength != null) expect(m.answer.length, m.codeLength, reason: m.id);
      expect(m.mapX, inInclusiveRange(0, 1));
      expect(m.mapY, inInclusiveRange(0, 1));
    }
  });

  test('final code can only be built by combining evidence and clues', () {
    final order = e.missions.map((m) => m.evidence).whereType<Evidence>().firstWhere((ev) => ev.symbols.isNotEmpty);
    expect(order.symbols, e.finalMission.dialSymbols, reason: 'evidence shows the lock order');

    final numberBySymbol = {for (final c in e.allClues) c.symbol: c.value};
    final code = e.finalMission.dialSymbols.map((s) => numberBySymbol[s]!).join();
    expect(code, e.finalMission.answer);
    // Reading the clues in discovery order gives a different (wrong) code.
    expect(e.missions.take(4).map((m) => m.clue!.value).join(), isNot(e.finalMission.answer));
  });

  test('glossary covers tricky words and ignores case and punctuation', () {
    expect(e.meaningOf('Queen'), '여왕');
    expect(e.meaningOf('museum.'), '박물관');
    expect(e.meaningOf('thief\'s'), '도둑');
    expect(e.meaningOf('Queens'), '여왕');
    expect(e.meaningOf('the'), isNull);
  });

  test('a plural, past or -ing form finds its base word in the glossary', () {
    final g = Episode.fromJson({
      ...e.toJson(),
      'glossary': {'copy': '복제품', 'witness': '목격자', 'sign': '서명하다', 'carry': '나르다', 'swap': '바꾸다', 'hide': '숨다', 'frighten': '겁주다', 'buy': '사다', 'quick': '빠른', 'sticky': '끈적한', 'lie': '눕다'},
    });
    expect(g.meaningOf('copies'), '복제품');
    expect(g.meaningOf('witnesses'), '목격자');
    expect(g.meaningOf('signed'), '서명하다');
    expect(g.meaningOf('carried'), '나르다');
    expect(g.meaningOf('swapped'), '바꾸다');
    expect(g.meaningOf('hiding'), '숨다');
    expect(g.meaningOf('frightened'), '겁주다');
    expect(g.meaningOf('signing'), '서명하다');
    expect(g.meaningOf('bed'), isNull, reason: 'no base in the glossary: nothing');
    expect(g.meaningOf('bought'), '사다');
    expect(g.meaningOf('hid'), '숨다');
    expect(g.meaningOf('quickly'), '빠른');
    expect(g.meaningOf('stickily'), '끈적한');
    expect(g.meaningOf('lay'), isNull, reason: 'lay is a word of its own, never read as lie');
  });

  test('JSON round-trip is lossless', () {
    final again = Episode.fromJson(e.toJson());
    expect(again.toJson(), e.toJson());
  });
}
