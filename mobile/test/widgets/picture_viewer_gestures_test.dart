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

  Future<void> pinch(
    WidgetTester tester,
    Offset a0,
    Offset b0,
    Offset a1,
    Offset b1,
  ) async {
    final first = await tester.startGesture(a0);
    await tester.pump(const Duration(milliseconds: 30));
    final second = await tester.startGesture(b0);
    await tester.pump();
    for (var i = 1; i <= 10; i++) {
      await first.moveTo(Offset.lerp(a0, a1, i / 10)!);
      await second.moveTo(Offset.lerp(b0, b1, i / 10)!);
      await tester.pump(const Duration(milliseconds: 16));
    }
    await first.up();
    await second.up();
    await tester.pumpAndSettle();
  }

  testWidgets('pinched together, the picture shrinks and stays so', (
    tester,
  ) async {
    await openViewer(tester);
    final full = pictureRect(tester);

    // Fingers to 80% of their spread.
    await pinch(
      tester,
      const Offset(300, 500),
      const Offset(100, 300),
      const Offset(280, 480),
      const Offset(120, 320),
    );
    final shrunk = pictureRect(tester);
    expect(shrunk.width, lessThan(full.width * 0.85));
    expect(shrunk.width, greaterThan(full.width * 0.7));
    expect(shrunk.center.dx, closeTo(full.center.dx, 1));
    expect(scaleOf(tester), 1);
    expect(find.byType(InteractiveViewer), findsWidgets);
    expect(tester.widget<PageBar>(find.byType(PageBar)).isHidden, isFalse);

    // Pinched apart, it grows back to filling the screen and no further.
    await pinch(
      tester,
      const Offset(260, 460),
      const Offset(140, 340),
      const Offset(340, 540),
      const Offset(60, 260),
    );
    expect(pictureRect(tester), full);
    expect(scaleOf(tester), 1);

    // From there, a pinch apart zooms in.
    await pinch(
      tester,
      const Offset(260, 460),
      const Offset(140, 340),
      const Offset(340, 540),
      const Offset(60, 260),
    );
    expect(scaleOf(tester), greaterThan(1.5));
  });

  testWidgets('a double tap brings a shrunk picture back', (tester) async {
    await openViewer(tester);
    final full = pictureRect(tester);
    await pinch(
      tester,
      const Offset(300, 500),
      const Offset(100, 300),
      const Offset(260, 460),
      const Offset(140, 340),
    );
    expect(pictureRect(tester).width, lessThan(full.width * 0.7));

    await tester.tapAt(const Offset(200, 400));
    await tester.pump(const Duration(milliseconds: 50));
    await tester.tapAt(const Offset(200, 400));
    await tester.pumpAndSettle();
    expect(pictureRect(tester), full);
    expect(scaleOf(tester), 1);

    // And the next pinch apart zooms in again.
    await pinch(
      tester,
      const Offset(260, 460),
      const Offset(140, 340),
      const Offset(340, 540),
      const Offset(60, 260),
    );
    expect(scaleOf(tester), greaterThan(1.5));
  });

  testWidgets('pinched far together, it stops at half and stays open', (
    tester,
  ) async {
    await openViewer(tester);
    final full = pictureRect(tester);
    await pinch(
      tester,
      const Offset(300, 500),
      const Offset(100, 300),
      const Offset(230, 430),
      const Offset(170, 370),
    );
    expect(pictureRect(tester).width, closeTo(full.width / 2, 1));
    expect(find.byType(InteractiveViewer), findsWidgets);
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
