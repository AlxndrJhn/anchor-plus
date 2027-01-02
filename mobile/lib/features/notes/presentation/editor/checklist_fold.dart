import 'dart:collection';

import 'package:flutter/gestures.dart';
import 'package:flutter_quill/flutter_quill.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/motion/haptics.dart';
import '../../../../core/motion/springs.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/theme/tokens/anchor_tokens.dart';
import '../../../../core/widgets/pressable.dart';
import '../../../../l10n/l10n.dart';
import '../../domain/checklist_blocks.dart';
import '../../domain/folded_checklists.dart';
import '../../domain/note_blocks.dart';
import 'document_lines.dart';

/// Equal to [Attribute.checked]: the document and its delta never see it.
class FoldedCheckedAttribute extends ListAttribute {
  const FoldedCheckedAttribute() : super('checked');
}

const foldedTextStyle = TextStyle(
  fontSize: 0.01, // off-scale: a folded line takes no room
  height: 1,
  color: Color(0x00000000),
  decoration: TextDecoration.none,
);

bool isFoldedLine(Line line) =>
    line.style.attributes[Attribute.list.key] is FoldedCheckedAttribute;

class ListLine {
  const ListLine({
    this.endsList = false,
    this.checkedBelow = 0,
    this.isAllChecked = false,
    this.isFolded = false,
    this.number = 0,
  });

  final bool endsList;

  /// Set on the first of the checked items that fold away together, to their
  /// count.
  final int checkedBelow;

  /// Set with [checkedBelow] when every item of the checklist is checked, so
  /// it has no open line to type in.
  final bool isAllChecked;

  /// Whether its checklist's trailing checked items are folded away.
  final bool isFolded;

  /// 0 for lines without a number.
  final int number;
}

class TrackedChecklist {
  TrackedChecklist(this.lines, {required this.isFolded});

  final List<Line> lines;
  bool isFolded;
}

/// Whether each checklist is folded after a change. A list goes on from the
/// one most of its lines were in, or from the one in its place when the text
/// was put in anew. [saved] answers for a note that had no checklists yet.
List<TrackedChecklist> _carryFolds(
  List<TrackedChecklist> before,
  List<List<Line>> after,
  FoldedChecklists saved,
) {
  if (before.isEmpty) {
    return [
      for (final (i, lines) in after.indexed)
        TrackedChecklist(lines, isFolded: saved.contains(i)),
    ];
  }
  final listOf = HashMap<Line, int>.identity();
  for (final (i, list) in before.indexed) {
    for (final line in list.lines) {
      listOf[line] = i;
    }
  }
  final origins = [
    for (final lines in after)
      () {
        final shared = <int, int>{};
        int? origin;
        for (final line in lines) {
          final list = listOf[line];
          if (list != null) shared[list] = (shared[list] ?? 0) + 1;
        }
        for (final MapEntry(key: list, value: count) in shared.entries) {
          if (origin == null || count > shared[origin]!) origin = list;
        }
        return origin;
      }(),
  ];
  final goneOn = origins.toSet();
  bool isFolded(int i) {
    final origin = origins[i] ?? (goneOn.contains(i) ? null : i);
    return origin != null && origin < before.length && before[origin].isFolded;
  }

  return [
    for (final (i, lines) in after.indexed)
      TrackedChecklist(lines, isFolded: isFolded(i)),
  ];
}

class ListLines {
  ListLines._(this._lines, this.folded, this.checklists);

  static final empty = ListLines._(HashMap.identity(), const [], const []);

  /// Tags the folded lines. The checklists stay folded as they were [before],
  /// or as [saved] when there were none. A line [isWaiting] to move after its toggle
  /// counts as it was, so the fold row holds still until the line moves.
  factory ListLines.of(
    Document document, {
    required bool canFold,
    List<TrackedChecklist> before = const [],
    FoldedChecklists saved = FoldedChecklists.none,
    bool Function(Line line)? isWaiting,
  }) {
    bool isChecked(Line line) =>
        _isChecked(line) != (isWaiting?.call(line) ?? false);
    final all = <Line>[];
    for (final node in document.root.children) {
      if (node is Line) {
        all.add(node);
      } else if (node is Block) {
        for (final line in node.children) {
          if (line is Line) all.add(line);
        }
      }
    }
    final lines = HashMap<Line, ListLine>.identity();
    final folded = <TextRange>[];
    final numbers = _numbersOf(all);
    final runs = <(_ListKind, int, int)>[];
    var i = 0;
    while (i < all.length) {
      final kind = _kindOf(all[i]);
      if (kind == null) {
        i++;
        continue;
      }
      var end = i;
      while (end + 1 < all.length && _kindOf(all[end + 1]) == kind) {
        end++;
      }
      runs.add((kind, i, end));
      i = end + 1;
    }
    final checklists = _carryFolds(before, [
      for (final (kind, start, end) in runs)
        if (kind == _ListKind.checklist) all.sublist(start, end + 1),
    ], saved);
    var checklist = 0;
    for (final (kind, start, end) in runs) {
      final isFolded =
          kind == _ListKind.checklist && checklists[checklist++].isFolded;
      final items = [
        if (kind == _ListKind.checklist)
          for (final line in all.getRange(start, end + 1))
            (
              level: line.style.attributes.indentLevel,
              isChecked: isChecked(line),
            ),
      ];
      final checkedRuns = {
        if (canFold)
          for (final (first, last) in findCheckedRuns(items))
            start + first: start + last,
      };
      final isAllChecked = items.every((item) => item.isChecked);
      var runEnd = -1;
      for (var k = start; k <= end; k++) {
        final last = checkedRuns[k];
        if (last != null) runEnd = last;
        lines[all[k]] = ListLine(
          endsList: k == end,
          checkedBelow: last == null ? 0 : last - k + 1,
          // One "Add item" row per list.
          isAllChecked: k == start && last != null && isAllChecked,
          isFolded: isFolded,
          number: numbers[k],
        );
        if (kind == _ListKind.checklist) {
          _tag(all[k], isFolded: isFolded && k <= runEnd);
        }
        if (isFolded && last != null) {
          folded.add(
            TextRange(
              start: all[k].documentOffset,
              end: all[last].documentOffset + all[last].length - 1,
            ),
          );
        }
      }
    }
    return ListLines._(lines, folded, checklists);
  }

