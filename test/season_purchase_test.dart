import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:in_app_purchase/in_app_purchase.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:world_mystery/data/models/season.dart';
import 'package:world_mystery/data/mock/season_catalog.dart';
import 'package:world_mystery/features/game/game_controller.dart';
import 'package:world_mystery/features/game/game_providers.dart';
import 'package:world_mystery/features/game/season_purchases.dart';
import 'package:world_mystery/features/season/season_pack_gate.dart';
import 'package:world_mystery/widgets/game_dialog.dart';

import 'helpers.dart';

/// Seasons Nine on are bought once (3,900 KRW in the stores) before their
/// pictures are downloaded; restored on another device.
void main() {
  test('Nine on are paid, each its own product', () {
    expect(productIdOf(SeasonIds.sydney), isNull);
    expect(productIdOf(SeasonIds.beijing), 'season_09');
    expect(productIdOf(SeasonIds.rio), 'season_10');
  });

  group('the purchase page', () {
    late FakeSeasonStore store;
    late SharedPreferences prefs;
    bool? result;

    Future<ProviderContainer> open(WidgetTester t, {Map<String, String> products = const {'season_09': '₩3,900'}, Set<String> restorable = const {}}) async {
      SharedPreferences.setMockInitialValues({SeasonPurchases.storageKey: <String>[]});
      prefs = await SharedPreferences.getInstance();
      store = FakeSeasonStore(products: products, restorable: restorable);
      result = null;
      final overrides = await testOverridesFor(prefs, store: store);
      await t.pumpWidget(ProviderScope(
        overrides: overrides,
        child: MaterialApp(
          home: Builder(
            builder: (context) => TextButton(
              onPressed: () async => result = await showGamePopup<bool>(
                context: context,
                builder: (_) => const SeasonPurchaseDialog(seasonId: SeasonIds.beijing),
              ),
              child: const Text('open'),
            ),
          ),
        ),
      ));
      await t.tap(find.text('open'));
      await t.pumpAndSettle();
      return ProviderScope.containerOf(t.element(find.byType(SeasonPurchaseDialog)));
    }

    testWidgets('its store price; bought: kept, finished, and the season opens', (t) async {
      final c = await open(t);
      expect(find.text('UNLOCK · ₩3,900'), findsOneWidget);
      expect(c.read(seasonPurchasesProvider.notifier).owns(SeasonIds.beijing), isFalse);
      await t.tap(find.byKey(const ValueKey('season-purchase-buy')));
      await t.pumpAndSettle();
      expect(result, isTrue);
      expect(c.read(seasonPurchasesProvider.notifier).owns(SeasonIds.beijing), isTrue);
      expect(c.read(seasonPurchasesProvider.notifier).owns(SeasonIds.rio), isFalse, reason: 'each season is bought on its own');
      expect(prefs.getStringList(SeasonPurchases.storageKey), ['season_09']);
      expect(store.completed, ['season_09']);
    });

    testWidgets('cancelled: asked again, nothing owned', (t) async {
      final c = await open(t);
      store.answer = PurchaseStatus.canceled;
      await t.tap(find.byKey(const ValueKey('season-purchase-buy')));
      await t.pumpAndSettle();
      expect(result, isNull);
      expect(find.text('UNLOCK · ₩3,900'), findsOneWidget);
      await t.tap(find.text('Not now'));
      await t.pumpAndSettle();
      expect(result, isFalse);
      expect(c.read(seasonPurchasesProvider.notifier).owns(SeasonIds.beijing), isFalse);
    });

    testWidgets('waiting for a parent: told so, owned once approved', (t) async {
      final c = await open(t);
      store.answer = PurchaseStatus.pending;
      await t.tap(find.byKey(const ValueKey('season-purchase-buy')));
      await t.pumpAndSettle();
      expect(find.text('Waiting for approval'), findsOneWidget);
      store.answer = PurchaseStatus.purchased;
      await store.buy((await store.product('season_09'))!);
      await t.pumpAndSettle();
      expect(c.read(seasonPurchasesProvider.notifier).owns(SeasonIds.beijing), isTrue);
    });

    testWidgets('no store: said, and RESTORE gives back an earlier purchase', (t) async {
      final c = await open(t, products: const {}, restorable: {'season_09'});
      expect(find.text('The store is not available'), findsOneWidget);
      await t.tap(find.byKey(const ValueKey('season-purchase-restore')));
      await t.pumpAndSettle();
      expect(result, isTrue);
      expect(c.read(seasonPurchasesProvider.notifier).owns(SeasonIds.beijing), isTrue);
    });

    testWidgets('restore with nothing bought: still asked', (t) async {
      await open(t);
      await t.tap(find.byKey(const ValueKey('season-purchase-restore')));
      await t.pumpAndSettle();
      expect(result, isNull);
      expect(find.text('UNLOCK · ₩3,900'), findsOneWidget);
      await t.pump(const Duration(seconds: 5)); // the toast's own timer
    });
  });

  group('before a season is entered', () {
    Future<bool?> enter(WidgetTester t, List<String> owned) async {
      SharedPreferences.setMockInitialValues({SeasonPurchases.storageKey: owned});
      final store = FakeSeasonStore(products: const {'season_09': '₩3,900'});
      final open = SeasonAvailability(
        season: SeasonCatalog.byId(SeasonIds.beijing)!.season,
        status: SeasonStatus.open,
        caseCount: 12,
        solvedCount: 0,
        hasMap: true,
      );
      bool? entered;
      await t.pumpWidget(ProviderScope(
        overrides: [
          ...await testOverridesFor(await SharedPreferences.getInstance(), store: store),
          seasonAvailabilityProvider(SeasonIds.beijing).overrideWithValue(open),
        ],
        child: MaterialApp(
          home: Consumer(
            builder: (context, ref, _) => TextButton(
              onPressed: () async => entered = await SeasonPackGate.ensure(context, ref, SeasonIds.beijing),
              child: const Text('go'),
            ),
          ),
        ),
      ));
      await t.tap(find.text('go'));
      await t.pumpAndSettle();
      return entered;
    }

    testWidgets('not bought: the purchase page first, and Not now goes nowhere', (t) async {
      await enter(t, []);
      expect(find.byType(SeasonPurchaseDialog), findsOneWidget);
      expect(find.byType(SeasonDownloadDialog), findsNothing, reason: 'nothing downloaded before it is bought');
      await t.tap(find.text('Not now'));
      await t.pumpAndSettle();
      expect(find.byType(SeasonDownloadDialog), findsNothing);
    });

    testWidgets('bought: no purchase page', (t) async {
      await enter(t, ['season_09']);
      expect(find.byType(SeasonPurchaseDialog), findsNothing);
    });
  });

  test('a paid season is sold, not earned: open without Sydney, played once bought', () async {
    SharedPreferences.setMockInitialValues({SeasonPurchases.storageKey: <String>[]});
    final prefs = await SharedPreferences.getInstance();
    final c = ProviderContainer(overrides: await testOverridesFor(prefs));
    addTearDown(c.dispose);
    expect(c.read(seasonAvailabilityProvider(SeasonIds.sydney))!.status, SeasonStatus.locked, reason: 'free seasons still unlock by play');
    expect(c.read(seasonAvailabilityProvider(SeasonIds.beijing))!.canEnter, isTrue);
    expect(c.read(gameControllerProvider.notifier).openSeason(SeasonIds.beijing), isFalse, reason: 'not bought: never played');
    expect(c.read(selectedSeasonIdProvider), SeasonIds.london);
    await prefs.setStringList(SeasonPurchases.storageKey, ['season_09']);
    expect(c.read(gameControllerProvider.notifier).openSeason(SeasonIds.beijing), isTrue);
    expect(c.read(selectedSeasonIdProvider), SeasonIds.beijing);
    expect(c.read(gameControllerProvider.notifier).openSeason(SeasonIds.rio), isFalse, reason: 'each season bought on its own');
  });
}
