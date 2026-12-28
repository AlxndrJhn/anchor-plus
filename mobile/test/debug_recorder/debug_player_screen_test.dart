import 'package:anchor/core/theme/app_theme.dart';
import 'package:anchor/features/debug_recorder/data/debug_report.dart';
import 'package:anchor/features/debug_recorder/data/mp4_muxer.dart';
import 'package:anchor/features/debug_recorder/presentation/debug_player_screen.dart';
import 'package:anchor/l10n/l10n.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:package_info_plus/package_info_plus.dart';

void main() {
  final jpeg = encodeFrameJpeg(Uint8List(8 * 8 * 4), 8, 8);
  final recording = DebugRecording(
    startedAt: DateTime.utc(2026, 10, 28),
    durationMs: 4000,
    width: 8,
    height: 8,
    frames: [
      Mp4Frame(tMs: 0, jpeg: jpeg),
      Mp4Frame(tMs: 2000, jpeg: jpeg),
    ],
    events: const [],
  );

  testWidgets('marks a problem with its expectation at the slider position', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light(),
        localizationsDelegates: appLocalizationsDelegates,
        home: DebugPlayerScreen(recording: recording),
      ),
    );
    expect(find.text('Problem here (00:00.0)'), findsOneWidget);

    // Halfway along the timeline.
    await tester.tap(find.byType(Slider));
    await tester.pumpAndSettle();
    expect(find.text('Problem here (00:02.0)'), findsOneWidget);

    await tester.tap(find.text('Problem here (00:02.0)'));
    await tester.pumpAndSettle();
    expect(find.text('Problem at 00:02.0'), findsOneWidget);
    await tester.enterText(find.byType(TextField), 'The note opens');
    await tester.tap(find.text('Add'));
    await tester.pumpAndSettle();

    expect(find.text('The note opens'), findsOneWidget);
    expect(find.text('00:02.0'), findsOneWidget);

    await tester.tap(find.bySemanticsLabel('Remove'));
    await tester.pumpAndSettle();
    expect(find.text('The note opens'), findsNothing);
  });

  group('Create issue', () {
    const files = MethodChannel('anchor/files');
    const launcher = MethodChannel('plugins.flutter.io/url_launcher');

    /// Files the report; the name GitHub's page asks for, once opened.
    Future<String> file(
      WidgetTester tester, {
      required Future<Object?> Function(MethodCall call) onSave,
    }) async {
      PackageInfo.setMockInitialValues(
        appName: 'Anchor+',
        packageName: 'p',
        version: '1.0.0',
        buildNumber: '1',
        buildSignature: '',
      );
      final messenger = tester.binding.defaultBinaryMessenger;
      final launched = <String>[];
      messenger
        ..setMockMethodCallHandler(files, onSave)
        ..setMockMethodCallHandler(launcher, (call) async {
          if (call.method == 'launch') {
            launched.add((call.arguments as Map)['url'] as String);
          }
          return true;
        });
      addTearDown(() {
        messenger
          ..setMockMethodCallHandler(files, null)
          ..setMockMethodCallHandler(launcher, null);
      });
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.light(),
          localizationsDelegates: appLocalizationsDelegates,
          home: DebugPlayerScreen(recording: recording),
        ),
      );
      await tester.runAsync(() async {
        await tester.tap(find.text('Create issue'));
        for (var i = 0; i < 100 && launched.isEmpty; i++) {
          await Future<void>.delayed(const Duration(milliseconds: 50));
        }
      });
      await tester.pumpAndSettle();
      return Uri.parse(launched.single).queryParameters['body']!;
    }

    testWidgets('saves the whole report in Downloads before GitHub opens', (
      tester,
    ) async {
      Map<Object?, Object?>? sent;
      final body = await file(
        tester,
        onSave: (call) async {
          expect(call.method, 'saveToDownloads');
          sent = call.arguments as Map;
          return 'report (1).mp4';
        },
      );
      expect(sent!['name'], 'anchor-debug-2026-10-28T00-00-00Z.mp4');
      expect(sent!['mimeType'], 'video/mp4');
      expect(sent!['bytes'] as Uint8List, isNotEmpty);
      expect(body, contains('`report (1).mp4` (in the phone’s Downloads)'));
    });

    testWidgets('asks where to save when Downloads fails', (tester) async {
      final picker = FilePickerPlatform.instance;
      final saveScreen = _SaveScreen();
      FilePickerPlatform.instance = saveScreen;
      addTearDown(() => FilePickerPlatform.instance = picker);
      final body = await file(
        tester,
        onSave: (_) async => throw PlatformException(code: 'save'),
      );
      expect(saveScreen.saved, 'anchor-debug-2026-10-28T00-00-00Z.mp4');
      expect(body, isNot(contains('Downloads')));
    });
  });
}

class _SaveScreen extends FilePickerPlatform {
  String? saved;

  @override
  Future<Uri?> saveFile({
    required String fileName,
    required Uint8List bytes,
    required String mimeType,
    String? dialogTitle,
    String? initialDirectory,
    Function(FilePickerStatus)? onFileSaving,
    WindowsOptions windowsOptions = const WindowsOptions(),
    LinuxOptions linuxOptions = const LinuxOptions(),
    WebOptions webOptions = const WebOptions(),
  }) async {
    saved = fileName;
    return Uri.file('/$fileName');
  }
}
