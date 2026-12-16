import 'package:anchor/core/theme/app_theme.dart';
import 'package:anchor/core/widgets/page_bar.dart';
import 'package:anchor/features/notes/domain/quick_action.dart';
import 'package:anchor/features/notes/presentation/widgets/note_bar.dart';
import 'package:anchor/features/notes/presentation/widgets/note_surface.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  Future<void> pumpBar(
    WidgetTester tester, {
    required double width,
    bool hasArchiveAndDelete = true,
    bool isUnsynced = true,
    bool isOnline = true,
  }) async {
    tester.view
      ..physicalSize = Size(width, 700)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light(),
        home: Builder(
          builder: (context) => Stack(
            children: [
              NoteBar(
                appearance: NoteAppearance.of(context, null),
                scrollOffset: ScrollOffset(ScrollController()),
                reminder: null,
                isUnsynced: isUnsynced,
                isOnline: isOnline,
                isTrashed: false,
                isReadOnly: false,
                // The bar these widths were measured with.
                quickActions: const [
                  QuickAction.trash,
                  QuickAction.background,
                  QuickAction.pin,
                  QuickAction.reminder,
                  QuickAction.archive,
                ],
                onBack: () {},
                onHistory: () {},
                onBackground: () {},
                onReminder: () {},
                onMore: () {},
                onArchive: hasArchiveAndDelete ? () {} : null,
                onTrash: hasArchiveAndDelete ? () {} : null,
              ),
            ],
          ),
        ),
      ),
    );
  }

  testWidgets('on a narrow phone the On this phone badge keeps only its '
      'icon, so it stays clear of the five buttons', (tester) async {
    await pumpBar(tester, width: 420);

    expect(find.text('On this phone'), findsNothing);
    expect(find.bySemanticsLabel('Changes not synced yet'), findsOneWidget);
    final back = tester.getRect(find.bySemanticsLabel('Back'));
    final archive = tester.getRect(find.bySemanticsLabel('Archive'));
    final badge = tester.getRect(
      find.bySemanticsLabel('Changes not synced yet'),
    );
    expect(badge.left, greaterThanOrEqualTo(back.right));
    expect(
      badge.right,
      lessThan(tester.getRect(find.bySemanticsLabel('Background')).left),
    );
    expect(archive.right, lessThanOrEqualTo(420));
  });

  testWidgets('with room to spare the badge says On this phone', (
    tester,
  ) async {
    await pumpBar(tester, width: 600);
    expect(find.text('On this phone'), findsOneWidget);

    // Without Archive and Delete, the width that hid its words is enough.
    await pumpBar(tester, width: 420, hasArchiveAndDelete: false);
    expect(find.text('On this phone'), findsOneWidget);
  });

  testWidgets('online, a save that syncs right away never shows the badge', (
    tester,
  ) async {
    const badge = 'Changes not synced yet';
    await pumpBar(tester, width: 600, isUnsynced: false);
    // The note is saved: unsynced until the push comes back.
    await pumpBar(tester, width: 600);
    expect(find.bySemanticsLabel(badge), findsNothing);
    await tester.pump(const Duration(milliseconds: 300));
    await pumpBar(tester, width: 600, isUnsynced: false);
    await tester.pump(const Duration(seconds: 5));
    expect(find.bySemanticsLabel(badge), findsNothing);
  });

  testWidgets('online, a note that stays unsynced shows the badge after a '
      'moment', (tester) async {
    const badge = 'Changes not synced yet';
    await pumpBar(tester, width: 600, isUnsynced: false);
    await pumpBar(tester, width: 600);
    await tester.pump(const Duration(seconds: 2));
    expect(find.bySemanticsLabel(badge), findsNothing);
    await tester.pump(const Duration(seconds: 2));
    expect(find.bySemanticsLabel(badge), findsOneWidget);
  });

  testWidgets('offline, the badge shows as soon as the note is unsynced', (
    tester,
  ) async {
    await pumpBar(tester, width: 600, isUnsynced: false, isOnline: false);
    await pumpBar(tester, width: 600, isOnline: false);
    expect(find.bySemanticsLabel('Changes not synced yet'), findsOneWidget);
  });
}
