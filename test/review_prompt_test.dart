import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:world_mystery/app.dart';
import 'package:world_mystery/core/constants/app_constants.dart';
import 'package:world_mystery/core/router/app_router.dart';
import 'package:world_mystery/core/utils/review_prompt.dart';
import 'package:world_mystery/data/models/game_progress.dart';
import 'package:world_mystery/data/models/season_progress.dart';
import 'package:world_mystery/data/repositories/episode_repository.dart';
import 'package:world_mystery/features/game/game_providers.dart';

import 'full_playthrough_test.dart' show wait;
import 'helpers.dart';

/// The store, recording what is asked of it.
class _FakeStore implements StoreReview {
  bool available = true;
  Object? fails;
  int asked = 0;

  @override
  Future<bool> isAvailable() async => available;

  @override
  Future<void> requestReview() async {
    if (fails != null) throw fails!;
    asked++;
  }
}

void main() {
  late _FakeStore store;
  setUp(() => store = _FakeStore());

  Future<ReviewPrompt> prompt({bool enabled = true, Map<String, Object> prefs = const {}}) async {
    SharedPreferences.setMockInitialValues(prefs);
    return ReviewPrompt(prefs: await SharedPreferences.getInstance(), review: store, enabled: enabled);
  }

  group('the review prompt', () {
    test('asks on the first and the second case closed, then never', () async {
      final p = await prompt();
      expect(await p.afterCaseClosed('ep01'), isTrue);
      expect(await p.afterCaseClosed('ep02'), isTrue);
      expect(await p.afterCaseClosed('ep03'), isFalse);
      expect(await p.afterCaseClosed('ep04'), isFalse);
      expect(store.asked, 2);
    });

    test('a case closed again (Play again) is not counted again', () async {
      final p = await prompt();
      await p.afterCaseClosed('ep01');
      expect(await p.afterCaseClosed('ep01'), isFalse);
      expect(store.asked, 1);
      expect(await p.afterCaseClosed('ep02'), isTrue, reason: 'the second case, not the second close');
    });

    test('remembers the cases closed across launches', () async {
      final p = await prompt(prefs: {AppConstants.reviewClosedCasesKey: ['ep01', 'ep02']});
      expect(await p.afterCaseClosed('ep03'), isFalse);
      expect(store.asked, 0);
    });

    test('off (Android): asks nothing and keeps nothing', () async {
      final p = await prompt(enabled: false);
      expect(await p.afterCaseClosed('ep01'), isFalse);
      expect(store.asked, 0);
      final prefs = await SharedPreferences.getInstance();
      expect(prefs.getStringList(AppConstants.reviewClosedCasesKey), isNull);
    });

    test('a store that cannot show its sheet is not asked; the case still counts', () async {
      store.available = false;
      final p = await prompt();
      expect(await p.afterCaseClosed('ep01'), isFalse);
      expect(store.asked, 0);
      store.available = true;
      expect(await p.afterCaseClosed('ep02'), isTrue, reason: 'the second case still asks');
    });

    test('never throws', () async {
      store.fails = Exception('no store');
      final p = await prompt();
      expect(await p.afterCaseClosed('ep01'), isFalse);
    });

    test('only iOS builds may ask', () {
      for (final platform in TargetPlatform.values) {
        debugDefaultTargetPlatformOverride = platform;
        expect(ReviewPrompt.platformAllows, platform == TargetPlatform.iOS, reason: '$platform');
      }
      debugDefaultTargetPlatformOverride = null;
    });
  });

  group('the Case Closed file', () {
    final catalog = MockEpisodeRepository.bundled();
    final ep01 = catalog.firstWhere((c) => c.id == 'ep01');

    Future<void> openFile(WidgetTester t, String route) async {
      t.view.physicalSize = const Size(390, 844) * 3;
      t.view.devicePixelRatio = 3;
      addTearDown(t.view.reset);
      SharedPreferences.setMockInitialValues({
        AppConstants.progressKeyFor('ep01'): jsonEncode(GameProgress(
          detectiveName: 'MINYOUNG',
          introSeen: true,
          completedMissionIds: [for (final m in ep01.allMissions) m.id],
          startedAt: DateTime(2026, 9, 29, 10),
          completedAt: DateTime(2026, 9, 29, 10, 30),
          playMillis: 0,
        ).toJson()),
        AppConstants.seasonStorageKey: jsonEncode(
          const SeasonProgress(activeEpisodeId: 'ep01', solvedEpisodeIds: ['ep01']).toJson(),
        ),
      });
      final prefs = await SharedPreferences.getInstance();
      await t.pumpWidget(ProviderScope(
        overrides: [
          ...await testOverridesFor(prefs),
          reviewPromptProvider.overrideWithValue(ReviewPrompt(prefs: prefs, review: store, enabled: true)),
        ],
        child: const WorldMysteryApp(),
      ));
      await wait(t, const Duration(milliseconds: 300));
      ProviderScope.containerOf(find.byType(WorldMysteryApp).evaluate().first).read(routerProvider).go(route);
      await t.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 600)));
    }

    testWidgets('asks once the file has come down, not before', (t) async {
      await openFile(t, Routes.solved);
      await wait(t, const Duration(milliseconds: 1000));
      expect(store.asked, 0, reason: 'never over the stamp');
      await wait(t, const Duration(milliseconds: 2500));
      await t.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 50)));
      expect(store.asked, 1);
    });

    testWidgets('a file come back to (the app reopened on it) asks nothing', (t) async {
      await openFile(t, Routes.solvedSettled);
      await wait(t, const Duration(milliseconds: 3500));
      await t.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 50)));
      expect(store.asked, 0);
    });
  });
}
