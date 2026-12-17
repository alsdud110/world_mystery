import 'dart:async';

import 'dart:convert' show LineSplitter;
import 'dart:io' show File, FileSystemEntity, FileSystemEntityType;

import 'package:flutter/gestures.dart' show HitTestResult;
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:world_mystery/core/utils/formatters.dart';
import 'package:world_mystery/widgets/game_button.dart';
import 'package:flutter_riverpod/misc.dart';
import 'package:world_mystery/core/assets/season_pack_manifests.g.dart';
import 'package:world_mystery/core/constants/app_constants.dart';
import 'package:world_mystery/core/utils/ad_consent.dart';
import 'package:world_mystery/core/utils/ad_service.dart';
import 'package:world_mystery/core/utils/audio_service.dart';
import 'package:world_mystery/data/repositories/profile_store.dart';
import 'package:world_mystery/data/generated/generated_seasons.g.dart';
import 'package:world_mystery/data/mock/season_catalog.dart';
import 'package:world_mystery/data/mock/season1/episode01_mock.dart';
import 'package:world_mystery/data/models/episode.dart';
import 'package:world_mystery/data/models/scene_place.dart' show ScenePlace;
import 'package:world_mystery/data/models/season.dart' show SeasonIds;
import 'package:world_mystery/data/repositories/episode_repository.dart';
import 'package:world_mystery/features/game/game_providers.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:in_app_purchase/in_app_purchase.dart';
import 'package:world_mystery/features/game/season_purchases.dart';

import '../tool/asset_optimizer/image_file.dart';

final episode01 = Episode.fromJson(episode01Json);

/// Looking up a word as a player does: press and hold it.
extension HoldOnText on WidgetTester {
  /// Presses and holds the single text range [range] (as
  /// [WidgetTester.tapOnText] taps it), long enough to be a long press: on
  /// a point of it whose hit lands on its text (a line's box can be taller
  /// than its letters).
  Future<void> holdOnText(FinderBase<TextRangeContext> range) {
    final found = range.evaluate().toList();
    if (found.length != 1) throw FlutterError('$range: needs a single text range, found ${found.length}');
    final r = found.single;
    final boxes = r.renderObject.getBoxesForSelection(
      TextSelection(baseOffset: r.textRange.start, extentOffset: r.textRange.end),
    );
    for (final box in boxes) {
      final rect = box.toRect();
      for (final fy in const [0.5, 0.4, 0.6, 0.3, 0.7, 0.2, 0.8]) {
        for (final fx in const [0.5, 0.35, 0.65]) {
          final at = r.renderObject.localToGlobal(Offset(rect.left + rect.width * fx, rect.top + rect.height * fy));
          final hit = HitTestResult();
          binding.hitTestInView(hit, at, r.view.view.viewId);
          if (hit.path.isNotEmpty && hit.path.first.target is InlineSpan) return longPressAt(at);
        }
      }
    }
    throw FlutterError('$range: no point of it can be pressed');
  }
}

/// Paris as it was before its release (2026-10-21): the screens and rules
/// of a season not yet out for players are tested on it. The game itself
/// ships Paris released (`season2Content.released`), and its own tests
/// check that.
final parisNotYetReleased = seasonReleasedProvider.overrideWithValue((id) => id != SeasonIds.paris);

/// Season 1's cases, in case order: what a test of London's content, saves
/// and screens plays. (`MockEpisodeRepository.bundled()` has every season's
/// cases; Season 2's are tested in their own files.)
List<Episode> season1Cases() =>
    [for (final e in MockEpisodeRepository.bundled()) if (e.seasonId == AppConstants.firstSeasonId) e];

/// Overrides that make the app run without platform plugins.
///
/// [prefs] may hold saves under the keys used before profiles: on the first
/// read the game copies them to the device's detective, as an updated app
/// does. [adsOff] false: the test brings its own ads.
Future<List<Override>> testOverrides({
  Map<String, Object> prefs = const {},
  AudioService? audio,
  bool adsOff = true,
}) async {
  SharedPreferences.setMockInitialValues(prefs);
  return testOverridesFor(await SharedPreferences.getInstance(), audio: audio, adsOff: adsOff);
}

/// [testOverrides] for storage that already exists (an app restart).
Future<List<Override>> testOverridesFor(
  SharedPreferences prefs, {
  AudioService? audio,
  bool adsOff = true,
  SeasonStore? store,
}) async {
  // Every paid season already bought, unless a test says otherwise
  // (season_purchase_test.dart plays the purchase).
  if (!prefs.containsKey(SeasonPurchases.storageKey)) {
    await prefs.setStringList(SeasonPurchases.storageKey, [for (final s in SeasonCatalog.all) ?productIdOf(s.season.id)]);
  }
  return [
    sharedPreferencesProvider.overrideWithValue(prefs),
    audioServiceProvider.overrideWithValue(audio ?? MockAudioService()),
    if (adsOff) adsOffOverride(),
    seasonStoreProvider.overrideWithValue(store ?? FakeSeasonStore()),
  ];
}

