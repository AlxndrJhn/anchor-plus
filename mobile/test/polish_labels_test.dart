import 'dart:io';

import 'package:anchor/core/theme/app_theme.dart';
import 'package:anchor/core/theme/app_typography.dart';
import 'package:anchor/core/theme/note_typography.dart';
import 'package:anchor/core/widgets/segmented_control.dart';
import 'package:anchor/features/settings/presentation/log_viewer_screen.dart';
import 'package:anchor/l10n/app_localizations.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

/// Segment labels fade out when too long, so check the Polish ones fit on a
/// narrow phone.
void main() {
  setUpAll(() async {
    for (final (family, file) in [
      (AppTypography.sans, 'DMSans-Variable'),
      (AppTypography.noteSerif, 'Literata-SemiBold'),
      (AppTypography.mono, 'JetBrainsMono-SemiBold'),
    ]) {
      final bytes = File('assets/fonts/$file.ttf').readAsBytesSync();
      await (FontLoader(
        family,
      )..addFont(Future.value(ByteData.sublistView(bytes)))).load();
    }
  });

  Future<void> pump(WidgetTester tester, Widget home) async {
    tester.view.physicalSize = const Size(1080, 2340);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light(),
        locale: const Locale('pl'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: home,
      ),
    );
    await tester.pumpAndSettle();
  }

  void expectWholeLabels(WidgetTester tester, List<String> labels) {
    for (final label in labels) {
      final text = tester.renderObject<RenderParagraph>(find.text(label));
      expect(
        text.getMaxIntrinsicWidth(double.infinity),
        lessThanOrEqualTo(text.size.width),
        reason: label,
      );
    }
  }

  testWidgets('the log level filter shows its Polish labels whole', (
    tester,
  ) async {
    await pump(tester, const LogViewerScreen());

    expectWholeLabels(tester, ['Całość', 'Błędy', 'Ostrz.', 'Info', 'Debug']);
  });

  testWidgets('the note font picker shows its Polish labels whole', (
    tester,
  ) async {
    final l10n = lookupAppLocalizations(const Locale('pl'));
    for (final selected in NoteFont.values) {
      await pump(
        tester,
        Scaffold(
          // As wide as inside the settings card.
          body: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 32),
            child: SegmentedControl<NoteFont>(
              semanticLabel: l10n.settingsFont,
              value: selected,
              onChanged: (_) {},
              segments: [
                for (final font in NoteFont.values)
                  Segment(
                    value: font,
                    label: font.labelIn(l10n),
                    fontFamily: font.family,
                  ),
              ],
            ),
          ),
        ),
      );

      expectWholeLabels(tester, ['Sans', 'Serif', 'Mono']);
    }
  });
}
