import 'package:example/main.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

const _sectionIds = <String>[
  'fixed-width',
  'auto-width',
  'min-width',
  'affixes',
  'multiline',
  'preset-sizes',
  'step-granularity',
  'no-wrap',
  'overflow',
  'form',
];

Future<void> _pumpApp(
  WidgetTester tester, {
  Size size = const Size(800, 600),
  double textScale = 1.0,
}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1.0;
  tester.platformDispatcher.textScaleFactorTestValue = textScale;
  addTearDown(() {
    tester.view.resetPhysicalSize();
    tester.view.resetDevicePixelRatio();
    tester.platformDispatcher.clearTextScaleFactorTestValue();
  });

  await tester.pumpWidget(const MyApp());
  await tester.pumpAndSettle();
}

Finder _scrollable(WidgetTester tester) => find.byType(Scrollable).first;

Future<void> _scrollToTop(WidgetTester tester) async {
  tester.state<ScrollableState>(_scrollable(tester)).position.jumpTo(0);
  await tester.pumpAndSettle();
}

Future<void> _scrollTo(WidgetTester tester, String id) async {
  final position = tester.state<ScrollableState>(_scrollable(tester)).position;
  final card = find.byKey(Key('demo-$id'));
  position.jumpTo(0);
  await tester.pump();
  for (var i = 0; i < 80 && card.evaluate().isEmpty; i++) {
    position.jumpTo(position.pixels + 150);
    await tester.pump();
  }
  await tester.ensureVisible(card);
  await tester.pumpAndSettle();
}

Future<void> _tapKey(WidgetTester tester, String key, {String? section}) async {
  final finder = find.byKey(Key(key));
  if (finder.evaluate().isEmpty) {
    if (section != null) {
      await _scrollTo(tester, section);
    } else {
      await _scrollToTop(tester);
    }
  }
  await tester.ensureVisible(finder);
  await tester.pumpAndSettle();
  await tester.tap(finder);
  await tester.pumpAndSettle();
}

Future<void> _selectPreset(WidgetTester tester, String preset) =>
    _tapKey(tester, 'preset-$preset');

Finder _field(String id) => find.byKey(Key('field-$id'));

Future<double?> _fontSize(WidgetTester tester, String id) async {
  await _scrollTo(tester, id);
  final field = _field(id);
  if (field.evaluate().isEmpty) return null;
  return tester
      .widget<EditableText>(
        find.descendant(of: field, matching: find.byType(EditableText)),
      )
      .style
      .fontSize;
}

Future<Size> _fieldSize(WidgetTester tester, String id) async {
  await _scrollTo(tester, id);
  return tester.getSize(_field(id));
}

Future<String> _fieldText(WidgetTester tester, String id) async {
  await _scrollTo(tester, id);
  return tester
      .widget<EditableText>(
        find.descendant(of: _field(id), matching: find.byType(EditableText)),
      )
      .controller
      .text;
}

