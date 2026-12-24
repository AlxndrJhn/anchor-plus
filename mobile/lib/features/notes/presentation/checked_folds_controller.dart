import 'dart:math' as math;

import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../app/app_bootstrap.dart';
import '../../../core/storage/preferences_repository.dart';
import '../domain/folded_checklists.dart';

part 'checked_folds_controller.g.dart';

@Riverpod(keepAlive: true)
class CheckedFolds extends _$CheckedFolds {
  static const _maxNotes = 500;

  @override
  Map<String, FoldedChecklists> build() => Map.fromEntries(
    ref
        .watch(appBootstrapProvider)
        .foldedChecklistNotes
        .map(FoldedChecklists.parse),
  );

  Future<void> setFolded(String noteId, FoldedChecklists folded) async {
    if ((state[noteId] ?? FoldedChecklists.none) == folded) return;
    final next = {...state}..remove(noteId);
    if (!folded.isEmpty) next[noteId] = folded;
    state = next;
    await ref
        .read(preferencesRepositoryProvider)
        .setFoldedChecklistNotes(
          next.entries
              .skip(math.max(0, next.length - _maxNotes))
              .map((entry) => entry.value.save(entry.key))
              .toList(),
        );
  }
}
