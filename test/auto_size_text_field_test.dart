import 'package:auto_size_text_field/auto_size_text_field.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';

import 'utils.dart';

const double _testScreenHeight = 64;

const double _testScreenWidth = 357;

const _longText = 'aaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaa';

const _boxKey = Key('sized-box');

double? _fontSizeOf(WidgetTester tester) =>
    tester.widget<EditableText>(find.byType(EditableText)).style.fontSize;

Widget _box(Widget child, {Key? key = _boxKey, double width = 100}) {
  return SizedBox(
    key: key,
    height: _testScreenHeight,
    width: width,
    child: child,
  );
}

Future<double> _widthWithTextScaler(
  WidgetTester tester, {
  required Widget child,
  required double textScaleFactor,
}) async {
  await tester.pumpWidget(
    MediaQuery(
      data: MediaQueryData(textScaler: TextScaler.linear(textScaleFactor)),
      child: MaterialApp(
        home: Material(
          child: Directionality(
            textDirection: TextDirection.ltr,
            child: Center(child: child),
          ),
        ),
      ),
    ),
  );
  return tester.widget<SizedBox>(find.byKey(_boxKey)).width!;
}

void main() {
  testWidgets('Only Text', (tester) async {
    await pump(
      tester: tester,
      widget: _box(
        AutoSizeTextField(controller: TextEditingController()),
        width: _testScreenWidth,
      ),
    );
  });

  group('AutoSizeTextField', () {
    testWidgets('internal controller: text shrinks when content grows', (
      tester,
    ) async {
      await pump(
        tester: tester,
        widget: _box(
          AutoSizeTextField(
            style: const TextStyle(fontSize: 40),
            maxLines: 1,
          ),
        ),
      );

      final before = _fontSizeOf(tester);
      await tester.enterText(find.byType(EditableText), _longText);
      await tester.pump();
      final after = _fontSizeOf(tester);

      expect(before, 40.0);
      expect(after, isNotNull);
      expect(after, lessThan(before!));
    });

    testWidgets('external controller: text shrinks when content grows', (
      tester,
    ) async {
      final controller = TextEditingController();
      await pump(
        tester: tester,
        widget: _box(
          AutoSizeTextField(
            controller: controller,
            style: const TextStyle(fontSize: 40),
            maxLines: 1,
          ),
        ),
      );

      final before = _fontSizeOf(tester);
      await tester.enterText(find.byType(EditableText), _longText);
      await tester.pump();
      final after = _fontSizeOf(tester);

      expect(before, 40.0);
      expect(after, isNotNull);
      expect(after, lessThan(before!));
    });
  });

  group('AutoSizeTextFormField', () {
    testWidgets('initialValue without controller does not crash', (tester) async {
      await pump(
        tester: tester,
        widget: _box(
          const AutoSizeTextFormField(initialValue: 'hello world'),
          width: _testScreenWidth,
        ),
      );

      expect(find.byType(EditableText), findsOneWidget);
    });

    testWidgets('initialValue is visible to form validator', (tester) async {
      String? seen;
      final formKey = GlobalKey<FormState>();
      await pump(
        tester: tester,
        widget: _box(
          Form(
            key: formKey,
            child: AutoSizeTextFormField(
              initialValue: 'hello world',
              validator: (value) {
                seen = value;
                return null;
              },
            ),
          ),
          width: _testScreenWidth,
        ),
      );

      formKey.currentState!.validate();

      expect(seen, 'hello world');
    });

    testWidgets('initialValue participates in auto sizing', (tester) async {
      await pump(
        tester: tester,
        widget: _box(
          AutoSizeTextFormField(
            initialValue: _longText,
            style: const TextStyle(fontSize: 40),
            maxLines: 1,
          ),
        ),
      );

      final fontSize = _fontSizeOf(tester);
      expect(fontSize, isNotNull);
      expect(fontSize, lessThan(40.0));
    });

    testWidgets('internal controller: text shrinks when content grows', (
      tester,
    ) async {
      await pump(
        tester: tester,
        widget: _box(
          AutoSizeTextFormField(
            style: const TextStyle(fontSize: 40),
            maxLines: 1,
          ),
        ),
      );

      final before = _fontSizeOf(tester);
      await tester.enterText(find.byType(EditableText), _longText);
      await tester.pump();
      final after = _fontSizeOf(tester);

      expect(before, 40.0);
      expect(after, isNotNull);
      expect(after, lessThan(before!));
    });

    testWidgets('rejects both controller and initialValue', (tester) async {
      expect(
        () => AutoSizeTextFormField(
          controller: TextEditingController(),
          initialValue: 'x',
        ),
        throwsAssertionError,
      );
    });
  });

  testWidgets('both widgets agree on width with non-unity textScaler', (
    tester,
  ) async {
    const style = TextStyle(fontSize: 14);

    final textFieldWidth = await _widthWithTextScaler(
      tester,
      textScaleFactor: 2.0,
      child: _box(
        AutoSizeTextField(
          controller: TextEditingController(text: 'abc'),
          style: style,
          maxLines: 1,
          fullwidth: false,
        ),
      ),
    );

    final formFieldWidth = await _widthWithTextScaler(
      tester,
      textScaleFactor: 2.0,
      child: _box(
        AutoSizeTextFormField(
          initialValue: 'abc',
          style: style,
          maxLines: 1,
          fullwidth: false,
        ),
      ),
    );

    expect(formFieldWidth, textFieldWidth);
  });
}