void main() {
  group('Layout', () {
    testWidgets('renders every section and field without overflow', (
      tester,
    ) async {
      await _pumpApp(tester);

      expect(find.text('Auto Size TextField Demo'), findsOneWidget);
      expect(find.text('AutoSizeTextField'), findsOneWidget);
      expect(find.byKey(const Key('clear-all')), findsOneWidget);
      expect(find.byTooltip('Clear all'), findsOneWidget);
      expect(find.byIcon(Icons.delete), findsOneWidget);
      expect(find.byType(ListView), findsOneWidget);
      expect(find.byType(SingleChildScrollView), findsNothing);

      for (final id in _sectionIds) {
        await _scrollTo(tester, id);
        expect(find.byKey(Key('demo-$id')), findsOneWidget);
        expect(_field(id), findsOneWidget, reason: 'Missing field: $id');
        expect(tester.takeException(), isNull, reason: 'Overflow at $id');
      }
      expect(find.text('AutoSizeTextFormField'), findsOneWidget);
    });

    testWidgets('fits narrow screens and stays scrollable', (tester) async {
      await _pumpApp(tester, size: const Size(320, 640));

      for (final preset in ['short', 'medium', 'long']) {
        await _selectPreset(tester, preset);
        for (final id in _sectionIds) {
          await _scrollTo(tester, id);
          expect(tester.takeException(), isNull, reason: '$preset / $id');
        }
      }
      expect(_field('form'), findsOneWidget);
    });

    testWidgets('scales with large system font scale', (tester) async {
      await _pumpApp(tester, textScale: 1.5);

      expect(await _fontSize(tester, 'fixed-width'), greaterThan(64.0));
      await _selectPreset(tester, 'long');
      for (final id in _sectionIds) {
        await _scrollTo(tester, id);
        expect(tester.takeException(), isNull, reason: 'Scale / $id');
      }
    });
  });

  group('Auto sizing', () {
    testWidgets('fixed width fills parent and shrinks font as text grows', (
      tester,
    ) async {
      await _pumpApp(tester);

      final shortSize = await _fieldSize(tester, 'fixed-width');
      final shortFont = await _fontSize(tester, 'fixed-width');
      expect(shortFont, 64.0);

      await _selectPreset(tester, 'medium');
      final mediumFont = await _fontSize(tester, 'fixed-width');
      await _selectPreset(tester, 'long');
      final longFont = await _fontSize(tester, 'fixed-width');
      final longSize = await _fieldSize(tester, 'fixed-width');

      expect(shortSize.width, longSize.width);
      expect(shortSize.width, greaterThan(600));
      expect(mediumFont, lessThan(shortFont!));
      expect(longFont, lessThan(mediumFont!));
      expect(longFont, greaterThanOrEqualTo(24.0));
    });

    testWidgets('auto width follows content within parent bounds', (
      tester,
    ) async {
      await _pumpApp(tester);

      final shortWidth = (await _fieldSize(tester, 'auto-width')).width;
      final fullWidth = (await _fieldSize(tester, 'fixed-width')).width;
      expect(shortWidth, lessThan(fullWidth));

      await _selectPreset(tester, 'long');
      final longWidth = (await _fieldSize(tester, 'auto-width')).width;
      expect(longWidth, greaterThan(shortWidth));
      expect(longWidth, lessThanOrEqualTo(fullWidth + 1));
      expect(await _fontSize(tester, 'auto-width'), lessThan(64.0));
    });

    testWidgets('minWidth holds width when empty and shows hint', (
      tester,
    ) async {
      await _pumpApp(tester);
      await _scrollTo(tester, 'min-width');

      expect(find.text('Hint Text'), findsOneWidget);
      expect(
        (await _fieldSize(tester, 'min-width')).width,
        greaterThanOrEqualTo(240),
      );

      await _tapKey(tester, 'clear-all');
      await _scrollTo(tester, 'min-width');
      expect(find.text('Hint Text'), findsOneWidget);
      expect(
        (await _fieldSize(tester, 'min-width')).width,
        greaterThanOrEqualTo(240),
      );

      await _selectPreset(tester, 'long');
      expect(
        (await _fieldSize(tester, 'min-width')).width,
        lessThanOrEqualTo((await _fieldSize(tester, 'fixed-width')).width + 1),
      );
      expect(tester.takeException(), isNull);
    });

    testWidgets('prefix and suffix are rendered and counted', (tester) async {
      await _pumpApp(tester);
      await _scrollTo(tester, 'affixes');

      expect(find.text(r'$'), findsOneWidget);
      expect(find.text('😁'), findsOneWidget);

      final shortFont = await _fontSize(tester, 'affixes');
      await _selectPreset(tester, 'long');
      expect(await _fontSize(tester, 'affixes'), lessThan(shortFont!));
    });

    testWidgets('multiline shrinks font inside bounded height', (tester) async {
      await _pumpApp(tester);

      final shortFont = await _fontSize(tester, 'multiline');
      expect(
        (await _fieldSize(tester, 'multiline')).height,
        lessThanOrEqualTo(180),
      );

      await _selectPreset(tester, 'long');
      final longFont = await _fontSize(tester, 'multiline');
      expect(longFont, lessThan(shortFont!));
      expect(longFont, greaterThan(0.0));
      expect(
        (await _fieldSize(tester, 'multiline')).height,
        lessThanOrEqualTo(180),
      );
    });

    testWidgets('presetFontSizes restricts font to the given choices', (
      tester,
    ) async {
      await _pumpApp(tester);
      const allowed = <double>[48, 32, 24, 16];

      final sizes = <double>[];
      for (final preset in ['short', 'medium', 'long']) {
        await _selectPreset(tester, preset);
        final fontSize = await _fontSize(tester, 'preset-sizes');
        expect(fontSize, isNotNull);
        expect(
          allowed.contains(fontSize),
          isTrue,
          reason: '$preset: $fontSize',
        );
        sizes.add(fontSize!);
      }
      expect(sizes.last, lessThan(sizes.first));
    });

    testWidgets('stepGranularity keeps font size on 8pt steps', (tester) async {
      await _pumpApp(tester);

      final sizes = <double>[];
      for (final preset in ['short', 'medium', 'long']) {
        await _selectPreset(tester, preset);
        final fontSize = (await _fontSize(tester, 'step-granularity'))!;
        expect(fontSize % 8, 0.0);
        expect(fontSize, inInclusiveRange(16.0, 48.0));
        sizes.add(fontSize);
      }
      expect(sizes.last, lessThan(sizes.first));
    });

    testWidgets('wrapWords false shrinks more than wrapping', (tester) async {
      await _pumpApp(tester);
      await _selectPreset(tester, 'long');

      final noWrapFont = (await _fontSize(tester, 'no-wrap'))!;
      final wrappedFont = (await _fontSize(tester, 'fixed-width'))!;
      expect(noWrapFont, lessThan(40.0));
      expect(noWrapFont, lessThanOrEqualTo(wrappedFont));
    });

    testWidgets('overflowReplacement swaps in only on overflow', (
      tester,
    ) async {
      await _pumpApp(tester);
      await _scrollTo(tester, 'overflow');

      expect(_field('overflow'), findsOneWidget);
      expect(find.text('Text too long to fit'), findsNothing);

      await _selectPreset(tester, 'long');
      await _scrollTo(tester, 'overflow');
      expect(_field('overflow'), findsNothing);
      expect(find.text('Text too long to fit'), findsOneWidget);

      await _selectPreset(tester, 'short');
      await _scrollTo(tester, 'overflow');
      expect(_field('overflow'), findsOneWidget);
      expect(find.text('Text too long to fit'), findsNothing);
    });
  });

  group('Form and controls', () {
    testWidgets('form validates user input and saves the value', (
      tester,
    ) async {
      await _pumpApp(tester);

      await _tapKey(tester, 'validate-form', section: 'form');
      expect(find.text('Saved: Hello'), findsOneWidget);

      await _tapKey(tester, 'clear-all');
      await _tapKey(tester, 'validate-form', section: 'form');
      expect(find.text('Please enter text'), findsOneWidget);
      expect(find.byKey(const Key('form-message')), findsNothing);

      await tester.enterText(_field('form'), 'Hi');
      await tester.pumpAndSettle();
      expect(find.text('Too short'), findsOneWidget);

      await tester.enterText(_field('form'), 'Valid text');
      await tester.pumpAndSettle();
      expect(find.text('Too short'), findsNothing);
      await _tapKey(tester, 'validate-form', section: 'form');
      expect(find.text('Saved: Valid text'), findsOneWidget);
    });

    testWidgets('clear empties all controllers', (tester) async {
      await _pumpApp(tester);
      await _selectPreset(tester, 'long');

      await _tapKey(tester, 'clear-all');

      expect(await _fieldText(tester, 'fixed-width'), isEmpty);
      expect(await _fieldText(tester, 'no-wrap'), isEmpty);
      expect(await _fieldText(tester, 'form'), isEmpty);
      await _scrollTo(tester, 'overflow');
      expect(_field('overflow'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('disposes controllers cleanly', (tester) async {
      await _pumpApp(tester);
      for (final id in _sectionIds) {
        await _scrollTo(tester, id);
      }
      await tester.pumpWidget(const SizedBox.shrink());
      expect(tester.takeException(), isNull);
    });
  });
}
