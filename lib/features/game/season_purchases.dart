import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:in_app_purchase/in_app_purchase.dart';

import '../../data/mock/season_catalog.dart';
import 'game_providers.dart';

/// Seasons from [firstPaidSeason] on are bought once each, before their
/// pictures are downloaded (the price, 3,900 KRW, is set in App Store Connect
/// and the Play Console under [productIdOf]). What was bought is kept on the
/// device, for every detective on it; another device gets it back with
/// RESTORE. Checked in the app only, as the stores report it (the user,
/// 2026-12-18: no server).
const firstPaidSeason = 9;

/// The store product of season [seasonId] ("season_09"); null for a free season.
String? productIdOf(String seasonId) {
  final n = SeasonCatalog.byId(seasonId)?.season.number;
  if (n == null || n < firstPaidSeason) return null;
  return 'season_${n.toString().padLeft(2, '0')}';
}

/// Whether season [seasonId] may be played: free, bought on this device (as
/// saved, read now), or an operator build's season preview. The check behind
/// every way into a season, not only the purchase page.
bool seasonBought(Ref ref, String seasonId) {
  final id = productIdOf(seasonId);
  return id == null ||
      ref.read(seasonPreviewProvider) ||
      (ref.read(sharedPreferencesProvider).getStringList(SeasonPurchases.storageKey)?.contains(id) ?? false);
}

/// The stores, as the game uses them ([InAppStore] on a phone; a fake in tests).
abstract interface class SeasonStore {
  Stream<List<PurchaseDetails>> get purchases;

  /// The product's details, its price in the player's currency; null when
  /// the store cannot sell it now (no network, not set up, no store).
  Future<ProductDetails?> product(String productId);
  Future<void> buy(ProductDetails product);
  Future<void> restore();
  Future<void> complete(PurchaseDetails purchase);
}

class InAppStore implements SeasonStore {
  final _iap = InAppPurchase.instance;

  @override
  Stream<List<PurchaseDetails>> get purchases => _iap.purchaseStream;

  @override
  Future<ProductDetails?> product(String productId) async {
    if (!await _iap.isAvailable()) return null;
    final r = await _iap.queryProductDetails({productId});
    return r.productDetails.where((p) => p.id == productId).firstOrNull;
  }

  @override
  Future<void> buy(ProductDetails product) =>
      _iap.buyNonConsumable(purchaseParam: PurchaseParam(productDetails: product));

  @override
  Future<void> restore() => _iap.restorePurchases();

  @override
  Future<void> complete(PurchaseDetails purchase) => _iap.completePurchase(purchase);
}

final seasonStoreProvider = Provider<SeasonStore>((ref) => InAppStore());

enum PurchaseOutcome { bought, pending, cancelled, failed }

/// The product ids bought on this device.
class SeasonPurchases extends Notifier<Set<String>> {
  static const storageKey = 'season_purchases_v1';

  final _waiting = <String, Completer<PurchaseOutcome>>{};

  @override
  Set<String> build() {
    final sub = ref.read(seasonStoreProvider).purchases.listen(_onPurchases, onError: (_) {});
    ref.onDispose(sub.cancel);
    return {...?ref.read(sharedPreferencesProvider).getStringList(storageKey)};
  }

  /// True when season [seasonId] is free or bought here.
  bool owns(String seasonId) {
    final id = productIdOf(seasonId);
    return id == null || state.contains(id);
  }

  /// Buys [product] and waits for the store's answer.
  Future<PurchaseOutcome> buy(ProductDetails product) async {
    final done = _waiting[product.id] = Completer<PurchaseOutcome>();
    try {
      await ref.read(seasonStoreProvider).buy(product);
    } catch (_) {
      _waiting.remove(product.id);
      return PurchaseOutcome.failed;
    }
    return done.future;
  }

  /// Asks the store for what this account bought before; true when
  /// [seasonId] is owned afterwards.
  Future<bool> restore(String seasonId) async {
    try {
      await ref.read(seasonStoreProvider).restore();
    } catch (_) {
      return false;
    }
    // shortcut: restored purchases arrive on the stream just after restore() returns; a short wait, not a server check.
    await Future<void>.delayed(const Duration(milliseconds: 500));
    return owns(seasonId);
  }

  Future<void> _onPurchases(List<PurchaseDetails> list) async {
    for (final p in list) {
      final outcome = switch (p.status) {
        PurchaseStatus.purchased || PurchaseStatus.restored => PurchaseOutcome.bought,
        PurchaseStatus.pending => PurchaseOutcome.pending,
        PurchaseStatus.canceled => PurchaseOutcome.cancelled,
        PurchaseStatus.error => PurchaseOutcome.failed,
      };
      if (outcome == PurchaseOutcome.bought && !state.contains(p.productID)) {
        state = {...state, p.productID};
        await ref.read(sharedPreferencesProvider).setStringList(storageKey, state.toList()..sort());
      }
      // Kept before it is completed: a purchase is never finished and lost.
      if (p.pendingCompletePurchase) {
        try {
          await ref.read(seasonStoreProvider).complete(p);
        } catch (_) {
          // The store sends it again on the next launch.
        }
      }
      final waiting = _waiting.remove(p.productID);
      if (waiting != null && !waiting.isCompleted) waiting.complete(outcome);
    }
  }
}

final seasonPurchasesProvider = NotifierProvider<SeasonPurchases, Set<String>>(SeasonPurchases.new);
