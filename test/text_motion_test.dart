import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:world_mystery/widgets/text_motion.dart';

/// lib/widgets/text_motion.dart: the words are always one ordinary Text
/// (found, read whole), the motion painted over it and gone when done, and
/// none at all with reduced motion.
void main() {
  const style = TextStyle(fontSize: 20, color: Color(0xFFD4AF37));

  Future<void> show(WidgetTester t, Widget child, {bool reduced = false}) => t.pumpWidget(MaterialApp(
        home: MediaQuery(
          data: MediaQueryData(disableAnimations: reduced),
          child: Scaffold(body: Center(child: child)),
        ),
      ));

  group('LetterRise', () {
    testWidgets('half way: the line is found once and read whole; the letters are painted over it', (t) async {
      final semantics = t.ensureSemantics();
      await show(t, const LetterRise('You Made It!', progress: 0.5, style: style));
      expect(find.text('You Made It!'), findsOneWidget);
      expect(t.widget<Text>(find.text('You Made It!')).style!.color, Colors.transparent);
      expect(find.bySemanticsLabel('You Made It!'), findsOneWidget);
      expect(find.descendant(of: find.byType(LetterRise), matching: find.byType(CustomPaint)), findsWidgets);
      semantics.dispose();
    });

    testWidgets('done, or reduced motion: just the Text in its own colour', (t) async {
      for (final (progress, reduced) in [(1.0, false), (0.0, true)]) {
        await show(t, const LetterRise('You Made It!', progress: 0, style: style), reduced: reduced);
        await show(t, LetterRise('You Made It!', progress: progress, style: style), reduced: reduced);
        expect(t.widget<Text>(find.text('You Made It!')).style!.color, style.color);
        expect(find.descendant(of: find.byType(LetterRise), matching: find.byType(Stack)), findsNothing);
      }
    });
  });

  group('CountUpText', () {
    const line = '+60 XP   ·   +10 COINS';
    const key = ValueKey('reward');

    testWidgets('half way: the keyed Text holds the whole line; the numbers shown count', (t) async {
      await show(t, const CountUpText(line, textKey: key, progress: 0.3, style: style));
      expect(t.widget<Text>(find.byKey(key)).data, line);
      expect(find.text(line), findsOneWidget, reason: 'the count never shows the line twice');
      final shown = t.widgetList<Text>(find.byType(Text)).map((w) => w.data).firstWhere((d) => d != line);
      expect(shown, matches(RegExp(r'^\+\d+ XP   ·   \+\d+ COINS$')));
      expect(shown, isNot(line));
    });

    testWidgets('done, or reduced motion: only the keyed Text, in its colour', (t) async {
      for (final (progress, reduced) in [(1.0, false), ((1.0 - 0.8) / 0.2, false), (0.2, true)]) {
        await show(t, CountUpText(line, textKey: key, progress: progress, style: style), reduced: reduced);
        expect(find.byType(Text), findsOneWidget);
        expect(t.widget<Text>(find.byKey(key)).style!.color, style.color);
      }
    });
  });

  group('BlurIn, DrawIn, GoldSheen', () {
    testWidgets('under way: blurred, clipped, lit; the Text inside all along', (t) async {
      await show(t, const BlurIn(progress: 0.3, child: Text('WORLD')));
      expect(find.byType(ImageFiltered), findsOneWidget);
      await show(t, const DrawIn(progress: 0.5, child: SizedBox(width: 100, height: 2)));
      expect(find.descendant(of: find.byType(DrawIn), matching: find.byType(ClipRect)), findsOneWidget);
      await show(t, const GoldSheen(progress: 0.5, child: Text('SEASON COMPLETE')));
      expect(find.byType(ShaderMask), findsOneWidget);
      expect(find.text('SEASON COMPLETE'), findsOneWidget);
    });

    testWidgets('done, or reduced motion: the child alone', (t) async {
      for (final (progress, reduced) in [(1.0, false), (0.3, true)]) {
        await show(t, BlurIn(progress: progress, child: const Text('WORLD')), reduced: reduced);
        expect(find.byType(ImageFiltered), findsNothing);
        await show(t, DrawIn(progress: progress, child: const SizedBox(width: 100, height: 2)), reduced: reduced);
        expect(find.descendant(of: find.byType(DrawIn), matching: find.byType(ClipRect)), findsNothing);
        await show(t, GoldSheen(progress: progress, child: const Text('SEASON COMPLETE')), reduced: reduced);
        expect(find.byType(ShaderMask), findsNothing);
      }
    });
  });
}
