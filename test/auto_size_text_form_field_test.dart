import 'dart:ui' as ui;

import 'package:auto_size_text_field/auto_size_text_field.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter_test/flutter_test.dart';

import 'utils.dart';

void main() {
  group('AutoSizeTextFormField', () {
    testWidgets('initialValue without controller does not crash', (tester) async {
      await pump(
        tester: tester,
        widget: box(
          const AutoSizeTextFormField(initialValue: 'hello world'),
          width: testScreenWidth,
        ),
      );

      expect(find.byType(EditableText), findsOneWidget);
    });

    testWidgets('initialValue is visible to form validator', (tester) async {
      String? seen;
      final formKey = GlobalKey<FormState>();
      await pump(
        tester: tester,
        widget: box(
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
          width: testScreenWidth,
        ),
      );

      formKey.currentState!.validate();

      expect(seen, 'hello world');
    });

    testWidgets('initialValue participates in auto sizing', (tester) async {
      await pump(
        tester: tester,
        widget: box(
          AutoSizeTextFormField(
            initialValue: longText,
            style: const TextStyle(fontSize: 40),
            maxLines: 1,
          ),
        ),
      );

      final fontSize = fontSizeOf(tester);
      expect(fontSize, isNotNull);
      expect(fontSize, lessThan(40.0));
    });

    testWidgets('internal controller: text shrinks when content grows', (
      tester,
    ) async {
      await pump(
        tester: tester,
        widget: box(
          AutoSizeTextFormField(
            style: const TextStyle(fontSize: 40),
            maxLines: 1,
          ),
        ),
      );

      final before = fontSizeOf(tester);
      await tester.enterText(find.byType(EditableText), longText);
      await tester.pump();
      final after = fontSizeOf(tester);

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
        widget: box(
          AutoSizeTextFormField(
            controller: controller,
            style: const TextStyle(fontSize: 40),
            maxLines: 1,
          ),
        ),
      );

      final before = fontSizeOf(tester);
      await tester.enterText(find.byType(EditableText), longText);
      await tester.pump();
      final after = fontSizeOf(tester);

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

    testWidgets('fullwidth: false does not double-apply textScaler', (
      tester,
    ) async {
      final width = await widthWithTextScaler(
        tester,
        textScaleFactor: 2.0,
        child: box(
          AutoSizeTextFormField(
            initialValue: 'abc',
            style: const TextStyle(fontSize: 14),
            maxLines: 1,
            fullwidth: false,
          ),
        ),
      );

      expect(width, expectedScaledWidth);
    });

    testWidgets('forwards all new TextField API', (tester) async {
      final undoController = UndoHistoryController();
      final statesController = WidgetStatesController();
      final magnifier = TextMagnifierConfiguration.disabled;
      final spellCheck = const SpellCheckConfiguration.disabled();
      final contentInsertion = ContentInsertionConfiguration(
        onContentInserted: (_) {},
      );
      void onAppPrivateCommand(String action, Map<String, dynamic> data) {}
      void onTapUpOutside(PointerUpEvent event) {}

      await pump(
        tester: tester,
        widget: box(
          AutoSizeTextFormField(
            groupId: 'custom-group',
            undoController: undoController,
            statesController: statesController,
            obscuringCharacter: '*',
            onAppPrivateCommand: onAppPrivateCommand,
            ignorePointers: true,
            cursorOpacityAnimates: true,
            cursorErrorColor: const Color(0xFFFF0000),
            selectAllOnFocus: true,
            onTapAlwaysCalled: true,
            onTapUpOutside: onTapUpOutside,
            mouseCursor: SystemMouseCursors.text,
            contentInsertionConfiguration: contentInsertion,
            clipBehavior: Clip.antiAlias,
            restorationId: 'restore-id',
            stylusHandwritingEnabled: false,
            enableIMEPersonalizedLearning: false,
            enableInlinePrediction: false,
            canRequestFocus: false,
            spellCheckConfiguration: spellCheck,
            magnifierConfiguration: magnifier,
            hintLocales: const [Locale('zh')],
          ),
          width: testScreenWidth,
        ),
      );

      final field = tester.widget<TextField>(find.byType(TextField));
      expectForwardedTextFieldApi(field);
      expect(field.groupId, 'custom-group');
      expect(field.undoController, same(undoController));
      expect(field.statesController, same(statesController));
      expect(field.cursorErrorColor, const Color(0xFFFF0000));
      expect(field.onAppPrivateCommand, same(onAppPrivateCommand));
      expect(field.onTapUpOutside, same(onTapUpOutside));
      expect(field.mouseCursor, SystemMouseCursors.text);
      expect(field.contentInsertionConfiguration, same(contentInsertion));
      expect(field.spellCheckConfiguration, same(spellCheck));
      expect(field.magnifierConfiguration, same(magnifier));
    });

    testWidgets('forwards FormField and selection API', (tester) async {
      Widget errorBuilder(BuildContext context, String errorText) =>
          const SizedBox.shrink();

      await pump(
        tester: tester,
        widget: box(
          AutoSizeTextFormField(
            forceErrorText: 'forced error',
            errorBuilder: errorBuilder,
            cursorHeight: 18,
            selectionHeightStyle: ui.BoxHeightStyle.max,
            selectionWidthStyle: ui.BoxWidthStyle.max,
            dragStartBehavior: DragStartBehavior.down,
          ),
          width: testScreenWidth,
        ),
      );

      final field = tester.widget<TextField>(find.byType(TextField));
      expect(field.cursorHeight, 18);
      expect(field.selectionHeightStyle, ui.BoxHeightStyle.max);
      expect(field.selectionWidthStyle, ui.BoxWidthStyle.max);
      expect(field.dragStartBehavior, DragStartBehavior.down);

      final formFields = find.byWidgetPredicate(
        (widget) => widget is FormField && widget.forceErrorText != null,
      );
      expect(formFields, findsOneWidget);
      final formField = tester.widget<FormField>(formFields);
      expect(formField.forceErrorText, 'forced error');
      expect(formField.errorBuilder, same(errorBuilder));
    });

    testWidgets('uses DefaultTextStyle.maxLines', (tester) async {
      await pumpWithDefaultMaxLines(
        tester,
        box(AutoSizeTextFormField(maxLines: null), width: testScreenWidth),
      );

      expect(
        tester.widget<TextField>(find.byType(TextField)).maxLines,
        2,
      );
    });
  });
}
