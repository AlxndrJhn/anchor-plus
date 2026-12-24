import 'package:dart_quill_delta/dart_quill_delta.dart';

import 'checklist_lines.dart';

/// [change] to [document] with the same result, but keeping the document's
/// last line break, as Quill's Document needs. Given text after that break (a
/// new last item, say), a release build leaves it out of the lines but not out
/// of the delta, and every later edit that relies on both fails halfway.
Delta keepingLastBreak(Delta document, Delta change) {
  final lastBreak = _lengthOf(document) - 1;
  if (!_replacesFrom(change, lastBreak)) return change;

  final after = document.compose(change);
  final end = _lengthOf(after) - 1;
  final last = after.isEmpty ? null : after.last.data;
  final endsInBreak = last is String && last.endsWith('\n');
  final fitted = Delta();
  var kept = 0;
  final text = document
      .slice(0, lastBreak)
      .diff(endsInBreak ? after.slice(0, end) : after);
  for (final op in text.toList()) {
    fitted.push(op);
    if (!op.isInsert) kept += op.length!;
  }
  if (kept < lastBreak) fitted.retain(lastBreak - kept);
  return fitted
    ..retain(
      1,
      attributeDiff(
        document.last.attributes,
        endsInBreak ? after.last.attributes : null,
      ),
    )
    ..trim();
}

/// Whether [change] deletes the character at [offset] or inserts after it.
bool _replacesFrom(Delta change, int offset) {
  var position = 0;
  for (final op in change.toList()) {
    if (op.isInsert) {
      if (position > offset) return true;
      continue;
    }
    position += op.length!;
    if (op.isDelete && position > offset) return true;
  }
  return false;
}

int _lengthOf(Delta delta) =>
    delta.toList().fold(0, (length, op) => length + op.length!);
