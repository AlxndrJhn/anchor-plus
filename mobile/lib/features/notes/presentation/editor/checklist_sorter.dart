import 'dart:async';

import 'package:dart_quill_delta/dart_quill_delta.dart';
import 'package:flutter/services.dart';
import 'package:flutter_quill/flutter_quill.dart';

import '../../domain/note_blocks.dart';
import 'checklist_lines.dart';
import 'document_lines.dart';

class ChecklistSorter {
  ChecklistSorter(
    this._controller, {
    required bool Function() isEnabled,
    Duration Function()? delay,
    void Function(Delta move, TextSelection selection)? compose,
    VoidCallback? onSettled,
  }) : _isEnabled = isEnabled,
       _delay = delay ?? (() => Duration.zero),
       _compose = compose,
       _onSettled = onSettled;

  final QuillController _controller;
  final bool Function() _isEnabled;
  final Duration Function() _delay;
  final void Function(Delta move, TextSelection selection)? _compose;

  /// A waiting line stopped waiting without a move.
  final VoidCallback? _onSettled;
  final List<_PendingSort> _waiting = [];
  bool _isDisposed = false;

  void handleChange(DocChange change) {
    if (_isDisposed) return;
    final history = _controller.document.history;
    // Undo and Redo leave each item where it was.
    if (history.stack.redo.isNotEmpty) return cancelAll();
    for (final pending in _waiting) {
      pending.newline = change.change.transformPosition(pending.newline);
    }
    if (change.source != ChangeSource.local || !_isEnabled()) return;

    final newline = _toggledNewlineOffset(change);
    // Zero after a Redo with no more to come.
    if (newline == null || history.lastRecorded == 0) return;

    final waiting = _waiting.where((s) => s.newline == newline).firstOrNull;
    if (waiting != null) {
      _cancel(waiting);
      return;
    }
    // A line that stays put isn't waiting: nothing would settle it. It may
    // be folded away with the caret in it once the lists are read again.
    if (_sortOf(newline) == null) {
      scheduleMicrotask(() {
        if (!_isDisposed) _compose?.call(Delta(), _controller.selection);
      });
      return;
    }
    final pending = _PendingSort(
      newline,
      lastRecorded: history.lastRecorded,
      steps: history.stack.undo.length,
    );
    _waiting.add(pending);
    final delay = _delay();
    if (delay == Duration.zero) {
      // A microtask runs before the editor's post-frame selection restore.
      scheduleMicrotask(() => _run(pending));
    } else {
      pending.timer = Timer(delay, () => _run(pending));
    }
  }

  /// Whether [line] was just toggled and is still to move to its place.
  bool isWaiting(Line line) {
    if (_waiting.isEmpty) return false;
    final newline = line.documentOffset + line.length - 1;
    return _waiting.any((s) => s.newline == newline);
  }

  void cancelAll() {
    for (final pending in [..._waiting]) {
      _cancel(pending);
    }
  }

  void dispose() {
    _isDisposed = true;
    cancelAll();
  }

  void _cancel(_PendingSort pending) {
    pending.timer?.cancel();
    _waiting.remove(pending);
  }

  void _run(_PendingSort pending) {
    if (_isDisposed || !_waiting.remove(pending)) return;
    if (!_isEnabled()) return _onSettled?.call();
    final history = _controller.document.history;
    // The move joins the check's Undo step unless something came between.
    if (history.lastRecorded == pending.lastRecorded &&
        history.stack.undo.length == pending.steps) {
      history.lastRecorded = DateTime.now().millisecondsSinceEpoch;
    }
    _sortToggledLine(pending.newline);
  }

  int? _toggledNewlineOffset(DocChange change) {
    var position = 0;
    int? found;
    Object? value;
    for (final op in change.change.toList()) {
      if (!op.isRetain) return null;
      final list = op.attributes?[Attribute.list.key];
      if (isChecklistValue(list)) {
        if (found != null || op.length != 1) return null;
        found = position;
        value = list;
      }
      position += op.length!;
    }
    if (found == null) return null;
    final was = _listValueAt(change.before, found);
    return isChecklistValue(was) && was != value ? found : null;
  }

