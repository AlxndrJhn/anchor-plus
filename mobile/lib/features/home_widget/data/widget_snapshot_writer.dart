import 'dart:convert';

import '../../../l10n/l10n.dart';
import '../../notes/domain/note.dart';
import '../../tags/domain/tag.dart';
import '../domain/widget_check.dart';
import '../domain/widget_snapshot.dart';

/// Builds the snapshot, encoding again only the notes that changed.
class WidgetSnapshotWriter {
  WidgetSnapshotWriter({
    this.maxLinesPerNote = maxWidgetLines,
    this.lockedText,
  });

  final int maxLinesPerNote;

  /// Stands in for a locked note's text ("Locked" in the phone's language).
  final String? lockedText;
  final Map<String, ({Note note, String json})> _encoded = {};

  /// [pending] ticks are laid over their notes, so writing can't undo a tick
  /// the app hasn't applied yet.
  String build({
    required bool isSignedIn,
    required List<Note> notes,
    required Iterable<Tag> tags,
    required List<WidgetCheckAction> pending,
    required DateTime now,
  }) {
    if (!isSignedIn) {
      _encoded.clear();
      return widgetSnapshotJson(
        isSignedIn: false,
        notes: const [],
        tags: const [],
        reminders: const [],
        now: now,
      );
    }

    final pendingOf = <String, List<WidgetCheckAction>>{};
    for (final action in pending) {
      (pendingOf[action.noteId] ??= []).add(action);
    }
    final encoded = [
      for (final note in notes) _encode(note, pendingOf[note.id]),
    ];
    final listed = {for (final note in notes) note.id};
    _encoded.removeWhere((id, _) => !listed.contains(id));

    return widgetSnapshotJson(
      isSignedIn: true,
      notes: encoded,
      tags: tags,
      reminders: upcomingReminders(notes, now: now),
      now: now,
    );
  }

  String _encode(Note note, List<WidgetCheckAction>? pending) {
    if (pending == null) {
      final known = _encoded[note.id];
      if (known != null && known.note == note) return known.json;
    }
    final String json;
    if (note.isLocked) {
      // The home screen shows without unlocking the app: a locked note's
      // text never goes there.
      json = jsonEncode(
        widgetNoteJson(
          note,
          WidgetNoteLines(
            lines: [
              WidgetTextLine('text', lockedText ?? deviceL10n().cardLocked),
            ],
            openCount: 0,
            checkedCount: 0,
            isCut: false,
          ),
        ),
      );
    } else {
      var content = note.content;
      for (final action in pending ?? const <WidgetCheckAction>[]) {
        content = applyCheckAction(content, action) ?? content;
      }
      json = jsonEncode(
        widgetNoteJson(note, widgetLinesOf(content, maxLines: maxLinesPerNote)),
      );
    }
    if (pending == null) {
      _encoded[note.id] = (note: note, json: json);
    } else {
      _encoded.remove(note.id);
    }
    return json;
  }
}
