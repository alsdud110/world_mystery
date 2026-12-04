import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/router/app_router.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text.dart';
import '../../core/theme/app_tokens.dart';
import '../../core/utils/audio_service.dart';
import '../../core/utils/formatters.dart';
import '../../data/mock/season_catalog.dart';
import '../../data/models/difficulty.dart';
import '../../data/models/history_reveal.dart';
import '../../data/models/mission.dart';
import '../../data/models/season.dart';
import '../../widgets/text_motion.dart';
import '../../widgets/art_assets.dart';
import '../../widgets/badge_medal.dart';
import '../../widgets/detective_character.dart';
import '../../widgets/ink_icon.dart';
import '../../widgets/landmark_art.dart';
import '../../widgets/letter_card.dart';
import '../../widgets/paper.dart';
import '../../widgets/place_art.dart';
import '../../widgets/desk_background.dart';
import '../../widgets/game_button.dart';
import '../../widgets/game_dialog.dart';
import '../../widgets/train_ticket.dart';
import '../game/game_controller.dart';
import '../game/game_providers.dart';
import '../season/next_level_question.dart';
import '../season/season_actions.dart';
import '../season/season_overview.dart';
import 'detective_report.dart';
import '../../data/models/detective_name.dart';
import '../../core/utils/reading_lines.dart';

/// A historical season's REAL HISTORY / IN THIS MYSTERY of a case, by case
/// id: none in any other season, so their Case Closed file is as before.
final historyRevealProvider = Provider.family<HistoryReveal?, String>((ref, episodeId) => SeasonCatalog.historyReveal(episodeId));

/// Kid-facing result, designed as a detective's case file rather than a
/// score sheet — pretty enough that parents want to share a screenshot.
class CaseSolvedScreen extends ConsumerStatefulWidget {
  const CaseSolvedScreen({super.key, this.settled = false});

  /// Come back to (the app reopened on it), not just solved: the file is
  /// already closed and stamped, and nothing is played again.
  final bool settled;

  @override
  ConsumerState<CaseSolvedScreen> createState() => _CaseSolvedScreenState();
}

