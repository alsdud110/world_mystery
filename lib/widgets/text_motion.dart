import 'dart:ui' as ui;

import 'package:flutter/material.dart';

import '../core/theme/app_motion.dart';

/// Text that moves at the game's rewarding moments, every one driven by its
/// screen's own animation ([progress], 0 → 1): a tap that finishes the
/// moment finishes the words too, and with reduced motion they are simply
/// there ([AppMotion.reduced]).
///
/// The words are always one ordinary [Text] (what a screen reader reads, at
/// once, and what `find.text` finds); the motion is painted over it, hidden
/// from semantics, and gone when it is done.

// A screen's interval ends a hair short of 1 ((1.0 - 0.8) / 0.2): that is done.
double _done(BuildContext context, double progress) =>
    AppMotion.reduced(context) || progress > 1 - 1e-6 ? 1 : progress.clamp(0.0, 1.0);

/// The words come out of a haze: blurred, then sharp (a first look).
class BlurIn extends StatelessWidget {
  const BlurIn({super.key, required this.progress, required this.child, this.sigma = 6});

  final double progress;
  final double sigma;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final s = sigma * (1 - Curves.easeOut.transform(_done(context, progress)));
    if (s < 0.05) return child;
    return ImageFiltered(imageFilter: ui.ImageFilter.blur(sigmaX: s, sigmaY: s), child: child);
  }
}

/// Each letter rises into place a little after the one before (a cheer).
class LetterRise extends StatelessWidget {
  const LetterRise(this.text, {super.key, required this.progress, required this.style, this.textAlign = TextAlign.center});

  final String text;
  final double progress;
  final TextStyle style;
  final TextAlign textAlign;

  @override
  Widget build(BuildContext context) {
    final p = _done(context, progress);
    if (p >= 1) return Text(text, style: style, textAlign: textAlign);
    final full = DefaultTextStyle.of(context).style.merge(style);
    return Stack(
      children: [
        Text(text, style: style.copyWith(color: Colors.transparent, shadows: const []), textAlign: textAlign),
        Positioned.fill(
          child: ExcludeSemantics(
            child: CustomPaint(
              painter: _LettersPainter(
                text: text,
                style: full,
                textAlign: textAlign,
                textScaler: MediaQuery.textScalerOf(context),
                textDirection: Directionality.of(context),
                progress: p,
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _LettersPainter extends CustomPainter {
  _LettersPainter({
    required this.text,
    required this.style,
    required this.textAlign,
    required this.textScaler,
    required this.textDirection,
    required this.progress,
  });

  final String text;
  final TextStyle style;
  final TextAlign textAlign;
  final TextScaler textScaler;
  final TextDirection textDirection;
  final double progress;

  /// The share of the whole each letter takes to rise; the rest is the stagger.
  static const _span = 0.5;

  @override
  void paint(Canvas canvas, Size size) {
    // Laid out as the Text under it is, so each letter lands on its own glyph.
    final whole = TextPainter(
      text: TextSpan(text: text, style: style),
      textAlign: textAlign,
      textDirection: textDirection,
      textScaler: textScaler,
    )..layout(maxWidth: size.width);
    final letters = text.characters.toList();
    var at = 0;
    for (final (i, c) in letters.indexed) {
      final from = at;
      at += c.length;
      if (c.trim().isEmpty) continue;
      final start = letters.length < 2 ? 0.0 : i / (letters.length - 1) * (1 - _span);
      final t = AppMotion.lineCurve.transform(((progress - start) / _span).clamp(0.0, 1.0));
      if (t == 0) continue;
      final boxes = whole.getBoxesForSelection(TextSelection(baseOffset: from, extentOffset: at));
      if (boxes.isEmpty) continue;
      final one = TextPainter(text: TextSpan(text: c, style: style), textDirection: textDirection, textScaler: textScaler)..layout();
      final where = Offset(boxes.first.left, boxes.first.top + AppMotion.lineRise * (1 - t));
      canvas.saveLayer(where & one.size, Paint()..color = Color.fromRGBO(0, 0, 0, t));
      one.paint(canvas, where);
      canvas.restore();
      one.dispose();
    }
    whole.dispose();
  }

  @override
  bool shouldRepaint(_LettersPainter old) => old.progress != progress || old.text != text || old.style != style;
}

/// Every number in [text] counts up from zero ("+60 XP · +10 COINS").
/// [textKey] goes on the [Text] that holds the whole line.
class CountUpText extends StatelessWidget {
  const CountUpText(this.text, {super.key, this.textKey, required this.progress, required this.style, this.textAlign = TextAlign.center});

  final String text;
  final Key? textKey;
  final double progress;
  final TextStyle style;
  final TextAlign textAlign;

  @override
  Widget build(BuildContext context) {
    final p = _done(context, progress);
    if (p >= 1) return Text(text, key: textKey, style: style, textAlign: textAlign);
    final t = Curves.easeOutCubic.transform(p);
    final counted = text.replaceAllMapped(RegExp(r'\d+'), (m) => '${(int.parse(m[0]!) * t).round()}');
    return Stack(
      children: [
        Text(text, key: textKey, style: style.copyWith(color: Colors.transparent, shadows: const []), textAlign: textAlign),
        Positioned.fill(child: ExcludeSemantics(child: Text(counted, style: style, textAlign: textAlign))),
      ],
    );
  }
}

/// [child] drawn in from the left, as a pen draws a line under a title.
class DrawIn extends StatelessWidget {
  const DrawIn({super.key, required this.progress, required this.child});

  final double progress;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final p = _done(context, progress);
    if (p >= 1) return child;
    return ClipRect(clipper: _FromLeft(Curves.easeInOut.transform(p)), child: child);
  }
}

class _FromLeft extends CustomClipper<Rect> {
  const _FromLeft(this.share);

  final double share;

  @override
  Rect getClip(Size size) => Rect.fromLTWH(0, 0, size.width * share, size.height);

  @override
  bool shouldReclip(_FromLeft old) => old.share != share;
}

/// One band of light passes over [child], once (a season complete).
class GoldSheen extends StatelessWidget {
  const GoldSheen({super.key, required this.progress, required this.child, this.light = const Color(0xFFFFF6D8)});

  final double progress;
  final Color light;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final p = _done(context, progress);
    if (p <= 0 || p >= 1) return child;
    // The band starts off the left edge and leaves off the right one.
    final x = -0.4 + 1.8 * Curves.easeInOut.transform(p);
    return ShaderMask(
      blendMode: BlendMode.srcATop,
      shaderCallback: (bounds) => LinearGradient(
        colors: [light.withValues(alpha: 0), light.withValues(alpha: 0.9), light.withValues(alpha: 0)],
        stops: [x - 0.2, x, x + 0.2].map((s) => s.clamp(0.0, 1.0)).toList(),
      ).createShader(bounds),
      child: child,
    );
  }
}