  final Map<Line, ListLine> _lines;

  /// Each from its first item's start to its last item's line break.
  final List<TextRange> folded;

  final List<TrackedChecklist> checklists;

  ListLine? operator [](Line line) => _lines[line];

  bool isFolded(int offset) =>
      folded.any((range) => offset >= range.start && offset <= range.end);

  static List<int> _numbersOf(List<Line> all) {
    final counts = List.filled(maxListIndent + 1, 0);
    return [
      for (final line in all)
        switch (_kindOf(line)) {
          null => _restart(counts),
          _ListKind.numbered => _count(
            counts,
            line.style.attributes.indentLevel.clamp(0, maxListIndent),
          ),
          _ => 0,
        },
    ];
  }

  static int _restart(List<int> counts) {
    counts.fillRange(0, counts.length, 0);
    return 0;
  }

  static int _count(List<int> counts, int level) {
    counts.fillRange(level + 1, counts.length, 0);
    return ++counts[level];
  }

  static void _tag(Line line, {required bool isFolded}) {
    if (isFoldedLine(line) == isFolded) return;
    if (isFolded) {
      line.applyAttribute(const FoldedCheckedAttribute());
    } else if (_isChecked(line)) {
      line.applyAttribute(Attribute.checked);
    }
  }
}

enum _ListKind { checklist, bullet, numbered }

_ListKind? _kindOf(Line line) =>
    switch (line.style.attributes[Attribute.list.key]?.value) {
      'checked' || 'unchecked' => _ListKind.checklist,
      'bullet' => _ListKind.bullet,
      'ordered' => _ListKind.numbered,
      _ => null,
    };

bool _isChecked(Line line) =>
    line.style.attributes[Attribute.list.key]?.value == 'checked';

/// Above the fold row of a checklist whose items are all checked.
class AddChecklistItemRow extends StatelessWidget {
  const AddChecklistItemRow({
    super.key,
    this.left = 0,
    required this.color,
    required this.onTap,
  });

  final double left;
  final Color color;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => RawGestureDetector(
    excludeFromSemantics: true,
    gestures: {
      // Holding the row would select the text under it.
      LongPressGestureRecognizer:
          GestureRecognizerFactoryWithHandlers<LongPressGestureRecognizer>(
            LongPressGestureRecognizer.new,
            (recognizer) => recognizer.onLongPress = () {},
          ),
    },
    child: Pressable(
      style: PressStyle.plain,
      onTap: () {
        Haptics.selection();
        onTap();
      },
      child: Semantics(
        button: true,
        child: SizedBox(
          height: AnchorTokens.sizeControlMedium,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              SizedBox(width: left),
              SizedBox(
                width: AnchorTokens.space32,
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: Padding(
                    padding: const EdgeInsets.only(left: 5),
                    // off-scale: centers the plus over the checkboxes
                    child: Icon(
                      LucideIcons.plus,
                      size: AnchorTokens.sizeIconSmall,
                      color: color,
                    ),
                  ),
                ),
              ),
              Text(
                context.l10n.editorAddItem,
                maxLines: 1,
                style: AppTypography.secondary.copyWith(
                  color: color,
                  height: 1,
                ),
              ),
            ],
          ),
        ),
      ),
    ),
  );
}

class CheckedFoldRow extends StatelessWidget {
  const CheckedFoldRow({
    super.key,
    required this.count,
    required this.isFolded,
    this.left = 0,
    required this.color,
    required this.onTap,
  });

  final int count;
  final bool isFolded;
  final double left;
  final Color color;
  final VoidCallback onTap;

  static String labelOf(int count, AppLocalizations l10n) =>
      l10n.editorCheckedItems(count);

  @override
  Widget build(BuildContext context) {
    final spring = Spring.snappy;
    return RawGestureDetector(
      excludeFromSemantics: true,
      gestures: {
        // Holding the row would select the text under it.
        LongPressGestureRecognizer:
            GestureRecognizerFactoryWithHandlers<LongPressGestureRecognizer>(
              LongPressGestureRecognizer.new,
              (recognizer) => recognizer.onLongPress = () {},
            ),
      },
      child: Pressable(
        style: PressStyle.plain,
        onTap: () {
          Haptics.selection();
          onTap();
        },
        child: Semantics(
          expanded: !isFolded,
          child: SizedBox(
            height: AnchorTokens.sizeControlMedium,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                SizedBox(width: left),
                SizedBox(
                  width: AnchorTokens.space32,
                  child: Align(
                    alignment: Alignment.centerLeft,
                    child: Padding(
                      padding: const EdgeInsets.only(left: 5),
                      // off-scale: centers the chevron over the checkboxes
                      child: AnimatedRotation(
                        turns: isFolded ? -0.25 : 0,
                        duration: context.motion(spring.duration),
                        curve: spring.curve,
                        child: Icon(
                          LucideIcons.chevronDown,
                          size: AnchorTokens.sizeIconSmall,
                          color: color,
                        ),
                      ),
                    ),
                  ),
                ),
                Text(
                  labelOf(count, context.l10n),
                  maxLines: 1,
                  style: AppTypography.secondary.copyWith(
                    color: color,
                    height: 1,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