/// The stores in a test: [products] for sale, every purchase answered with
/// [answer] (purchased unless set), restore giving back [restorable].
class FakeSeasonStore implements SeasonStore {
  FakeSeasonStore({this.products = const {}, this.answer = PurchaseStatus.purchased, this.restorable = const {}});

  final Map<String, String> products;
  PurchaseStatus answer;
  final Set<String> restorable;
  final _stream = StreamController<List<PurchaseDetails>>.broadcast();
  final completed = <String>[];

  PurchaseDetails _details(String id, PurchaseStatus status) => PurchaseDetails(
    productID: id,
    verificationData: PurchaseVerificationData(localVerificationData: '', serverVerificationData: '', source: 'test'),
    transactionDate: null,
    status: status,
  )..pendingCompletePurchase = status != PurchaseStatus.pending;

  @override
  Stream<List<PurchaseDetails>> get purchases => _stream.stream;

  @override
  Future<ProductDetails?> product(String productId) async => products[productId] == null
      ? null
      : ProductDetails(
          id: productId,
          title: productId,
          description: '',
          price: products[productId]!,
          rawPrice: 3900,
          currencyCode: 'KRW',
        );

  @override
  Future<void> buy(ProductDetails product) async => _stream.add([_details(product.id, answer)]);

  @override
  Future<void> restore() async => _stream.add([for (final id in restorable) _details(id, PurchaseStatus.restored)]);

  @override
  Future<void> complete(PurchaseDetails purchase) async => completed.add(purchase.productID);
}

/// Ads off: nothing reaches the ads plugin (banner_ad_area_test.dart plays
/// them), and no consent request leaves a timer behind.
Override adsOffOverride() => adServiceProvider.overrideWith((ref) {
      final service = AdService(
        sdk: const GoogleMobileAdsSdk(),
        units: null,
        requestsAllowed: false,
        consent: AdConsent(const UmpConsentSdk()),
      );
      ref.onDispose(service.dispose);
      return service;
    });

/// The detective's key for a save kept under [legacyKey] before profiles
/// (e.g. `AppConstants.progressStorageKey`).
String savedKey(SharedPreferences prefs, String legacyKey) =>
    AppConstants.profileKey(ProfileStore(prefs).read()!.profile.id, legacyKey);

/// The detective's saved JSON under [legacyKey], or null.
String? savedString(SharedPreferences prefs, String legacyKey) =>
    prefs.getString(savedKey(prefs, legacyKey));

/// The entries of the `flutter:` → `assets:` list of a pubspec's [text],
/// each as written (`assets/…/case_02/`), read by its structure: only that
/// list, its comments and blank lines left out, whatever the line endings
/// (LF, or CRLF as a Windows checkout has them). A folder is listed only
/// when this has it exactly.
List<String> pubspecAssetsOf(String text) {
  int indent(String line) => line.length - line.trimLeft().length;
  final out = <String>[];
  int? flutterAt, assetsAt;
  for (final raw in const LineSplitter().convert(text)) {
    final line = raw.trimRight();
    final body = line.trimLeft();
    if (body.isEmpty || body.startsWith('#')) continue;
    final at = indent(line);
    if (flutterAt == null) {
      if (at == 0 && body == 'flutter:') flutterAt = 0;
      continue;
    }
    if (at <= flutterAt) break; // the next top-level key: the section is over
    if (assetsAt == null) {
      if (body == 'assets:') assetsAt = at;
      continue;
    }
    if (at <= assetsAt && !body.startsWith('- ')) break; // the next key of `flutter:`
    if (!body.startsWith('- ')) continue;
    var entry = body.substring(2).trim();
    final comment = entry.indexOf(' #');
    if (comment >= 0) entry = entry.substring(0, comment).trim();
    if (entry.length >= 2 && (entry[0] == '"' || entry[0] == "'") && entry[entry.length - 1] == entry[0]) {
      entry = entry.substring(1, entry.length - 1);
    }
    out.add(entry);
  }
  return out;
}

/// The app's own `flutter: assets:` entries (see [pubspecAssetsOf]).
List<String> pubspecAssets() => pubspecAssetsOf(File('pubspec.yaml').readAsStringSync());

/// Every asset entry the game ships: [pubspecAssets], and the folders of the
/// downloaded seasons' pictures (their season packs, not in the app).
List<String> shippedAssets() => [
  ...pubspecAssets(),
  ...{
    for (final p in seasonPackManifests.values)
      for (final f in p.files) f.path.substring(0, f.path.lastIndexOf('/') + 1),
  },
];

/// The entries of [assets] that name nothing on disk (a folder entry ends
/// in `/` and must be a folder; any other, a file).
List<String> missingAssets(Iterable<String> assets) => [
  for (final a in assets)
    if (a.endsWith('/')
        ? FileSystemEntity.typeSync(a.substring(0, a.length - 1)) != FileSystemEntityType.directory
        : FileSystemEntity.typeSync(a) != FileSystemEntityType.file)
      a,
];

/// A picture file's size in pixels (PNG, the game's WebP, JPEG), read whole
/// from its own bytes (null: not a valid picture).
(double, double)? imageSize(String file) {
  try {
    final info = ImageFileCheck.file(file);
    return (info.width.toDouble(), info.height.toDouble());
  } on ImageFileProblem {
    return null;
  }
}