  static Object? _listValueAt(Delta document, int offset) {
    var position = 0;
    for (final op in document.toList()) {
      position += op.length!;
      if (position > offset) return op.attributes?[Attribute.list.key];
    }
    return null;
  }

  _Sort? _sortOf(int newlineOffset, [Document? document]) {
    final lines = parseDocumentLines(document ?? _controller.document);
    final lineIndex = lineIndexAt(lines, newlineOffset);
    if (lineIndex == -1 || !lines[lineIndex].isChecklist) return null;

    final (groupStart, groupEnd) = checklistGroupAround(lines, lineIndex);
    final order = checklistSortOrder(lines, groupStart, groupEnd, lineIndex);
    if (order == null) return null;
    return (
      lines: lines,
      lineIndex: lineIndex,
      groupStart: groupStart,
      order: order,
    );
  }

  /// The change that ticks or unticks the item whose line break is at
  /// [newlineOffset] and, when sorting is on, moves it to its place in the
  /// same step, with [selection] carried along. `lineStart` is where the item
  /// starts afterwards.
  ({Delta change, TextSelection selection, int lineStart}) toggleNow(
    int newlineOffset, {
    required bool checked,
    required TextSelection selection,
  }) {
    final check = Delta()
      ..retain(newlineOffset)
      ..retain(1, {
        Attribute.list.key: checked
            ? Attribute.checked.value
            : Attribute.unchecked.value,
      });
    final stays = (
      change: check,
      selection: selection,
      lineStart: _controller.document
          .queryChild(newlineOffset)
          .node!
          .documentOffset,
    );
    if (!_isEnabled()) return stays;
    final document = Document.fromDelta(_controller.document.toDelta())
      ..compose(check, ChangeSource.local);
    final sort = _sortOf(newlineOffset, document);
    if (sort == null) return stays;
    final (move, kept) = _moveOf(document, sort, selection);
    final (:lines, :lineIndex, :groupStart, :order) = sort;
    return (
      change: check.compose(move),
      selection: kept,
      lineStart: offsetInOrder(
        lines,
        groupStart,
        order,
        lines[lineIndex].startOffset,
      ),
    );
  }

  void _sortToggledLine(int newlineOffset) {
    final sort = _sortOf(newlineOffset);
    if (sort == null) {
      _onSettled?.call();
      // The item may now be folded away with the caret in it.
      _compose?.call(Delta(), _controller.selection);
      return;
    }
    final selection = _controller.selection;
    final (move, kept) = _moveOf(_controller.document, sort, selection);
    final compose = _compose;
    if (compose != null) {
      compose(move, kept);
    } else {
      _controller
        ..compose(move, selection, ChangeSource.local)
        ..updateSelection(kept, ChangeSource.local);
    }
  }

  /// The move that puts [sort]'s line in its place in [document], and
  /// [selection] following the lines it was in.
  (Delta, TextSelection) _moveOf(
    Document document,
    _Sort sort,
    TextSelection selection,
  ) {
    final (:lines, lineIndex: _, :groupStart, :order) = sort;
    final move = buildGroupReorderDelta(document, lines, groupStart, order);
    int follow(int offset) => offsetInOrder(lines, groupStart, order, offset);

    return (
      move,
      selection.copyWith(
        baseOffset: follow(selection.baseOffset),
        extentOffset: follow(selection.extentOffset),
      ),
    );
  }
}

typedef _Sort = ({
  List<ParsedLine> lines,
  int lineIndex,
  int groupStart,
  List<int> order,
});

class _PendingSort {
  _PendingSort(this.newline, {required this.lastRecorded, required this.steps});

  int newline;
  final int lastRecorded;
  final int steps;
  Timer? timer;
}
