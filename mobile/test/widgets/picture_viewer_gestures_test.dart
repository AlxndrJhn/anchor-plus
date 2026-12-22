import 'package:anchor/core/theme/app_theme.dart';
import 'package:anchor/core/widgets/page_bar.dart';
import 'package:anchor/features/notes/data/repository/attachment_file_provider.dart';
import 'package:anchor/features/notes/data/repository/picture_aspect_ratios.dart';
import 'package:anchor/features/notes/domain/note_attachment.dart';
import 'package:anchor/features/notes/presentation/widgets/picture_viewer.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

/// Square pictures, without reading a file.
class _Square extends PictureAspectRatios {
  @override
  double? of(String attachmentId) => 1;

  @override
  Future<double> measure(String attachmentId, String file) async => 1;
}

NoteAttachment _picture(String id) => NoteAttachment(
  id: id,
  noteId: 'n1',
  type: AttachmentType.image,
  originalFilename: '$id.png',
  mimeType: 'image/png',
  fileSize: 1,
);

void main() {
  final pictures = [_picture('a'), _picture('b')];

  Future<void> openViewer(WidgetTester tester) async {
    tester.view.physicalSize = const Size(400, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          attachmentFileProvider.overrideWith((ref, key) => 'missing.png'),
          pictureAspectRatiosProvider.overrideWithValue(_Square()),
        ],
        child: MaterialApp(
          theme: AppTheme.light(),
          home: Builder(
            builder: (context) => TextButton(
              onPressed: () => showPictureViewer(
                context,
                noteId: 'n1',
                pictures: pictures,
                initial: 0,
                canDelete: (_) => false,
                onDelete: (_) {},
              ),
              child: const Text('Open'),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('Open'));
    await tester.pumpAndSettle();
    expect(find.byType(InteractiveViewer), findsOneWidget);
  }

  double scaleOf(WidgetTester tester) => tester
      .widget<InteractiveViewer>(find.byType(InteractiveViewer).first)
      .transformationController!
      .value
      .getMaxScaleOnAxis();

  Rect pictureRect(WidgetTester tester) =>
      tester.getRect(find.byType(Hero).first);

  int page(WidgetTester tester) =>
      tester.widget<PageView>(find.byType(PageView)).controller!.page!.round();

  testWidgets('two fingers zoom in, even moving up and down', (tester) async {
    await openViewer(tester);
    final before = pictureRect(tester);

    // As recorded: the second finger lands a moment after the first, and
    // one finger moves much more than the other, mostly up.
    final first = await tester.startGesture(const Offset(270, 430));
    await tester.pump(const Duration(milliseconds: 30));
    final second = await tester.startGesture(const Offset(60, 330));
    await tester.pump();
    for (var i = 1; i <= 10; i++) {
      await first.moveTo(Offset(270 + 4.0 * i, 430 + 2.0 * i));
      await second.moveTo(Offset(60 - 3.0 * i, 330 - 9.0 * i));
      await tester.pump(const Duration(milliseconds: 16));
    }
    await first.up();
    await second.up();
    await tester.pumpAndSettle();

    expect(scaleOf(tester), greaterThan(1.2));
    expect(page(tester), 0);
    // Still open, not swiped down to close.
    expect(find.byType(InteractiveViewer), findsWidgets);
    expect(pictureRect(tester).top, lessThanOrEqualTo(before.top));
  });

  testWidgets('two fingers spreading sideways zoom, not turn the page', (
    tester,
  ) async {
    await openViewer(tester);

    // One finger stays put, the other spreads away from it.
    final first = await tester.startGesture(const Offset(220, 400));
    await tester.pump(const Duration(milliseconds: 30));
    final second = await tester.startGesture(const Offset(180, 400));
    await tester.pump();
    for (var i = 1; i <= 10; i++) {
      await first.moveTo(Offset(220 + 12.0 * i, 400));
      await second.moveTo(Offset(180 - 1.0 * i, 400));
      await tester.pump(const Duration(milliseconds: 16));
    }
    await first.up();
    await second.up();
    await tester.pumpAndSettle();

    expect(scaleOf(tester), greaterThan(1.5));
    expect(page(tester), 0);
  });

  testWidgets('pinched together, the picture shrinks and springs back', (
    tester,
  ) async {
    await openViewer(tester);
    final full = pictureRect(tester);

    final first = await tester.startGesture(const Offset(300, 500));
    await tester.pump(const Duration(milliseconds: 30));
    final second = await tester.startGesture(const Offset(100, 300));
    await tester.pump();
    for (var i = 1; i <= 10; i++) {
      await first.moveTo(Offset(300 - 2.0 * i, 500 - 2.0 * i));
      await second.moveTo(Offset(100 + 2.0 * i, 300 + 2.0 * i));
      await tester.pump(const Duration(milliseconds: 16));
    }
    // 80% of the spread: smaller than filling the screen.
    expect(pictureRect(tester).width, lessThan(full.width * 0.85));
    expect(pictureRect(tester).center.dx, closeTo(full.center.dx, 1));

    await first.up();
    await second.up();
    await tester.pumpAndSettle();
    expect(pictureRect(tester), full);
    expect(scaleOf(tester), 1);
    // The bars come back.
    expect(tester.widget<PageBar>(find.byType(PageBar)).isHidden, isFalse);
    expect(find.byType(InteractiveViewer), findsWidgets);
  });

  testWidgets('pinched far together, the viewer closes', (tester) async {
    await openViewer(tester);

    final first = await tester.startGesture(const Offset(300, 500));
    await tester.pump(const Duration(milliseconds: 30));
    final second = await tester.startGesture(const Offset(100, 300));
    await tester.pump();
    for (var i = 1; i <= 10; i++) {
      await first.moveTo(Offset(300 - 7.0 * i, 500 - 7.0 * i));
      await second.moveTo(Offset(100 + 7.0 * i, 300 + 7.0 * i));
      await tester.pump(const Duration(milliseconds: 16));
    }
    await first.up();
    await second.up();
    await tester.pumpAndSettle();

    expect(find.byType(InteractiveViewer), findsNothing);
  });

  testWidgets('one finger still turns the page and swipes down to close', (
    tester,
  ) async {
    await openViewer(tester);

    await tester.fling(find.byType(PageView), const Offset(-300, 0), 1000);
    await tester.pumpAndSettle();
    expect(page(tester), 1);

    await tester.fling(find.byType(PageView), const Offset(0, 300), 1000);
    await tester.pumpAndSettle();
    expect(find.byType(InteractiveViewer), findsNothing);
  });
}