/// Why each of [places]' pictures cannot be bundled: missing on disk, in
/// no folder (nor as a file) of [shippedAssets], or of another pixel size
/// than the place says (`SeasonContentValidator` leaves the files to the
/// tests).
List<String> placeAssetProblems(Map<String, ScenePlace> places) {
  final listed = shippedAssets();
  return [
    for (final MapEntry(key: id, value: p) in places.entries)
      if (!File(p.file).existsSync())
        '$id: ${p.file} is not on disk'
      else if (!listed.any((a) => a == p.file || (a.endsWith('/') && p.file.startsWith(a) && !p.file.substring(a.length).contains('/'))))
        '$id: ${p.file} is not listed in pubspec.yaml'
      else if (imageSize(p.file) case final size when size != (p.pixels.width, p.pixels.height))
        '$id: ${p.file} is $size pixels, not (${p.pixels.width}, ${p.pixels.height})',
  ];
}

/// Text as a reader sees it, in a plain or a rich [Text]. Notebook and
/// evidence English is rich text (harder words open their meaning), and
/// `find.text` reads the screen-reader labels of those words ("… (tap for
/// meaning)") instead of the words themselves.
/// A puzzle's question is set one sentence a line ([Formatters.sentenceLines]):
/// it reads the same, so it is found by its words as written.
Finder findReadable(String text) => find.byWidgetPredicate(
  (w) {
    if (w is! Text) return false;
    final shown = w.data ?? w.textSpan?.toPlainText(includeSemanticsLabels: false);
    // (And any reading text is set sentence by sentence: `readingLines`.)
    return shown == text || shown?.replaceAll('\n', ' ') == text.replaceAll('\n', ' ');
  },
  description: 'text "$text" (as read)',
);

/// Like [findReadable], for a part of the text.
Finder findReadableContaining(String part) => find.byWidgetPredicate(
  (w) =>
      w is Text &&
      (w.data ?? w.textSpan?.toPlainText(includeSemanticsLabels: false) ?? '').replaceAll('\n', ' ').contains(part.replaceAll('\n', ' ')),
  description: 'text containing "$part" (as read)',
);

/// Right after a new detective's registration: How to Play is there (its
/// first page), and SKIP goes on — to the season's casebook, as
/// registration did before it. Pumps through the page change.
Future<void> skipHowToPlay(WidgetTester t) async {
  for (var i = 0; i < 20 && find.byKey(const ValueKey('how-to-play-welcome')).evaluate().isEmpty; i++) {
    await t.pump(const Duration(milliseconds: 50));
  }
  expect(find.byKey(const ValueKey('how-to-play-welcome')), findsOneWidget, reason: 'How to Play comes first');
  await t.tap(find.text('SKIP'));
  for (var i = 0; i < 24; i++) {
    await t.pump(const Duration(milliseconds: 50));
  }
}

/// The way to ask for the next hint: the link under a puzzle ("Get a Free
/// Hint", then "Get More Hints") or, [upper], the final case's button.
Finder hintAction({bool upper = false}) => find.byWidgetPredicate(
  (w) =>
      w is Text &&
      (upper
              ? const {'GET A FREE HINT', 'GET MORE HINTS'}
              : const {'Get a Free Hint', 'Get More Hints'})
          .contains(w.data),
  description: 'the hint ${upper ? 'button' : 'link'}',
);

/// GET MORE HINTS, in the coins dialog of a hint that costs coins.
final tipSheetButton = find.byWidgetPredicate(
  (w) => w is CompactButton && w.label == 'GET MORE HINTS',
  description: 'the hint dialog GET MORE HINTS button',
);

/// After asking for a hint: a free hint is already on the page (no dialog);
/// a hint that costs coins is taken with GET MORE HINTS, which closes the dialog and
/// writes it on the page.
Future<void> takeTipFromSheet(WidgetTester t) async {
  await t.pump(const Duration(milliseconds: 400));
  if (tipSheetButton.evaluate().isEmpty) {
    await t.pump(const Duration(milliseconds: 500));
    return;
  }
  await t.ensureVisible(tipSheetButton);
  await t.pump();
  await t.tap(tipSheetButton);
  await t.pump();
  await t.pump(const Duration(milliseconds: 500));
}

/// Whether [seasonId] is a season written by hand (London, Paris): not one
/// made from its plans (the Rome integration on, `generatedSeasons`; Seoul,
/// Season 5, `SeasonCatalog.partialSeasons`), whose pictures are its places'
/// files, not `Artwork` scenes, and whose content is checked and played by
/// `generated_seasons_test.dart` (Seoul: `test/sandbox/s5_seoul_*`).
bool handMadeSeason(String seasonId) =>
    !generatedSeasons.any((s) => s.id == seasonId) && !SeasonCatalog.partialSeasons.any((s) => s.id == seasonId);

/// The bundled cases of the seasons written by hand ([handMadeSeason]).
List<Episode> handMadeBundled() => [for (final e in MockEpisodeRepository.bundled()) if (handMadeSeason(e.seasonId)) e];
