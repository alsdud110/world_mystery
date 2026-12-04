import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:world_mystery/app.dart';
import 'package:world_mystery/core/constants/app_constants.dart';
import 'package:world_mystery/core/utils/app_update.dart';

import 'full_playthrough_test.dart' show wait;
import 'helpers.dart';

/// The update popup: read from the bucket's app_version.json, never in the
/// way when it cannot be read, quiet for three days after Later, and
/// without Later when this build is under the minimum.
void main() {
  Future<SharedPreferences> prefs([Map<String, Object> values = const {}]) async {
    SharedPreferences.setMockInitialValues(values);
    return SharedPreferences.getInstance();
  }

  group('AppUpdateCheck', () {
    final now = DateTime(2026, 12, 4, 12);
    AppUpdateCheck at(SharedPreferences p, String? body, {int build = 7}) =>
        AppUpdateCheck(prefs: p, fetch: () async => body, thisBuild: build, now: () => now);

    test('newer, older than the minimum, the same, or unreadable', () async {
      final p = await prefs();
      expect(await at(p, '{"latestBuild": 8, "minimumBuild": 1}').check(), AppUpdateNeed.optional);
      expect(await at(p, '{"latestBuild": 8, "minimumBuild": 8}').check(), AppUpdateNeed.required);
      expect(await at(p, '{"latestBuild": 7, "minimumBuild": 1}').check(), AppUpdateNeed.none);
      expect(await at(p, '{"latestBuild": 6, "minimumBuild": 1}').check(), AppUpdateNeed.none, reason: 'a newer build than the bucket says');
      expect(await at(p, null).check(), AppUpdateNeed.none, reason: 'no network');
      expect(await at(p, 'not json').check(), AppUpdateNeed.none);
      expect(await AppUpdateCheck(prefs: p, fetch: () async => throw StateError('down'), thisBuild: 7).check(), AppUpdateNeed.none);
      expect(await at(p, '{"latestBuild": 8}', build: 0).check(), AppUpdateNeed.none, reason: 'a build with no number');
    });

    test('Later: quiet for three days; a required update is asked all the same', () async {
      final p = await prefs();
      await at(p, null).later();
      expect(p.getInt(AppConstants.updateLaterKey), now.millisecondsSinceEpoch);
      expect(await at(p, '{"latestBuild": 8, "minimumBuild": 1}').check(), AppUpdateNeed.none);
      expect(await at(p, '{"latestBuild": 8, "minimumBuild": 8}').check(), AppUpdateNeed.required);
      final after = AppUpdateCheck(
          prefs: p, fetch: () async => '{"latestBuild": 8, "minimumBuild": 1}', thisBuild: 7, now: () => now.add(const Duration(days: 3)));
      expect(await after.check(), AppUpdateNeed.optional);
    });
  });

  group('the popup over the title', () {
    Future<SharedPreferences> show(WidgetTester t, String body) async {
      final p = await prefs();
      await t.pumpWidget(ProviderScope(
        overrides: [
          ...await testOverridesFor(p),
          appUpdateCheckProvider.overrideWithValue(AppUpdateCheck(prefs: p, fetch: () async => body, thisBuild: 7)),
        ],
        child: const WorldMysteryApp(),
      ));
      await wait(t, const Duration(seconds: 3));
      return p;
    }

    testWidgets('a newer build: UPDATE or Later; Later closes it and keeps it quiet', (t) async {
      final p = await show(t, '{"latestBuild": 8, "minimumBuild": 1}');
      expect(find.text('A New Version'), findsOneWidget);
      expect(find.text('UPDATE'), findsOneWidget);
      await t.tap(find.text('Later'));
      await wait(t, const Duration(milliseconds: 800));
      expect(find.text('A New Version'), findsNothing);
      expect(p.getInt(AppConstants.updateLaterKey), isNotNull);
    });

    testWidgets('under the minimum: UPDATE only, and the popup stays', (t) async {
      await show(t, '{"latestBuild": 8, "minimumBuild": 8}');
      expect(find.text('A New Version'), findsOneWidget);
      expect(find.text('Later'), findsNothing);
      await t.tapAt(const Offset(5, 5)); // the shade around it
      await wait(t, const Duration(milliseconds: 800));
      expect(find.text('A New Version'), findsOneWidget);
    });

    testWidgets('up to date: no popup', (t) async {
      await show(t, '{"latestBuild": 7, "minimumBuild": 1}');
      expect(find.text('A New Version'), findsNothing);
    });
  });
}
