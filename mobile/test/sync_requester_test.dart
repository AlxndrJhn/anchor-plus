import 'dart:io';

import 'package:anchor/core/database/app_database.dart';
import 'package:anchor/core/network/sync_requester.dart';
import 'package:anchor/features/auth/domain/user.dart';
import 'package:anchor/features/notes/data/local/note_rows.dart';
import 'package:anchor/features/notes/data/repository/note_attachments_repository.dart';
import 'package:anchor/features/notes/data/repository/note_revisions_store.dart';
import 'package:anchor/features/notes/data/repository/notes_repository.dart';
import 'package:drift/drift.dart' hide isNull;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class MockAttachmentsRepo extends Mock implements NoteAttachmentsRepository {}

void main() {
  late Directory folder;
  late AppDatabase db;
  late NotesRepository repo;

  setUp(() async {
    // On another isolate, as in the app: there a query sent through a
    // finished transaction fails, where one in memory may not.
    folder = Directory.systemTemp.createTempSync('sync_requester_test');
    db = AppDatabase.forTesting(
      NativeDatabase.createInBackground(File('${folder.path}/db.sqlite')),
    );
    repo = NotesRepository(
      db,
      MockAttachmentsRepo(),
      NoteRevisionsStore(
        db,
        () async =>
            const User(id: 'user-1', email: 'me@example.com', name: 'Me'),
      ),
    );
    await db
        .into(db.notes)
        .insert(
          NotesCompanion.insert(
            id: 'note',
            title: 'Note',
            content: const Value('before'),
          ),
        );
  });

  tearDown(() async {
    registerAppSyncRequester(null);
    await db.close();
    folder.deleteSync(recursive: true);
  });

  for (final (name, wait) in [
    ('at once', Duration.zero),
    ('after the edit is saved', const Duration(milliseconds: 50)),
  ]) {
    test(
      'a sync asked for inside a transaction reads the edit $name',
      () async {
        final syncs = <Future<String?>>[];
        Future<String?> sync() async {
          if (wait > Duration.zero) await Future<void>.delayed(wait);
          return (await db.noteRow('note'))?.content;
        }

        registerAppSyncRequester(() {
          final running = sync();
          syncs.add(running);
          return running;
        });

        await repo.changeContent('note', (_) => 'after', keepAt: 1);

        expect(syncs, isNotEmpty);
        expect(await Future.wait(syncs), everyElement('after'));
      },
    );
  }
}