class _CaseSolvedScreenState extends ConsumerState<CaseSolvedScreen> with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(vsync: this, duration: const Duration(milliseconds: 2800))
    ..addListener(_stampDown);

  /// The stamp comes down over 0.3..0.45 of the page and meets the paper at
  /// its end (about 1.26 s in).
  static const _stampLands = 0.45;
  bool _stamped = false;

  /// The season this report was opened in. GO TO PARIS plays another one a
  /// moment before the next page replaces this one: meanwhile only the desk
  /// shows, never this file with the other season's case.
  late final String _seasonId = ref.read(seasonInfoProvider).id;

  /// Once, as the stamp meets the paper (at once with reduced motion, when
  /// the closed file is simply there).
  void _stampDown() {
    if (_stamped || _c.value < _stampLands) return;
    _stamped = true;
    ref.read(audioServiceProvider).play(GameSound.caseStamp);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Reduced motion: the closed file is simply there, stamp and all.
    if (_c.isDismissed && (MediaQuery.maybeDisableAnimationsOf(context) ?? false)) _c.value = 1;
  }

  @override
  void initState() {
    super.initState();
    _seasonId; // the season it shows, fixed now
    _episodeId; // and the case
    if (widget.settled) {
      _stamped = true; // the stamp came down when the case was solved
      _c.value = 1;
    } else {
      // The store review (iOS, the first cases closed), once the file is
      // down: never over the stamp, never on a file come back to.
      _c.addStatusListener(_askForReview);
      _c.forward();
    }
  }

  /// The case this file closes, fixed now (as [_seasonId]).
  late final String _episodeId = ref.read(currentEpisodeProvider).id;

  void _askForReview(AnimationStatus status) {
    if (status != AnimationStatus.completed) return;
    _c.removeStatusListener(_askForReview);
    ref.read(reviewPromptProvider).afterCaseClosed(_episodeId);
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  Animation<double> _iv(double a, double b, [Curve curve = Curves.easeOutCubic]) => CurvedAnimation(
    parent: _c,
    curve: Interval(a, b, curve: curve),
  );

  /// The report grades nothing, so it opens without a gate.
  void _openParentReport() => context.push(Routes.report);

  Future<void> _playAgain() async {
    final ok = await GameDialog.confirm(
      context,
      title: 'Play the case again?',
      message: 'Your clues and results will be cleared.',
      confirmLabel: 'Play again',
      cancelLabel: 'Cancel',
    );
    if (ok && mounted) {
      ref.read(gameControllerProvider.notifier).playAgain();
      context.go(Routes.episodes);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (ref.watch(seasonInfoProvider).id != _seasonId) {
      return const Scaffold(body: DeskBackground(child: SizedBox.expand()));
    }
    final report = DetectiveReport.from(ref.watch(currentEpisodeProvider), ref.watch(gameControllerProvider));
    final catalog = ref.watch(episodeCatalogProvider);
    final at = catalog.indexWhere((e) => e.id == report.episode.id);
    final nextCase = at >= 0 && at + 1 < catalog.length ? catalog[at + 1] : null;
    // On to the investigation board, where the solved case lands and the
    // next case waits under BEGIN INVESTIGATION (the same taps as through
    // the case files). Only when the board's current case is the next case:
    // a case played again keeps OPEN CASE NN opening case NN's file.
    final toBoard = nextCase == null || ref.watch(seasonOverviewProvider).currentCase?.id == nextCase.id;
    final season = ref.watch(seasonInfoProvider);
    // The season goes on, but its next case is not in the game yet: said so
    // plainly, never offered as a case to open.
    final comingNext = nextCase == null && catalog.length < (season.plannedCases ?? 0) ? catalog.length + 1 : null;
    // The season's last case, and the season complete: its report points on
    // to the next season (GO TO PARIS, or Paris coming soon). Every other
    // report is as it always was.
    final next = ref.watch(nextSeasonProvider);
    final finale = nextCase == null && next != null && ref.watch(seasonOverviewProvider).complete ? next : null;
    // The last case of the last season there is (Paris, for now): the
    // season is complete and nothing comes after it yet.
    final seasonDone = nextCase == null && next == null && ref.watch(seasonOverviewProvider).complete;
    final paper = _iv(0, 0.25);
    // The detective who closed it rises behind the file as it lands, just
    // before the stamp comes down.
    final detective = _iv(0.15, 0.38);
    final stamp = _iv(0.3, 0.45, Curves.easeInCubic);
    // The pen underlines the title once the paper is down, before the stamp.
    final underline = _iv(0.12, 0.32, Curves.linear);
    // One light over SEASON COMPLETE as it comes in.
    final sheen = _iv(0.84, 1, Curves.linear);
    final xp = _iv(0.4, 0.75);
    final badge = _iv(0.6, 0.85);
    final footer = _iv(0.8, 1);

    return Scaffold(
      // The closed case file on the detective's desk (the same walnut desk as
      // the WELL DONE moment and the season board), not the night sky.
      body: DeskBackground(
        child: SafeArea(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 520),
              child: AnimatedBuilder(
                animation: _c,
                builder: (context, _) => ListView(
                  padding: const EdgeInsets.fromLTRB(AppSpace.lg, AppSpace.lg, AppSpace.lg, AppSpace.xxl),
                  children: [
                    Opacity(
                      opacity: paper.value.clamp(0, 1),
                      child: Transform.translate(
                        offset: Offset(0, 60 * (1 - paper.value)),
                        child: _CaseFile(
                          report: report,
                          city: season.city,
                          detective: detective.value,
                          stamp: stamp.value,
                          underline: underline.value,
                          xpShown: (report.xp * xp.value).round(),
                          badgePop: badge.value,
                          history: ref.watch(historyRevealProvider(report.episode.id)),
                          level: ref.watch(seasonDifficultyProvider(_seasonId)),
                        ),
                      ),
                    ),
                    const SizedBox(height: AppSpace.xl),
                    Opacity(
                      opacity: footer.value,
                      child: Column(
                        children: [
                          if (finale != null)
                            _SeasonFinale(
                              season: season,
                              next: finale,
                              ticketIn: footer.value,
                              onGo: () => SeasonActions.goToSeason(context, ref, finale),
                              onBoard: () => context.go(Routes.season),
                              onReport: _openParentReport,
                              onNotebook: () => context.push(Routes.notebook),
                              onPlayAgain: _playAgain,
                            )
                          else ...[
                            if (seasonDone) ...[
                              // The whole season solved: said so, with its
                              // last words, and the way to the archives.
                              GoldSheen(
                                progress: sheen.value,
                                child: Text(
                                  '${season.label} COMPLETE',
                                  key: const ValueKey('season-complete'),
                                  style: AppText.mark(color: AppColors.goldLight, size: 20),
                                  textAlign: TextAlign.center,
                                ),
                              ),
                              const SizedBox(height: AppSpace.sm),
                              for (final line in season.finale.isEmpty ? season.outro : season.finale)
                                Text(readingLines(line), style: AppText.cinematicPrompt(size: 20), textAlign: TextAlign.center),
                            ] else
                            // What the case left unanswered is told by the post-case
                            // scene before this report (Episode.hook is not repeated
                            // here: it would echo that scene, or spoil the next case).
                            Text(
                              '${season.city} needs you again.',
                              style: AppText.cinematicPrompt(size: 22),
                              textAlign: TextAlign.center,
                            ),
                            if (comingNext != null) ...[
                              const SizedBox(height: AppSpace.sm),
                              // Its title when the season tells it (a title
                              // only: the case is not in the game yet).
                              if (season.upcomingTitles[comingNext] case final title?) ...[
                                Text.rich(
                                  AppText.liningDigits('CASE ${comingNext.toString().padLeft(2, '0')} · ${title.toUpperCase()}', AppText.mark(color: AppColors.goldLight, size: 17)),
                                  key: const ValueKey('next-case-title'),
                                  textAlign: TextAlign.center,
                                ),
                                const SizedBox(height: AppSpace.xs),
                                Text(
                                  'COMING SOON',
                                  key: const ValueKey('next-case-coming-soon'),
                                  style: AppText.eyebrow(color: AppColors.goldLight),
                                  textAlign: TextAlign.center,
                                ),
                              ] else
                                Text(
                                  'CASE ${comingNext.toString().padLeft(2, '0')} · COMING SOON',
                                  key: const ValueKey('next-case-coming-soon'),
                                  style: AppText.eyebrow(color: AppColors.goldLight),
                                  textAlign: TextAlign.center,
                                ),
                            ],
                            const SizedBox(height: 16),
                            // The child's next step is the primary action: on to the
                            // next case (after the last case of the season, the
                            // season's completed investigation board).
                            GameButton(
                              label: nextCase != null ? 'OPEN CASE ${nextCase.numberLabel}' : 'INVESTIGATION BOARD',
                              glyph: nextCase != null ? InkGlyph.folder : InkGlyph.pin,
                              arrow: true,
                              singleLine: true,
                              style: GameButtonStyle.glass,
                              tap: TapRole.primary,
                              onPressed: () => context.go(toBoard ? Routes.season : Routes.caseFile(nextCase.id)),
                            ),
                            if (seasonDone) ...[
                              const SizedBox(height: AppSpace.sm),
                              GameButton(
                                key: const ValueKey('to-archives'),
                                label: 'DETECTIVE ARCHIVES',
                                glyph: InkGlyph.seal,
                                singleLine: true,
                                style: GameButtonStyle.outline,
                                onPressed: () => context.go(Routes.seasons),
                              ),
                            ],
                            const SizedBox(height: AppSpace.md),
                            // For grown-ups: secondary.
                            GameButton(
                              label: 'VIEW MY DETECTIVE REPORT',
                              singleLine: true, // one line on a 360-wide phone
                              style: GameButtonStyle.outline,
                              onPressed: _openParentReport,
                            ),
                            const SizedBox(height: AppSpace.sm),
                            Row(
                              children: [
                                Expanded(
                                  child: InkTextButton(
                                    label: 'Notebook',
                                    glyph: InkGlyph.notebook,
                                    color: AppColors.paperLight.withValues(alpha: 0.75),
                                    onPressed: () => context.push(Routes.notebook),
                                  ),
                                ),
                                // Custom Asset Required: a replay glyph.
                                Expanded(
                                  child: InkTextButton(
                                    label: 'Play again',
                                    color: AppColors.paperLight.withValues(alpha: 0.75),
                                    onPressed: _playAgain,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Under the last case's report, once its season is complete: the season's
/// finale lines, the train ticket on to the next season's city (the same
/// ticket as in that season's opening), and the way there. GO TO PARIS is
/// the one strong action while the next season can be played; while it
/// cannot (not released, and no operator preview), the ticket is stamped
/// COMING SOON and the completed board leads instead. The report for
/// grown-ups, the notebook and Play again stay, quieter.
class _SeasonFinale extends ConsumerWidget {
  const _SeasonFinale({
    required this.season,
    required this.next,
    required this.ticketIn,
    required this.onGo,
    required this.onBoard,
    required this.onReport,
    required this.onNotebook,
    required this.onPlayAgain,
  });

  final Season season;
  final SeasonAvailability next;

  /// How far the ticket has come in (0..1).
  final double ticketIn;
  final VoidCallback onGo;
  final VoidCallback onBoard;
  final VoidCallback onReport;
  final VoidCallback onNotebook;
  final VoidCallback onPlayAgain;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final open = next.canEnter;
    final to = next.season.city.toUpperCase();
    final name = ref.watch(detectiveProfileProvider).detectiveName;
    final quiet = AppColors.paperLight.withValues(alpha: 0.75);
    final lines = season.finale.isEmpty ? ['${season.city} needs you again.'] : season.finale;
    return Column(
      children: [
        for (final line in lines)
          Text(readingLines(line), style: AppText.cinematicPrompt(size: 22), textAlign: TextAlign.center),
        const SizedBox(height: AppSpace.md),
        // Small beside the case file: held out, not a second certificate.
        Semantics(
          label: 'Train ticket, ${season.city} to ${next.season.city}${open ? '' : ', coming soon'}',
          excludeSemantics: true,
          child: Transform.translate(
            offset: Offset(-24 * (1 - ticketIn), 0),
            child: Transform.rotate(
              angle: -0.04,
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: TrainTicket(
                  key: const ValueKey('finale-ticket'),
                  from: season.city.toUpperCase(),
                  to: to,
                  passenger: name == null || name.isEmpty ? null : 'DETECTIVE ${name.toUpperCase()}',
                  stamp: open ? null : 'COMING SOON',
                  width: 240,
                ),
              ),
            ),
          ),
        ),
        const SizedBox(height: AppSpace.md),
        Text(
          '${next.season.label} · ${next.season.title.toUpperCase()}',
          key: const ValueKey('finale-next-season'),
          style: AppText.eyebrow(color: AppColors.goldLight),
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 16),
        if (open) ...[
          // Before the next season begins: keep the level or choose another
          // for it (asked once; nothing when there is nothing to ask).
          const NextLevelQuestion(),
          GameButton(
            key: const ValueKey('go-to-next-season'),
            label: 'GO TO $to',
            glyph: InkGlyph.train,
            arrow: true,
            singleLine: true,
            style: GameButtonStyle.glass,
            tap: TapRole.primary,
            onPressed: onGo,
          ),
          const SizedBox(height: AppSpace.md),
          // The season's completed board: its twelve cases, looked back on.
          GameButton(
            label: 'INVESTIGATION BOARD',
            glyph: InkGlyph.pin,
            singleLine: true,
            style: GameButtonStyle.outline,
            onPressed: onBoard,
          ),
        ] else
          // Nothing to press for the city still to come: the board leads.
          GameButton(
            label: 'INVESTIGATION BOARD',
            glyph: InkGlyph.pin,
            arrow: true,
            singleLine: true,
            style: GameButtonStyle.glass,
            tap: TapRole.primary,
            onPressed: onBoard,
          ),
        const SizedBox(height: AppSpace.sm),
        // For grown-ups.
        InkTextButton(label: 'View my detective report', color: quiet, onPressed: onReport),
        Row(
          children: [
            Expanded(
              child: InkTextButton(label: 'Notebook', glyph: InkGlyph.notebook, color: quiet, onPressed: onNotebook),
            ),
            // Custom Asset Required: a replay glyph.
            Expanded(
              child: InkTextButton(label: 'Play again', color: quiet, onPressed: onPlayAgain),
            ),
          ],
        ),
      ],
    );
  }
}

/// The paper case file itself, the player's detective standing behind it,
/// waist up over its top edge (confident: the case is theirs).
class _CaseFile extends StatelessWidget {
  const _CaseFile({
    required this.report,
    required this.city,
    required this.detective,
    required this.stamp,
    this.underline = 1,
    required this.xpShown,
    required this.badgePop,
    this.history,
    this.level = Difficulty.standard,
  });

  final DetectiveReport report;

  /// A historical case's reveal, told at the season's [level].
  final HistoryReveal? history;
  final Difficulty level;

  /// The case's city: its file says whose mystery it is.
  final String city;

  /// How far the detective has come in (0..1).
  final double detective;
  final double stamp;

  /// How much of the line under CASE CLOSED the pen has drawn (0 → 1).
  final double underline;
  final int xpShown;
  final double badgePop;

  @override
  Widget build(BuildContext context) {
    final top = report.topBadge;
    // The case's emblem (Case 01: the Crown), else its small photo.
    final emblem = ArtAssets.caseClosedEmblems[report.episode.id];
    final standing = DetectiveCast.shows(DetectiveMoment.caseSolved);
    // Taller than at a mission's solve (Discovery); less on a short phone.
    final height = MediaQuery.sizeOf(context).height < 700 ? 150.0 : 190.0;
    // The file is laid over the detective's faded waist.
    final behind = standing ? height * 0.8 : 0.0;
    final shown = detective.clamp(0.0, 1.0);
    return Stack(
      clipBehavior: Clip.none,
      children: [
        if (standing)
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            child: Center(
              // Rises a little into place behind the file: no spring.
              child: Opacity(
                opacity: shown,
                child: Transform.translate(
                  offset: Offset(0, 14 * (1 - shown)),
                  child: PlayerDetective(
                    moment: DetectiveMoment.caseSolved,
                    size: height,
                    entrance: false,
                    halo: true,
                    semanticLabel: '${DetectiveName.title(report.detectiveName)}, case solved',
                  ),
                ),
              ),
            ),
          ),
        Container(
          margin: EdgeInsets.only(top: behind),
          padding: const EdgeInsets.all(AppSpace.xl),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [AppColors.paperLight, AppColors.parchment, AppColors.paperShade],
            ),
            borderRadius: BorderRadius.circular(AppRadius.paper),
            border: Border.all(color: AppColors.parchmentDark, width: AppLine.hairline),
            boxShadow: AppShadow.onNight,
          ),
          foregroundDecoration: const RuledFrame(inset: 8),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Custom Asset Required: a brass push-pin for the file corner.
              Text(
                '${city.toUpperCase()} MYSTERY · FILE ${report.episode.numberLabel}',
                style: AppText.eyebrow(color: AppColors.inkBrown),
              ),
              const SizedBox(height: AppSpace.sm),
              Text(
                'CASE CLOSED',
                style: AppText.logo(size: 36, color: AppColors.navy),
                textAlign: TextAlign.center,
              ),
              DrawIn(progress: underline, child: const _Rule()),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: _Field(label: 'Detective', value: report.detectiveName, big: true),
                  ),
                  const SizedBox(width: 12),
                  // The red stamp comes down on the paper beside the name,
                  // never on a picture: the photo or emblem sits below the
                  // case title, where both read whole.
                  Stack(
                    clipBehavior: Clip.none,
                    children: [
                      const SizedBox(key: ValueKey('case-closed-stamp-spot'), width: 112, height: 64),
                      if (stamp > 0)
                        Positioned(
                          left: 0,
                          right: -AppSpace.md,
                          top: 6,
                          child: IgnorePointer(
                            child: Opacity(
                              opacity: stamp.clamp(0, 1),
                              child: Transform.rotate(
                                angle: -0.25,
                                child: Transform.scale(
                                  scale: 2.2 - 1.2 * stamp,
                                  child: const FittedBox(fit: BoxFit.scaleDown, child: _Stamp()),
                                ),
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: AppSpace.xs),
              _Field(label: 'Case', value: report.episode.title.toUpperCase(), name: true),
              if (emblem == null)
                Padding(
                  padding: const EdgeInsets.only(top: AppSpace.md),
                  child: Center(child: _Photo(scene: PlaceArt.pictureOf(report.episode.finalMission))),
                ),
              // What the case was about, alone on the paper, under its title:
              // no frame, no tilt, no shadow.
              if (emblem != null)
                Padding(
                  padding: const EdgeInsets.only(top: AppSpace.md),
                  child: Center(
                    child: LayoutBuilder(
                      builder: (context, box) {
                        final side = (box.maxWidth * 0.42).clamp(96.0, 150.0);
                        // A wide emblem (Paris Case 01's painting) as wide as
                        // it reads, and what its back says under it.
                        final aspect = ArtAssets.caseClosedEmblemAspects[report.episode.id] ?? 1;
                        final width = aspect > 1 ? math.min(box.maxWidth * 0.86, 300.0) : side;
                        final back = SeasonCatalog.lockBox(report.episode.finalMission)?.back;
                        return Column(
                          children: [
                            Image.asset(
                              emblem,
                              key: const ValueKey('case-closed-emblem'),
                              width: width,
                              height: aspect > 1 ? width / aspect : side,
                              fit: BoxFit.contain,
                              semanticLabel: report.episode.allEvidence.last.name,
                              errorBuilder: (context, error, stack) => const SizedBox.shrink(),
                            ),
                            if (back != null) ...[
                              const SizedBox(height: AppSpace.xs),
                              Text(
                                'On the back: $back',
                                key: const ValueKey('case-closed-emblem-back'),
                                textAlign: TextAlign.center,
                                style: AppText.letter(size: 16, color: AppColors.burgundy),
                              ),
                            ],
                          ],
                        );
                      },
                    ),
                  ),
                ),
              const _Rule(),
              _Row(
                label: 'Missions',
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    for (var i = 0; i < report.missionsTotal; i++)
                      InkStar(filled: i < report.missionsCompleted, color: AppColors.gold, size: AppIconSize.regular),
                  ],
                ),
              ),
              _Row(label: 'Clues Found', value: '${report.cluesFound} / ${report.cluesTotal}'),
              _Row(label: 'Evidence', value: '${report.evidenceFound} / ${report.evidenceTotal}'),
              _Row(label: 'Hints', value: report.hasPlayRecord ? '${report.hintsUsed}' : '—'),
              _Row(label: 'Time', value: report.elapsed == null ? '—' : Formatters.clock(report.elapsed!)),
              _Row(
                label: 'XP',
                child: Text(
                  '$xpShown',
                  style: AppText.title(
                    size: 26,
                    color: AppColors.goldDeep,
                  ).copyWith(fontFeatures: const [FontFeature.tabularFigures()]),
                ),
              ),
              if (top != null) ...[
                const _Rule(),
                Row(
                  children: [
                    // The medal is pinned on: a short fade and settle, no spring.
                    Opacity(
                      opacity: badgePop.clamp(0.0, 1.0),
                      child: Transform.scale(
                        scale: 0.85 + 0.15 * badgePop.clamp(0.0, 1.0),
                        child: BadgeMedal(badge: top, size: 70, showLabel: false),
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('BADGE', style: AppText.eyebrow(color: AppColors.inkBrown)),
                          Text(readingLines(top.title.toUpperCase()), style: AppText.title(size: 22)),
                          const SizedBox(height: AppSpace.sm),
                          Wrap(
                            spacing: AppSpace.sm,
                            runSpacing: AppSpace.sm,
                            children: [
                              for (final b in report.badges)
                                if (b != top)
                                  Tooltip(
                                    message: b.title,
                                    child: BadgeMedal(badge: b, size: 30, showLabel: false),
                                  ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ],
              const _Rule(),
              Text('CASE REPORT', style: AppText.mark(color: AppColors.inkBrown)),
              const SizedBox(height: 8),
              Text(readingLines('"${report.caseSummary}"'), style: AppText.letter(size: 18)),
              const SizedBox(height: 14),
              Row(
                children: [
                  Expanded(
                    child: Text('— World Mystery Detective Agency', style: AppText.caption(color: AppColors.inkBrown)),
                  ),
                  const WaxSeal(size: 50),
                ],
              ),
              if (history case final h?) ...[
                const _Rule(),
                _HistoryReveal(reveal: h, level: level),
              ],
            ],
          ),
        ),
      ],
    );
  }
}

/// What really happened, apart from what the mystery made up: two parts of
/// the file, never mixed — REAL HISTORY in the file's own type, with where
/// it comes from; IN THIS MYSTERY in the case notes' hand, said to be made up.
class _HistoryReveal extends StatelessWidget {
  const _HistoryReveal({required this.reveal, required this.level});

  final HistoryReveal reveal;
  final Difficulty level;

  void _sources(BuildContext context) => showGamePopup<void>(
    context: context,
    builder: (context) => GameDialog(
      title: 'SOURCES',
      scrollable: true,
      content: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          for (final s in reveal.sources)
            Padding(
              padding: const EdgeInsets.only(bottom: AppSpace.md),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(readingLines(s.publisher), style: AppText.bodyText(size: 16, weight: FontWeight.w600)),
                  Text(s.title, style: AppText.bodyText(size: 15)),
                  if (s.url ?? s.citation case final where?) SelectableText(where, style: AppText.caption(color: AppColors.inkBrown)),
                ],
              ),
            ),
        ],
      ),
      actions: [GameButton(label: 'CLOSE', onPressed: () => Navigator.of(context).pop())],
    ),
  );

  @override
  Widget build(BuildContext context) {
    return Column(
      key: const ValueKey('history-reveal'),
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Semantics(header: true, child: Text('REAL HISTORY', style: AppText.mark(color: AppColors.navy))),
        const SizedBox(height: AppSpace.sm),
        for (final line in reveal.realHistory)
          Padding(
            padding: const EdgeInsets.only(bottom: AppSpace.sm),
            child: Text(readingLines(line.at(level)), style: AppText.bodyText(size: 17)),
          ),
        if (reveal.sources.isNotEmpty)
          InkTextButton(key: const ValueKey('history-sources'), label: 'SOURCES', color: AppColors.inkBrown, onPressed: () => _sources(context)),
        const _Rule(),
        Semantics(header: true, child: Text('IN THIS MYSTERY', style: AppText.mark(color: AppColors.inkBrown))),
        Text('Made up for this game.', style: AppText.caption(color: AppColors.inkBrown)),
        const SizedBox(height: AppSpace.sm),
        for (final line in reveal.inThisMystery)
          Padding(
            padding: const EdgeInsets.only(bottom: AppSpace.sm),
            child: Text(readingLines(line.at(level)), style: AppText.letter(size: 17)),
          ),
      ],
    );
  }
}

class _Stamp extends StatelessWidget {
  const _Stamp();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: AppSpace.md, vertical: AppSpace.xs),
      decoration: BoxDecoration(
        border: Border.all(color: AppColors.waxRed.withValues(alpha: 0.85), width: AppLine.ink * 1.5),
        borderRadius: BorderRadius.circular(AppRadius.button),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text('SOLVED', style: AppText.logo(size: 22, color: AppColors.waxRed.withValues(alpha: 0.9))),
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              for (var i = 0; i < 3; i++) InkStar(color: AppColors.waxRed.withValues(alpha: 0.9), size: AppIconSize.tiny),
            ],
          ),
        ],
      ),
    );
  }
}

class _Photo extends StatelessWidget {
  const _Photo({required this.scene});

  final MissionScene scene;
  static const height = 150.0;

  @override
  Widget build(BuildContext context) {
    return Transform.rotate(
      angle: 0.05,
      child: Container(
        // A picture shows whole at its own ratio; a drawing stays square.
        width: LandmarkArt.hasPictureOf(scene, solved: 1) ? (height - 10) * LandmarkArt.aspectOfScene(scene, solved: 1) + 10 : height,
        height: height,
        padding: const EdgeInsets.all(5),
        decoration: BoxDecoration(
          color: AppColors.paperLight,
          boxShadow: AppShadow.paperLift,
          borderRadius: BorderRadius.circular(AppRadius.paper),
        ),
        child: LandmarkArt.ofScene(scene, borderRadius: AppRadius.paper, solved: 1),
      ),
    );
  }
}

class _Rule extends StatelessWidget {
  const _Rule();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpace.md),
      child: LayoutBuilder(
        builder: (context, box) {
          final count = (box.maxWidth / 10).floor();
          return Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              for (var i = 0; i < count; i++)
                Container(width: 6, height: 2, color: AppColors.inkBrown.withValues(alpha: 0.4)),
            ],
          );
        },
      ),
    );
  }
}

class _Field extends StatelessWidget {
  const _Field({required this.label, required this.value, this.big = false, this.name = false});

  final String label;
  final String value;
  final bool big;

  /// A name of the world (the case): the display face.
  final bool name;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label.toUpperCase(), style: AppText.eyebrow(color: AppColors.inkBrown)),
        const SizedBox(height: 2),
        // A name is one word: it shrinks to fit rather than breaking
        // mid-word ("MINYOUN / G") on a narrow phone.
        big
            ? FittedBox(
                fit: BoxFit.scaleDown,
                alignment: Alignment.centerLeft,
                child: Text(value, maxLines: 1, style: AppText.title(size: 28)),
              )
            : Text(readingLines(value), style: name ? AppText.placeTitle(size: 21) : AppText.title(size: 20)),
      ],
    );
  }
}

class _Row extends StatelessWidget {
  const _Row({required this.label, this.value, this.child});

  final String label;
  final String? value;
  final Widget? child;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpace.xs),
      child: Row(
        children: [
          Expanded(
            child: Text(readingLines(label), style: AppText.subtitle(color: AppColors.inkBrown)),
          ),
          child ?? Text(readingLines(value ?? ''), style: AppText.title(size: 21)),
        ],
      ),
    );
  }
}
