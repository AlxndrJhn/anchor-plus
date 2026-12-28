import 'dart:async';
import 'dart:io';

import 'package:anchor/core/theme/app_theme.dart';
import 'package:anchor/core/widgets/shimmer.dart';
import 'package:anchor/features/notes/data/repository/pdf_page_provider.dart';
import 'package:anchor/features/notes/domain/note_attachment.dart';
import 'package:anchor/features/notes/presentation/widgets/file_card.dart';
import 'package:anchor/features/notes/presentation/widgets/file_icons.dart';
import 'package:anchor/features/notes/presentation/widgets/note_surface.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  Future<void> pumpCard(
    WidgetTester tester, {
    String name = 'lease.pdf',
    String mimeType = 'application/pdf',
    required Future<String?> Function() page,
  }) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [pdfFirstPageProvider.overrideWith((ref, key) => page())],
        child: MaterialApp(
          theme: AppTheme.light(),
          home: Scaffold(
            body: Builder(
              builder: (context) => Center(
                child: FileCard(
                  attachment: NoteAttachment(
                    id: 'p1',
                    noteId: 'n1',
                    type: AttachmentType.file,
                    originalFilename: name,
                    mimeType: mimeType,
                    fileSize: 3,
                  ),
                  appearance: NoteAppearance.of(context, null),
                  onDelete: () {},
                ),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pump();
  }

  final pdfIcon = find.byIcon(fileIconOf('application/pdf', 'lease.pdf'));

  testWidgets("a PDF shows its first page beside its name", (tester) async {
    final dir = Directory.systemTemp.createTempSync('pdf-page');
    addTearDown(() => dir.deleteSync(recursive: true));
    final page = File('${dir.path}/p1.png')..writeAsBytesSync(const [0]);
    final drawn = Completer<String?>();
    await pumpCard(tester, page: () => drawn.future);
    expect(find.byType(Shimmer), findsOneWidget);

    drawn.complete(page.path);
    await tester.pump();
    await tester.pump();

    expect(find.byType(Shimmer), findsNothing);
    final image = tester.widget<Image>(find.byType(Image));
    final file = (image.image as ResizeImage).imageProvider as FileImage;
    expect(file.file.path, page.path);
    expect(image.alignment, Alignment.topCenter);
    expect(find.text('lease.pdf'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('a PDF that cannot be drawn keeps its icon', (tester) async {
    await pumpCard(tester, page: () async => null);
    expect(find.byType(Image), findsNothing);
    expect(pdfIcon, findsOneWidget);
  });

  testWidgets('another file never asks for a page', (tester) async {
    var asked = false;
    await pumpCard(
      tester,
      name: 'notes.zip',
      mimeType: 'application/zip',
      page: () async {
        asked = true;
        return null;
      },
    );
    expect(asked, isFalse);
    expect(find.byType(Image), findsNothing);
  });
}
