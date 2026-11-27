import 'package:flutter/foundation.dart';
import 'package:in_app_review/in_app_review.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../constants/app_constants.dart';

/// The store's own review sheet, as the game asks for it (the plugin in the
/// app, a stand-in in tests).
abstract interface class StoreReview {
  /// Whether the store can show its sheet here (never for a build from Xcode
  /// on some devices, never without the store).
  Future<bool> isAvailable();

  /// Asks the store to show its sheet. The store decides whether it does
  /// (iOS shows it at most three times a year), and says nothing back.
  Future<void> requestReview();
}

class InAppStoreReview implements StoreReview {
  const InAppStoreReview();

  @override
  Future<bool> isAvailable() => InAppReview.instance.isAvailable();

  @override
  Future<void> requestReview() => InAppReview.instance.requestReview();
}

/// Asks for a store review when a case is closed: on the first and the
/// second case closed on this device, after its Case Closed file has come
/// down, and never again for a case closed before (Play again).
///
/// iOS only. The App Store lists the game as a general game (Games ›
/// Adventure, 4+); Google Play lists it for children too (Families), so the
/// Android build never asks.
class ReviewPrompt {
  ReviewPrompt({required this.prefs, required this.review, required this.enabled});

  final SharedPreferences prefs;
  final StoreReview review;

  /// Whether this build asks at all ([platformAllows] in the app).
  final bool enabled;

  /// The counts of cases closed at which the review is asked for.
  static const askAt = {1, 2};

  /// Whether this build may ask: iOS only.
  static bool get platformAllows => !kIsWeb && defaultTargetPlatform == TargetPlatform.iOS;

  /// The case [episodeId] has just been closed. Returns whether the store
  /// was asked to show its sheet. Never throws: a review never stands in the
  /// way of the game.
  Future<bool> afterCaseClosed(String episodeId) async {
    if (!enabled) return false;
    try {
      final closed = prefs.getStringList(AppConstants.reviewClosedCasesKey) ?? const <String>[];
      if (closed.contains(episodeId)) return false;
      final now = [...closed, episodeId];
      await prefs.setStringList(AppConstants.reviewClosedCasesKey, now);
      if (!askAt.contains(now.length)) return false;
      if (!await review.isAvailable()) return false;
      await review.requestReview();
      return true;
    } catch (e) {
      debugPrint('Store review not asked for: $e');
      return false;
    }
  }
}
