import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:in_app_review/in_app_review.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../constants/app_constants.dart';

/// What the update popup asks of this build.
enum AppUpdateNeed {
  /// Up to date, unknown, or asked about lately: nothing shown.
  none,

  /// A newer build is in the stores: UPDATE or Later.
  optional,

  /// This build is older than the bucket's minimum: UPDATE only.
  required,
}

/// Whether a newer build of the game is in the stores, read from the season
/// packs' bucket (`app_version.json`: `latestBuild`, `minimumBuild`, build
/// numbers as in pubspec's `+N`). Never throws and never waits long: an
/// update never stands in the way of the game.
class AppUpdateCheck {
  AppUpdateCheck({required this.prefs, required this.fetch, this.thisBuild = buildNumber, DateTime Function()? now})
      : _now = now ?? DateTime.now;

  final SharedPreferences prefs;

  /// The bucket's `app_version.json`, or null when it cannot be read.
  final Future<String?> Function() fetch;
  final int thisBuild;
  final DateTime Function() _now;

  /// This build's number (pubspec's `+N`, given by `flutter build`; 0 when
  /// not set, and then nothing is asked).
  static const buildNumber = int.fromEnvironment('FLUTTER_BUILD_NUMBER');

  /// "Later" keeps an optional update quiet this long.
  static const quietFor = Duration(days: 3);

  /// The game's page in the App Store (Android needs none: its package name).
  static const appStoreId = '6834479078';

  Future<AppUpdateNeed> check() async {
    if (thisBuild <= 0) return AppUpdateNeed.none;
    try {
      final body = await fetch();
      if (body == null) return AppUpdateNeed.none;
      final json = jsonDecode(body) as Map<String, dynamic>;
      final latest = (json['latestBuild'] as num?)?.toInt() ?? 0;
      final minimum = (json['minimumBuild'] as num?)?.toInt() ?? 0;
      if (thisBuild < minimum) return AppUpdateNeed.required;
      if (thisBuild >= latest) return AppUpdateNeed.none;
      final later = prefs.getInt(AppConstants.updateLaterKey);
      if (later != null && _now().difference(DateTime.fromMillisecondsSinceEpoch(later)) < quietFor) return AppUpdateNeed.none;
      return AppUpdateNeed.optional;
    } catch (e) {
      debugPrint('Update not checked: $e');
      return AppUpdateNeed.none;
    }
  }

  /// "Later" tapped: quiet for [quietFor].
  Future<void> later() => prefs.setInt(AppConstants.updateLaterKey, _now().millisecondsSinceEpoch);

  /// The game's page in the store.
  static Future<void> openStore() async {
    try {
      await InAppReview.instance.openStoreListing(appStoreId: appStoreId);
    } catch (e) {
      debugPrint('Store not opened: $e');
    }
  }

  /// [base]'s `app_version.json` over HTTPS, within a few seconds, else null.
  static Future<String?> Function() httpFetch(Uri base) => () async {
        final client = HttpClient()..connectionTimeout = const Duration(seconds: 5);
        try {
          final request = await client.getUrl(base.resolve('app_version.json'));
          final response = await request.close().timeout(const Duration(seconds: 5));
          if (response.statusCode != 200) return null;
          return await response.transform(utf8.decoder).join().timeout(const Duration(seconds: 5));
        } finally {
          client.close(force: true);
        }
      };
}

/// The update check (null: none, as in tests and builds without a bucket).
final appUpdateCheckProvider = Provider<AppUpdateCheck?>((ref) => null);
