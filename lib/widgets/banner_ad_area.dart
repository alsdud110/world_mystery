import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';

import '../core/theme/app_colors.dart';
import '../core/utils/ad_service.dart';
import '../features/game/game_providers.dart';

/// How a loaded banner is drawn: the plugin's [AdWidget] in the app.
final bannerAdViewProvider = Provider<Widget Function(BannerAd ad)>((ref) => (ad) => AdWidget(ad: ad));

/// A page with a banner ad under it, only on the pages allowed one (the
/// archives, the investigation board, the case files, a mission's quiet
/// steps (its place page and its solved page) and the Discovery Moment
/// after a solve). Never a story scene, a letter being opened, a search, a
/// talk or a puzzle: nothing the player handles sits beside an ad. Each
/// page that shows one wraps its own body; there is no app-wide banner.
///
/// A page whose steps differ wraps itself once and turns the banner on and
/// off with [enabled], so the page itself is never rebuilt when it comes
/// or goes.
///
/// A page covered by another (a dialog, a sheet, the next page) gives its
/// banner up, so no ad is ever left out of sight under something else, and
/// asks for a new one when it is on top again.
///
/// The page is [child], as it was. Only once an ad has loaded does a strip
/// for it open below the page (which then gives up its bottom inset to the
/// strip); while loading, when ads are off ([AdService]) or the ad does not
/// load, nothing is shown and nothing waits. Ads start here, the first time
/// a page needs one ([AdService.start]).
///
/// The ad is the standard banner ([size], 320×50), centred at the bottom
/// and drawn at its own size: never stretched, shrunk or cut. A page too
/// narrow for it gets none.
///
/// Each area owns its own [BannerSlot]: its ad is drawn in one place only,
/// released when the page goes, and asked for afresh when the page comes
/// back, or when the page grows wide enough for it again.
class BannerAdArea extends ConsumerStatefulWidget {
  const BannerAdArea({super.key, required this.child, this.enabled = true});

  final Widget child;

  /// Whether this step of the page has a banner: off, none is asked for
  /// and one shown is released.
  final bool enabled;

  /// The banner's size: AdMob's standard banner.
  static const size = AdSize.banner;

  @override
  ConsumerState<BannerAdArea> createState() => _BannerAdAreaState();
}

class _BannerAdAreaState extends ConsumerState<BannerAdArea> {
  BannerSlot? _slot;

  /// Whether the page is wide enough for the banner, when last measured.
  bool _fits = false;

  /// Whether the page is on top (no route over it), when last looked at.
  bool _onTop = true;

  /// Whether the page wanted a banner (on, wide enough and on top), when last settled.
  bool? _wants;

  /// Counts the asks: an answer to an earlier one is dropped.
  int _asked = 0;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final size = MediaQuery.sizeOf(context);
    final pad = MediaQuery.paddingOf(context);
    _fits = size.width - pad.left - pad.right >= BannerAdArea.size.width;
    // Outside any route (a bare widget), it is on top.
    _onTop = ModalRoute.isCurrentOf(context) ?? true;
    _settle();
  }

  @override
  void didUpdateWidget(BannerAdArea oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.enabled != widget.enabled) _settle();
  }

  /// Asks for a banner when one is now wanted, releases it when not.
  void _settle() {
    final wants = widget.enabled && _fits && _onTop;
    if (wants == _wants) return;
    _wants = wants;
    _asked++;
    _drop();
    if (wants) _load();
  }

  Future<void> _load() async {
    final asked = _asked;
    final service = ref.read(adServiceProvider);
    if (!await service.start() || !_current(asked)) return;
    final slot = _slot = service.banner(BannerAdArea.size)..addListener(_changed);
    unawaited(slot.load());
  }

  bool _current(int asked) => mounted && asked == _asked;

  void _changed() {
    if (mounted) setState(() {});
  }

  /// Releases the banner (its ad, a load still under way).
  void _drop() {
    final slot = _slot;
    _slot = null;
    slot
      ?..removeListener(_changed)
      ..dispose();
  }

  @override
  void dispose() {
    _asked++;
    _drop();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final slot = _slot;
    final ad = slot?.ad;
    return Column(
      children: [
        Expanded(
          // The page keeps its place in the tree whether or not a banner is under it.
          child: MediaQuery.removePadding(context: context, removeBottom: ad != null, child: widget.child),
        ),
        if (slot != null && ad != null)
          DecoratedBox(
            key: const ValueKey('banner-ad'),
            // A dark strip exactly the ad's height; the system inset below it apart.
            decoration: const BoxDecoration(color: AppColors.nightBottom),
            child: SafeArea(
              top: false,
              child: Center(
                heightFactor: 1,
                child: SizedBox(
                  width: slot.size.width.toDouble(),
                  height: slot.size.height.toDouble(),
                  child: KeyedSubtree(key: ObjectKey(ad), child: ref.watch(bannerAdViewProvider)(ad)),
                ),
              ),
            ),
          ),
      ],
    );
  }
}
