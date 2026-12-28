import 'package:anchor/app/router/app_router.dart';
import 'package:anchor/core/session/active_user_id_provider.dart';
import 'package:anchor/core/theme/tokens/anchor_tokens.dart';
import 'package:anchor/features/debug_recorder/data/debug_recorder_controller.dart';
import 'package:anchor/features/debug_recorder/presentation/debug_recorder_host.dart';
import 'package:anchor/l10n/l10n.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  late GoRouter router;
  late List<String> gestures;

  setUp(() {
    gestures = [];
    router = GoRouter(
      routes: [
        GoRoute(
          path: '/',
          builder: (_, _) => const Scaffold(body: Text('Notes')),
        ),
        GoRoute(
          path: '/cards',
          builder: (_, _) => Scaffold(
            body: Column(
              children: [
                for (final card in ['a', 'b'])
                  Expanded(
                    child: RawGestureDetector(
                      behavior: HitTestBehavior.opaque,
                      gestures: {
                        LongPressGestureRecognizer:
                            GestureRecognizerFactoryWithHandlers<
                              LongPressGestureRecognizer
                            >(
                              () => LongPressGestureRecognizer(
                                duration: AnchorTokens.motionDurationLongPress,
                              ),
                              (r) =>
                                  r.onLongPress = () =>
                                      gestures.add('hold $card'),
                            ),
                        TapGestureRecognizer:
                            GestureRecognizerFactoryWithHandlers<
                              TapGestureRecognizer
                            >(
                              TapGestureRecognizer.new,
                              (r) => r.onTap = () => gestures.add('tap $card'),
                            ),
                      },
                      child: const SizedBox.expand(),
                    ),
                  ),
              ],
            ),
          ),
        ),
        GoRoute(
          path: '/text',
          builder: (_, _) => Scaffold(
            body: TextField(
              controller: TextEditingController(text: 'word ' * 200),
              maxLines: null,
              onTap: () => gestures.add('tap'),
            ),
          ),
        ),
        GoRoute(
          path: '/picture',
          builder: (_, _) => Scaffold(
            body: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onScaleUpdate: (d) => gestures.add('scale'),
              child: const SizedBox.expand(),
            ),
          ),
        ),
      ],
    );
  });

  tearDown(() {
    router.dispose();
    DebugRecorder.instance.finishReview();
  });

  Future<void> pumpApp(WidgetTester tester) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          goRouterProvider.overrideWith((_) => router),
          activeUserIdProvider.overrideWith(_LocalOnly.new),
        ],
        child: MaterialApp.router(
          routerConfig: router,
          localizationsDelegates: appLocalizationsDelegates,
          builder: (context, child) => DebugRecorderHost(child: child),
        ),
      ),
    );
  }

  testWidgets('two fingers held still for 3 s start recording', (tester) async {
    await pumpApp(tester);
    final a = await tester.startGesture(const Offset(100, 200), pointer: 1);
    final b = await tester.startGesture(const Offset(200, 200), pointer: 2);
    await tester.pump(const Duration(seconds: 2));
    expect(DebugRecorder.instance.isRecording, isFalse);

    await tester.pump(const Duration(seconds: 1, milliseconds: 100));
    expect(DebugRecorder.instance.isRecording, isTrue);
    expect(find.byIcon(LucideIcons.video), findsOneWidget);
    expect(find.bySemanticsLabel('Stop debug recording'), findsOneWidget);
    // How things stood at the start, since only changes follow.
    final session = DebugRecorder.instance.events.singleWhere(
      (e) => e.type == 'session',
    );
    expect(session.data, containsPair('mode', 'local_only'));
    expect(session.data, containsPair('online', isA<bool>()));
    await a.up();
    await b.up();

    // The camera stops it.
    await tester.tap(find.byIcon(LucideIcons.video));
    await tester.pump();
    expect(DebugRecorder.instance.isRecording, isFalse);
    expect(find.byIcon(LucideIcons.video), findsNothing);
  });

  testWidgets('moving fingers or a third one cancel the hold', (tester) async {
    await pumpApp(tester);
    final a = await tester.startGesture(const Offset(100, 200), pointer: 1);
    final b = await tester.startGesture(const Offset(200, 200), pointer: 2);
    await tester.pump(const Duration(seconds: 1));
    await a.moveBy(const Offset(0, 60));
    await tester.pump(const Duration(seconds: 3));
    expect(DebugRecorder.instance.isRecording, isFalse);

    final c = await tester.startGesture(const Offset(300, 200), pointer: 3);
    await tester.pump(const Duration(seconds: 4));
    expect(DebugRecorder.instance.isRecording, isFalse);
    await a.up();
    await b.up();
    await c.up();
  });

  for (final gap in [0, 100, 300]) {
    testWidgets('holding two fingers, the second $gap ms later, selects and '
        'opens nothing', (tester) async {
      router.go('/cards');
      await pumpApp(tester);
      final a = await tester.startGesture(const Offset(200, 100), pointer: 1);
      await tester.pump(Duration(milliseconds: gap));
      final b = await tester.startGesture(const Offset(200, 500), pointer: 2);
      for (var i = 0; i < 32; i++) {
        await tester.pump(const Duration(milliseconds: 100));
      }
      expect(DebugRecorder.instance.isRecording, isTrue);
      await a.up();
      await b.up();
      await tester.pump();
      expect(gestures, isEmpty);

      // The next touches are the app's again.
      await tester.longPressAt(const Offset(200, 100));
      await tester.tapAt(const Offset(200, 500));
      expect(gestures, ['hold a', 'tap b']);
      await tester.tap(find.byIcon(LucideIcons.video));
      await tester.pump();
    });
  }

  testWidgets('holding two fingers on text selects no word', (tester) async {
    router.go('/text');
    await pumpApp(tester);
    final a = await tester.startGesture(const Offset(100, 100), pointer: 1);
    final b = await tester.startGesture(const Offset(300, 200), pointer: 2);
    for (var i = 0; i < 32; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
    expect(DebugRecorder.instance.isRecording, isTrue);
    await a.up();
    await b.up();
    await tester.pump();
    final text = tester.widget<TextField>(find.byType(TextField)).controller!;
    expect(text.selection.isValid && !text.selection.isCollapsed, isFalse);
    expect(gestures, isEmpty);
    await tester.tap(find.byIcon(LucideIcons.video));
    await tester.pump();
  });

  testWidgets('one finger still holds and a slow pinch still scales', (
    tester,
  ) async {
    router.go('/cards');
    await pumpApp(tester);
    await tester.longPressAt(const Offset(200, 100));
    expect(gestures, ['hold a']);

    gestures.clear();
    router.go('/picture');
    await tester.pumpAndSettle();
    final a = await tester.startGesture(const Offset(300, 300), pointer: 11);
    final b = await tester.startGesture(const Offset(500, 300), pointer: 12);
    for (var i = 0; i < 20; i++) {
      await a.moveBy(const Offset(-3, 0));
      await b.moveBy(const Offset(3, 0));
      await tester.pump(const Duration(milliseconds: 100));
    }
    expect(gestures, isNotEmpty);
    await a.up();
    await b.up();
  });
}

class _LocalOnly extends ActiveUserId {
  @override
  String? build() => localUserId;
}
