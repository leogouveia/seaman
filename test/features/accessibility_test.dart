import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../support/app_harness.dart';
import '../support/engines.dart';
import '../support/in_memory_engine_store.dart';
import 'import_export/mozilla_import_flow_test.dart' show FakeMozillaReader;

/// Runs Flutter's accessibility guidelines on the main window, the engine
/// form and the import preview.
///
/// Text contrast is checked in the dark theme and in both high-contrast
/// themes. The regular light theme is not: Yaru's accent colours (for
/// example orange text buttons, 3.65:1 on white) are below 4.5:1 by design;
/// users who need more contrast get Yaru's high-contrast theme through
/// GNOME's high-contrast setting. See docs/limitations.md.
void main() {
  for (final (label, brightness, highContrast, checkContrast) in [
    ('light', Brightness.light, false, false),
    ('dark', Brightness.dark, false, true),
    ('high contrast light', Brightness.light, true, true),
    ('high contrast dark', Brightness.dark, true, true),
  ]) {
    testWidgets('meets guidelines: $label', (tester) async {
      final semantics = tester.ensureSemantics();
      tester.platformDispatcher
        ..platformBrightnessTestValue = brightness
        ..accessibilityFeaturesTestValue = FakeAccessibilityFeatures(
          highContrast: highContrast,
        );
      addTearDown(() {
        tester.platformDispatcher
          ..clearPlatformBrightnessTestValue()
          ..clearAccessibilityFeaturesTestValue();
      });

      await pumpApp(
        tester,
        InMemoryEngineStore([
          engine(id: 'a', name: 'GitHub', alias: '@gh'),
          engine(id: 'b', name: 'YouTube', alias: '@yt'),
        ]),
        filePicker: FakeFilePicker('/p/search.json.mozlz4'),
        mozillaReader: FakeMozillaReader(
          File('test/fixtures/mozilla/search.json.mozlz4').readAsBytesSync(),
        ),
      );

      Future<void> check() async {
        await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
        if (checkContrast) {
          await expectLater(tester, meetsGuideline(textContrastGuideline));
        }
      }

      await check(); // main window

      await tester.tap(find.byTooltip('Add search engine (Ctrl+N)'));
      await tester.pumpAndSettle();
      await check(); // form
      await tester.tap(find.text('Cancel'));
      await tester.pumpAndSettle();

      await tester.tap(find.byTooltip('Main menu'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Import from Firefox or Zen…'));
      await tester.pumpAndSettle();
      await check(); // import preview

      semantics.dispose();
    });
  }
}
