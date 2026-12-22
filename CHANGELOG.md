## [3.0.0]
* **Breaking**: Migrated from `package:flutter/material.dart` to `package:material_ui/material_ui.dart` (added `material_ui: ^1.14.0` dependency). Widget types and public APIs now come from `material_ui`, so consumers should use the matching `material_ui` types (e.g. `InputDecoration`, `TextStyle`, `BuildContext`) when interacting with `AutoSizeTextField` and `AutoSizeTextFormField`.
* **Breaking**: Replaced deprecated `toolbarOptions` (`ToolbarOptions`) with `contextMenuBuilder` in `AutoSizeTextFormField`, matching `AutoSizeTextField` and Flutter `TextField`/`TextFormField`.
* **Breaking**: Removed the unused `semanticsLabel` parameter — it was never forwarded to the underlying field nor used in font-size calculation.
* Completed the `textScaleFactor` → `textScaler` migration by removing the remaining `MediaQuery.of(context).textScaleFactor` usage in `AutoSizeTextFormField`.
* Exposed all remaining `TextField` / `TextFormField` parameters on both widgets (including `groupId`, `undoController`, `statesController`, `obscuringCharacter`, `onAppPrivateCommand`, `ignorePointers`, `cursorOpacityAnimates`, `cursorErrorColor`, `selectAllOnFocus`, `onTapAlwaysCalled`, `onTapUpOutside`, `mouseCursor`, `contentInsertionConfiguration`, `clipBehavior`, `restorationId`, `stylusHandwritingEnabled`, `enableIMEPersonalizedLearning`, `enableInlinePrediction`, `canRequestFocus`, `spellCheckConfiguration`, `magnifierConfiguration`, `hintLocales`, plus form/selection parameters `forceErrorText`, `errorBuilder`, `cursorHeight`, `selectionHeightStyle`, `selectionWidthStyle`, `dragStartBehavior`), and ordered constructor parameters to match the underlying widgets.
* Fixed crash when `initialValue` was provided to `AutoSizeTextFormField` without a `controller` — the value now initializes the internal controller and is still visible to `FormState.validate()`; providing both `controller` and `initialValue` now asserts early.
* Fixed auto-sizing being inactive when no `controller` was supplied: font-size calculation now reads the effective controller's text instead of always seeing an empty string.
* Fixed duplicated `textScaler` application to `_textSpanWidth` when `fullwidth: false` in `AutoSizeTextFormField`.
* Fixed `maxLines` forwarding to respect the resolved `DefaultTextStyle.maxLines` fallback, and guarded against an out-of-range `codeUnitAt` call in `_checkTextFits`.
* Split the test suite into separate `AutoSizeTextField` and `AutoSizeTextFormField` files with regression coverage for all fixes and forwarded API.

## [2.3.0]
* Fixed crash when no `controller` is provided — widget now creates an internal `TextEditingController` as documented, and handles controller swaps via `didUpdateWidget`. Kudos [@tristecsv](https://github.com/tristecsv)
* Replaced deprecated `textScaleFactor` with `textScaler` (`MediaQuery.textScalerOf` / `TextScaler.linear`) for Flutter 3.12+ compatibility. Kudos [@tristecsv](https://github.com/tristecsv)
* Expanded SDK constraint to `>=2.12.0 <4.0.0` to reflect actual Dart 3.x compatibility. Kudos [@tristecsv](https://github.com/tristecsv)
* Removed deprecated Android v1 embedding reference from example app. Kudos [@tristecsv](https://github.com/tristecsv)
* Updated example app to be fully null-safe: fixed `Key?`, `required`, and `late` modifiers, upgraded `cupertino_icons` to `^1.0.9`
* Updated iOS example deployment target to 13.0 and modernised Xcode project to latest format

Welcome to open issues / pull requests to make the world tiny better ❤️

## [2.2.4]
* Added [`onTapOutside`](https://api.flutter.dev/flutter/material/TextField/onTapOutside.html) support. 🚀 Kudos [@agufagit](https://github.com/agufagit)

## [2.2.3]
* Added `TextSelectionControls` to handle custom selection controls such us text teardrop color. 🚀 Kudos [@X-SLAYER](https://github.com/X-SLAYER) 

## [2.2.2]
* Added default `ContextMenuBuilder` which solves issue with missing default copy/paste menu. This mimics the default Flutter `TextField` behavior. Kudos to [@jlalvarez18](https://github.com/jlalvarez18)

## [2.2.1]
* Added support of [cursorHeight](https://api.flutter.dev/flutter/material/TextField/cursorHeight.html) of `TextField` widget

Welcome to open issues / pull requests to make the world tiny better ❤️

## [2.2.0]
* Added support of [ContextMenuBuilder](https://api.flutter.dev/flutter/material/TextField/contextMenuBuilder.html) `contextMenuBuild` of TextField widget
* Deprecated  [ToolbarOptions](https://api.flutter.dev/flutter/widgets/ToolbarOptions-class.html) `toolbarOptions` of TextField widget

Welcome to open issues / pull requests to make the world tiny better ❤️

## [2.1.1]

* Fixed when a phone has set accessibility for font size as smaller than normal the wrapping was acting strange. Kudos to [@Brazol](https://github.com/Brazol) !

Welcome to open issues / pull requests to make the world tiny better ❤️

## [2.1.0]

* Support `autofillHints`

## [2.0.0]

* Support Flutter v3.0

## [1.0.1]

* Stable release for null safety.

## [1.0.0]

* Stable release for null safety.

## [1.0.0-nullsafety.1]

* Updated the version badge in README.md

Welcome to open issues / pull requests to make the world tiny better ❤️

## [1.0.0-nullsafety.0]

* Added nullsafety support

Welcome to open issues / pull requests to make the world tiny better ❤️

## [0.1.7]

* Fixed prefix and suffix text are not counted into TextPainter width calculation
* Fixed the issue when in the logs were errors about "setState() called after dispose()"
* Improved examples by adding spacing & prefix/suffix TextField example

Welcome to open issues / pull requests to make the world tiny better ❤️


## [0.1.6]

* Implemented the rebuild logic of the widget when the value of `TextEditingController` changes so that the `TextField` reflects the latest font size.

## [0.1.5]

* Added `minWidth` parameter to control the width when `fullwidth` is set to `false` 

## [0.1.4]

* Finalised documentation

## [0.1.3]

* Fixed the format of README.md

## [0.1.2]

* Added `fullwidth` param to control the width of `TextField`
* Updated the README.md

## [0.1.1]

* Formatted code to comply with pub.dev

## [0.1.0] - Initial Release

* Launched a Flutter TextField widget that automatically resizes text field to fit perfectly within its bounds.
