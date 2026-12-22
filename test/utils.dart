import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';

const double testScreenHeight = 64;

const double testScreenWidth = 357;

const String longText =
    'aaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaa';

const Key boxKey = Key('sized-box');

Future pump({
  required WidgetTester tester,
  required Widget widget,
}) async {
  await tester.pumpWidget(
    MediaQuery(
      data: MediaQueryData(),
      child: MaterialApp(
        home: Material(
          child: Directionality(
            textDirection: TextDirection.ltr,
            child: Center(
              child: widget,
            ),
          ),
        ),
      ),
    ),
  );
}

Widget box(Widget child, {Key? key = boxKey, double width = 100}) {
  return SizedBox(
    key: key,
    height: testScreenHeight,
    width: width,
    child: child,
  );
}

double? fontSizeOf(WidgetTester tester) =>
    tester.widget<EditableText>(find.byType(EditableText)).style.fontSize;

Future<double> widthWithTextScaler(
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
  return tester.widget<SizedBox>(find.byKey(boxKey)).width!;
}

/// 'abc' 在 fontSize 14、textScaler 2.0 下的单行参考宽度。
/// 组件实测宽度应与该值一致，以验证没有对已缩放的 _textSpanWidth 重复缩放。
double get expectedScaledWidth {
  final tp = TextPainter(
    text: const TextSpan(text: 'abc ', style: TextStyle(fontSize: 14)),
    textDirection: TextDirection.ltr,
    textScaler: TextScaler.linear(2.0),
    maxLines: 1,
  )..layout(maxWidth: 100);
  return math.max(28.0, tp.width);
}

/// 验证两个组件共有的新增 API 均已透传到底层 TextField。
void expectForwardedTextFieldApi(TextField field) {
  expect(field.obscuringCharacter, '*');
  expect(field.clipBehavior, Clip.antiAlias);
  expect(field.canRequestFocus, isFalse);
  expect(field.enableIMEPersonalizedLearning, isFalse);
  expect(field.onTapAlwaysCalled, isTrue);
  expect(field.stylusHandwritingEnabled, isFalse);
  expect(field.ignorePointers, isTrue);
  expect(field.cursorOpacityAnimates, isTrue);
  expect(field.selectAllOnFocus, isTrue);
  expect(field.enableInlinePrediction, isFalse);
  expect(field.restorationId, 'restore-id');
  expect(field.hintLocales, [const Locale('zh')]);
}

Future<void> pumpWithDefaultMaxLines(
  WidgetTester tester,
  Widget child,
) async {
  await tester.pumpWidget(
    MediaQuery(
      data: MediaQueryData(),
      child: MaterialApp(
        home: Material(
          child: DefaultTextStyle(
            style: const TextStyle(fontSize: 14),
            maxLines: 2,
            child: Center(child: child),
          ),
        ),
      ),
    ),
  );
}
