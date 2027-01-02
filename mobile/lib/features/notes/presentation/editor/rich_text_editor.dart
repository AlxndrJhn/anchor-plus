import 'dart:async';
import 'dart:convert';
import 'dart:math' as math;

import 'package:dart_quill_delta/dart_quill_delta.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter/services.dart';
import 'package:flutter_quill/flutter_quill.dart';
// Reads pictures from the clipboard; flutter_quill exports it for this.
// ignore: experimental_member_use
import 'package:flutter_quill/internal.dart' show ClipboardServiceProvider;
// Reads pictures from the clipboard; flutter_quill exports it for this.
// ignore: experimental_member_use
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/motion/haptics.dart';
import '../../../../core/motion/springs.dart';
import '../../../../core/search/search_pattern.dart';
import '../../../../core/theme/context_extensions.dart';
import '../../../../core/theme/tokens/anchor_tokens.dart';
import '../../../../l10n/l10n.dart';
import '../../data/collab/collab_session.dart';
import '../../domain/folded_checklists.dart';
import '../../domain/note_blocks.dart';
import 'block_spacing.dart';
import 'caret_handle_controller.dart';
import 'checklist_drag_controller.dart';
import 'checklist_drag_overlay.dart';
import 'checklist_fold.dart';
import 'checklist_lines.dart';
import 'checklist_sorter.dart';
import 'copied_note_text.dart';
import 'date_command.dart';
import 'document_lines.dart';
import 'editor_format.dart';
import 'editor_geometry.dart';
import 'editor_handles.dart';
import 'editor_link.dart';
import 'editor_long_press.dart';
import 'editor_palette.dart';
import 'editor_paste.dart';
import 'editor_styles.dart';
import 'editor_text_menu.dart';
import 'highlight_underlay.dart';
import 'line_direction.dart';
import 'line_kind.dart';
import 'list_markers.dart';
import 'markdown_shortcuts.dart';
import 'note_text_controller.dart';
import 'plain_insert_rule.dart';
import 'remote_change.dart';
import 'remote_cursors.dart';
import 'selection_handles_controller.dart';
import 'slash_hint.dart';
import 'text_formats.dart';
import 'text_handle.dart';
import 'word_corrections.dart';

/// Picture types the keyboard may insert, which upload as attachments.
const insertableImageTypes = <String>[
  'image/png',
  'image/jpeg',
  'image/gif',
  'image/webp',
];

/// Doesn't scroll by itself; the note page scrolls it.
class RichTextEditor extends StatefulWidget {
  const RichTextEditor({
    super.key,
    this.initialContent,
    this.contentVersion = 0,
    this.onChanged,
    this.onEditingChanged,
    this.canEdit = true,
    required this.focusNode,
    this.sortChecklistItems = true,
    required this.scrollController,
    required this.palette,
    this.onLinkTap,
    this.bottomInset = 80, // off-scale: room under the text when not given
    this.onReadOnlyTap,
    this.onSelectionChanged,
    this.collabPeers,
    this.onLocalChange,
    this.hasSlashHint = false,
    this.onBlankChanged,
    this.onBackspaceAtStart,
    this.foldedChecklists = FoldedChecklists.none,
    this.onFoldedChecklistsChanged,
    this.visibleArea,
    this.onImageInserted,
    this.searchTerm,
    this.searchOptions = const SearchOptions(),
    this.embedBuilders,
    this.onItemChecked,
  });

  final String? initialContent;

  /// A new value loads [initialContent] again, even when its text is unchanged.
  final int contentVersion;

  /// Fires when the document changes, not when only the selection moves.
  final VoidCallback? onChanged;
  final ValueChanged<bool>? onEditingChanged;
  final bool canEdit;
  final FocusNode focusNode;
  final bool sortChecklistItems;
  final ScrollController scrollController;
  final EditorPalette palette;

  /// A tap or long-press on a link.
  final ValueChanged<EditorLink>? onLinkTap;

  final double bottomInset;

  final VoidCallback? onReadOnlyTap;

  final ValueChanged<TextSelection>? onSelectionChanged;

  /// Who else is editing, whose carets show.
  final ValueNotifier<List<CollabPeer>>? collabPeers;

  /// A change this person made in the text; others' don't come here.
  final ValueChanged<Delta>? onLocalChange;

  /// Whether "Type / for more" shows while the note holds nothing yet.
  final bool hasSlashHint;

  final ValueChanged<bool>? onBlankChanged;

  /// Gets the first line's words, already taken out of the note.
  final ValueChanged<String>? onBackspaceAtStart;

  final FoldedChecklists foldedChecklists;

  /// A tap ticked the item reading `label` and it went out of sight, folded
  /// away or off the screen; [UndoableEdit.undo] unticks it and puts it back
  /// where it was.
  final void Function(UndoableEdit edit, String label)? onItemChecked;

  /// Fires when one is folded or opened, and when a folded one's place among
  /// the note's checklists changes.
  final ValueChanged<FoldedChecklists>? onFoldedChecklistsChanged;

  /// In global coordinates; null falls back to the scroll view's edges.
  final Rect? Function()? visibleArea;

  /// Called with a picture the keyboard inserts (for example a screenshot
  /// pasted from Gboard's clipboard), or pasted with "Paste picture", and
  /// where in the text the caret was. Null keeps the keyboard from offering
  /// pictures, and the menu from pasting them.
  final void Function(Uint8List bytes, String mimeType, int offset)?
  onImageInserted;

  /// The search the note was opened from: its matches are marked and the
  /// first is scrolled into view, until the text is edited.
  final String? searchTerm;

  /// How [searchTerm] is read: as a regular expression, matching case.
  final SearchOptions searchOptions;

  /// Draw the embeds the text may hold (pictures placed in the text).
  final Iterable<EmbedBuilder>? embedBuilders;

  @override
  State<RichTextEditor> createState() => RichTextEditorState();
}

class RichTextEditorState extends State<RichTextEditor>
    with TickerProviderStateMixin {
  late NoteTextController _controller;
  late final ChecklistSorter _sorter;
  late final ChecklistDragController _drag;
  late final CaretHandleController _caretHandle;
  late final SelectionHandlesController _selectionHandles;
  late final EditorLongPress _longPress;
  StreamSubscription<DocChange>? _onChangedSub;
  GlobalKey<EditorState> _editorKey = GlobalKey<EditorState>();
  late final EditorMenuReopener _menuReopener;
  final GlobalKey _stackKey = GlobalKey();
  final ValueNotifier<int> _paintTick = ValueNotifier(0);
  final RecentlyActivePeers _recentPeers = RecentlyActivePeers();
  final ValueNotifier<String?> _slashQuery = ValueNotifier(null);

  late final Listenable _handleMoves = Listenable.merge([
    _controller,
    _paintTick,
    _caretHandle,
    _selectionHandles,
  ]);
  bool _isHandleRefreshScheduled = false;

  late final EditorGeometry _geometry = EditorGeometry(
    editor: () => _renderEditor,
    visibleArea: _visibleArea,
    screenHeight: () {
      final view = View.of(context);
      return view.physicalSize.height / view.devicePixelRatio;
    },
    scrollController: () => widget.scrollController,
    visibleOffset: (offset) {
      final nearest = _nearestVisibleOffset(offset);
      return _lists.isFolded(nearest) ? null : nearest;
    },
  );

  /// Null once the text is edited.
  SearchPattern? _search;

  int? _typedSlashOffset;
  late TextSelection _selection;
  bool _isEditing = false;
  bool _isApplying = false;
  bool _isApplyingRemote = false;
  late bool _isBlank;
  SlashHint? _slashHint;

  final Map<Line, Timer> _justCheckedTimers = {};
  final OverlayPortalController _ghost = OverlayPortalController();
  final _hiddenControls = HiddenSelectionControls();
  final ListMarkerCache _markers = ListMarkerCache();
  ListLines _lists = ListLines.empty;
  late FoldedChecklists _folded = widget.foldedChecklists;
  UndoableEdit? _undoable;
  bool _isEditingWithoutFocus = false;
  bool _isMovingItem = false;

  /// Quill keeps this much under the caret on its own.
  static const double _caretMargin = AnchorTokens.space8;

  late final AnimationController _caretScroll = AnimationController.unbounded(
    vsync: this,
  )..addListener(_followCaretScroll);
  double _caretScrollTarget = 0;

  NoteTextController get controller => _controller;

  @visibleForTesting
  ChecklistDragController get checklistDrag => _drag;

  RenderEditor? get _renderEditor => _editorKey.currentState?.renderEditor;

  RenderBox? get _overlayBox =>
      _stackKey.currentContext?.findRenderObject() as RenderBox?;

  @override
  void initState() {
    super.initState();
    _controller = _createController(widget.initialContent);
    _controller.readOnly = !widget.canEdit;
    _selection = _controller.selection;
    _isBlank = _isBlankNote(_controller.document);
    _sorter = ChecklistSorter(
      _controller,
      isEnabled: () => widget.sortChecklistItems,
      delay: () => context.motion(AnchorTokens.motionDurationSinkDelay),
      compose: _composeMove,
      onSettled: () {
        if (!mounted) return;
        _refreshLists();
        setState(() {});
      },
    );
    _drag = ChecklistDragController(
      controller: _controller,
      editor: () => _renderEditor,
      overlay: () => _overlayBox,
      scrollController: () => widget.scrollController,
      vsync: this,
      onDrop: _composeMove,
      visibleArea: _visibleArea,
      isFolded: (offset) => _lists.isFolded(offset),
      listEndGap: () => context.noteTypography.listEndGap,
    )..dragged.addListener(_dragChanged);
    _caretHandle = CaretHandleController(
      controller: _controller,
      geometry: _geometry,
      vsync: this,
      onDragStart: _hideTextMenu,
      onTap: _toggleTextMenu,
    );
    _selectionHandles = SelectionHandlesController(
      controller: _controller,
      geometry: _geometry,
      vsync: this,
      onDragStart: _hideTextMenu,
      onDragEnd: () => _editorKey.currentState?.showToolbar(),
      onTap: _toggleTextMenu,
    );
    _longPress = EditorLongPress(
      controller: _controller,
      editor: () => _renderEditor,
      caret: _caretHandle,
    );
    _refreshLists();
    _listen();
    widget.collabPeers?.addListener(_peersChanged);
    widget.focusNode.addListener(_onFocusChanged);
    widget.scrollController.addListener(_refreshHandles);
    final search = SearchPattern(
      widget.searchTerm ?? '',
      options: widget.searchOptions,
    );
    if (!search.isEmpty) {
      _search = search;
      WidgetsBinding.instance.addPostFrameCallback((_) => _showFirstMatch());
    }
    _repaintMarks();
    unawaited(EditorTextMenu.prepare());
    _menuReopener = EditorMenuReopener(
      isScrolling: () => mounted
          ? context
                .findAncestorStateOfType<ScrollableState>()
                ?.position
                .isScrollingNotifier
          : null,
      selection: () => _controller.selection,
      open: () => _editorKey.currentState?.showToolbar(),
    );
  }

  /// Scrolls the first match of the search into view.
  void _showFirstMatch() {
    final search = _search;
    final editor = _renderEditor;
    if (!mounted || search == null || editor == null || !editor.hasSize) {
      return;
    }
    final first = search
        .allMatches(_controller.document.toPlainText())
        .firstOrNull;
    if (first == null) return;
    final at = first.start;
    final caret = editor.getLocalRectForCaret(TextPosition(offset: at));
    editor.showOnScreen(
      rect: caret.inflate(AnchorTokens.space48),
      duration: context.motion(AnchorTokens.motionDurationSlow),
      curve: AnchorTokens.motionEaseStandard,
    );
  }

  Delta get collabDoc => _controller.document.toDelta();

  /// Someone else's change: the caret stays with the text it's beside, the
  /// keyboard stays as it is, and it isn't for this person's undo.
  void applyRemote(Delta remote) {
    final change = keepingLastBreak(_controller.document.toDelta(), remote);
    if (change.isEmpty) return;
    final selection = _controller.selection;
    final moved = selection.copyWith(
      baseOffset: change.transformPosition(selection.baseOffset, force: false),
      extentOffset: change.transformPosition(
        selection.extentOffset,
        force: false,
      ),
    );
    // Undo takes back this person's edits, moved over the others' text.
    final history = _controller.document.history;
    _editWithoutFocus(() {
      history.ignoreChange = true;
      _isApplyingRemote = true;
      try {
        _controller.compose(change, moved, ChangeSource.remote);
      } finally {
        history.ignoreChange = false;
        _isApplyingRemote = false;
      }
      history.transform(change);
    });
  }

  void _peersChanged() {
    final peers = widget.collabPeers?.value;
    if (peers != null) _recentPeers.update(peers);
  }

  /// `changes` belongs to the document: listen again after `document =`.
  void _listen() {
    _onChangedSub = _controller.changes.listen((change) {
      // Editing ends the search's marks.
      if (change.source == ChangeSource.local) {
        _search = null;
        _caretHandle.hide();
        widget.onLocalChange?.call(change.change);
      }
      _followUndoable(change);
      // First: the lists read which lines wait to move.
      _sorter.handleChange(change);
      _refreshLists();
      _unfoldAtCaret(change);
      widget.onChanged?.call();
      _repaintMarks();
      _checkBlank();
      _checkDateCommand(change);
    });
    _controller
      ..addListener(_checkSlash)
      ..addListener(_checkSelection);
  }

  /// `/date` and a space or Enter, typed, become today's date.
  void _checkDateCommand(DocChange change) {
    if (change.source != ChangeSource.local || !widget.canEdit) return;
    final start = finishedDateCommandAt(_controller.document, change.change);
    if (start == null) return;
    // After the keyboard's own change has settled, like checklist sorting.
    scheduleMicrotask(() => _expandDateCommand(start));
  }

  /// Puts today's date where `/date` was typed.
  void _expandDateCommand(int start) {
    if (!mounted) return;
    final typed = _controller.document.getPlainText(start, dateCommand.length);
    if (typed.toLowerCase() != dateCommand) return;
    final date = formatLongDate(DateTime.now());
    final shift = date.length - dateCommand.length;
    final selection = _controller.selection;
    int moved(int offset) => offset > start ? offset + shift : offset;
    _controller.replaceText(
      start,
      dateCommand.length,
      date,
      selection.copyWith(
        baseOffset: moved(selection.baseOffset),
        extentOffset: moved(selection.extentOffset),
      ),
    );
  }

  /// Today's date at the caret ("Oct 28th 2026"), as the slash menu's Date.
  void insertDate() {
    if (!widget.canEdit) return;
    final at = caretOffset;
    final selection = _controller.selection;
    final length = selection.isValid ? selection.end - at : 0;
    final date = formatLongDate(DateTime.now());
    _controller.replaceText(
      at,
      length < 0 ? 0 : length,
      date,
      TextSelection.collapsed(offset: at + date.length),
    );
  }

  void _unlisten() {
    _onChangedSub?.cancel();
    _controller
      ..removeListener(_checkSlash)
      ..removeListener(_checkSelection);
  }

  void _checkSelection() {
    if (_isMovingItem) return;
    final selection = _controller.selection;
    final previous = _selection;
    if (selection == previous) return;
    // Someone else's typing moves the caret with its text: the handle stays.
    if (!_isApplyingRemote) {
      _caretHandle.selectionChanged(previous, selection);
    }
    _selection = selection;
    _selectionHandles.update(hasFocus: hasFocus);
    // A box ticked while only reading leaves the fold as it is.
    final isReadingTick = _isEditingWithoutFocus && !hasFocus;
    if (!isReadingTick &&
        !_isCharacterBefore(previous, selection) &&
        _overlapsFoldedLines(selection)) {
      // Undo moves the caret before its change arrives here.
      _refreshLists();
      if (_overlapsFoldedLines(selection)) _unfoldSoon();
    }
    widget.onSelectionChanged?.call(selection);
  }

  /// For Backspace, an iPhone's keyboard first selects what it takes out.
  bool _isCharacterBefore(TextSelection caret, TextSelection selection) =>
      caret.isCollapsed &&
      selection.start == caret.start - 1 &&
      selection.end == caret.start;

  bool _overlapsFoldedLines(
    TextSelection selection, {
    TrackedChecklist? within,
  }) {
    if (!selection.isValid || _lists.folded.isEmpty) return false;
    var line = _controller.document.queryChild(selection.start).node;
    while (line is Line) {
      if (isFoldedLine(line) && (within?.lines.contains(line) ?? true)) {
        return true;
      }
      if (line.documentOffset + line.length > selection.end) return false;
      line = line.nextLine;
    }
    return false;
  }

  void _unfoldAtCaret(DocChange change) {
    if (_isEditingWithoutFocus || change.source != ChangeSource.local) return;
    final changesText = change.change.toList().any((op) => !op.isRetain);
    if (changesText && _overlapsFoldedLines(_controller.selection)) {
      _unfoldSoon();
    }
  }

  void _unfoldSoon() => _outsideBuild(() {
    final selection = _controller.selection;
    _setFolded([
      for (final list in _lists.checklists)
        if (list.isFolded && _overlapsFoldedLines(selection, within: list))
          list,
    ], false);
  });

  void _outsideBuild(VoidCallback callback) {
    final phase = SchedulerBinding.instance.schedulerPhase;
    if (phase != SchedulerPhase.persistentCallbacks) return callback();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) callback();
    });
  }

  /// Must run before Quill builds the lines, whose leadings read it.
  void _refreshLists() {
    _lists = ListLines.of(
      _controller.document,
      canFold: widget.sortChecklistItems,
      before: _lists.checklists,
      saved: _folded,
      isWaiting: _sorter.isWaiting,
    );
    // Blank also while the text is still on its way.
    if (_controller.document.length > 1) _outsideBuild(_reportFolds);
  }

  void _reportFolds() {
    final folds = [for (final list in _lists.checklists) list.isFolded];
    if (_folded.describes(folds)) return;
    _folded = FoldedChecklists({
      for (final (i, isFolded) in folds.indexed)
        if (isFolded) i,
    });
    widget.onFoldedChecklistsChanged?.call(_folded);
  }

  void _toggleFold(Line line) {
    _hideTextMenu();
    for (final list in _lists.checklists) {
      if (list.lines.contains(line)) return _setFolded([list], !list.isFolded);
    }
  }

  /// Puts an empty open item above [line], the first of a checklist whose
  /// items are all checked, and the cursor in it.
  void _addItemAbove(Line line) {
    _sorter.cancelAll();
    final offset = line.documentOffset;
    final indent = line.style.attributes[Attribute.indent.key]?.value;
    _controller.ownUndoStep(() {
      _controller.compose(
        Delta()
          ..retain(offset)
          ..insert('\n', {
            Attribute.list.key: Attribute.unchecked.value,
            Attribute.indent.key: ?indent,
          }),
        _controller.selection,
        ChangeSource.local,
      );
      return true;
    });
    _controller.updateSelection(
      TextSelection.collapsed(offset: offset),
      ChangeSource.local,
    );
    widget.focusNode.requestFocus();
  }

  void _setFolded(List<TrackedChecklist> lists, bool isFolded) {
    if (lists.isEmpty) return;
    for (final list in lists) {
      list.isFolded = isFolded;
    }
    _refreshLists();
    _repaintMarks();
    setState(() {});
  }

  void _dragChanged() {
    final isDragged = _drag.dragged.value != null;
    if (isDragged) {
      _sorter.cancelAll();
      _ghost.show();
    } else {
      _ghost.hide();
    }
    _repaintMarks();
    setState(() {});
  }

  void _composeWithoutFocus(Delta move) => _editWithoutFocus(
    () => _controller.compose(move, _controller.selection, ChangeSource.local),
  );

  void _composeMove(Delta move, TextSelection? selection) {
    if (move.isEmpty &&
        !_overlapsFoldedLines(selection ?? _controller.selection)) {
      return;
    }
    _editWithoutFocus(() {
      final toggledStyle = _controller.toggledStyle;
      final caretBefore = _controller.selection.baseOffset;
      _isMovingItem = true;
      _controller.compose(move, _controller.selection, ChangeSource.local);
      _isMovingItem = false;
      _refreshLists();
      _controller
        ..updateSelection(
          _outsideFold(selection ?? _controller.selection),
          ChangeSource.local,
        )
        ..keepStepCarets(undone: caretBefore)
        ..forceToggledStyle(toggledStyle);
    });
  }

  TextSelection _outsideFold(TextSelection selection) => selection.isCollapsed
      ? TextSelection.collapsed(
          offset: _nearestVisibleOffset(selection.baseOffset),
        )
      : selection;

  void _checkBlank() {
    final isBlank = _isBlankNote(_controller.document);
    if (isBlank == _isBlank) return;
    setState(() => _isBlank = isBlank);
    widget.onBlankChanged?.call(isBlank);
  }

  /// Paint runs after layout in the same frame: the marks read the new lines.
  void _repaintMarks() {
    _paintTick.value++;
    _refreshHandles();
  }

  void _refreshHandles() {
    if (_isHandleRefreshScheduled) return;
    _isHandleRefreshScheduled = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _isHandleRefreshScheduled = false;
      if (!mounted) return;
      _caretHandle.refresh();
      _selectionHandles.refresh();
    });
  }

  @override
  void didUpdateWidget(covariant RichTextEditor oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.focusNode != widget.focusNode) {
      oldWidget.focusNode.removeListener(_onFocusChanged);
      widget.focusNode.addListener(_onFocusChanged);
    }
    if (oldWidget.scrollController != widget.scrollController) {
      oldWidget.scrollController.removeListener(_refreshHandles);
      widget.scrollController.addListener(_refreshHandles);
    }
    _refreshHandles();
    if (oldWidget.canEdit != widget.canEdit) {
      _controller.readOnly = !widget.canEdit;
      // Quill follows the focus only when it starts out editable.
      _editorKey = GlobalKey<EditorState>();
      if (!widget.canEdit) _caretHandle.hide();
    }
    if (widget.foldedChecklists != oldWidget.foldedChecklists &&
        widget.foldedChecklists != _folded) {
      _folded = widget.foldedChecklists;
      for (final (i, list) in _lists.checklists.indexed) {
        list.isFolded = _folded.contains(i);
      }
      _refreshLists();
    } else if (widget.sortChecklistItems != oldWidget.sortChecklistItems) {
      _refreshLists();
    }
    if (widget.initialContent != oldWidget.initialContent ||
        widget.contentVersion != oldWidget.contentVersion) {
      // The new text notifies the toolbar, which can't rebuild mid-build.
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _syncExternalContent();
      });
    }
  }

  /// Doesn't fire [RichTextEditor.onChanged] or touch focus.
  void _syncExternalContent() {
    final incoming = _parseDocument(widget.initialContent);
    final before = _controller.document.toDelta();
    final after = incoming.toDelta();
    if (after == before) return;
    final offset = before
        .diff(after)
        .transformPosition(_controller.selection.extentOffset, force: false);
    _drag.cancel();
    _caretHandle.hide();
    _sorter.cancelAll();
    _undoable = null;
    _unlisten();
    _editWithoutFocus(() {
      _controller.document = incoming;
      _refreshLists();
      _controller.updateSelection(
        TextSelection.collapsed(
          offset: offset.clamp(0, _controller.document.length - 1),
        ),
        ChangeSource.silent,
      );
      _listen();
    });
    _checkSelection();
    _hideTextMenu();
    _checkBlank();
  }

  /// Call right after an edit to keep the focus and the keyboard as they are.
  void leaveFocus() => _editWithoutFocus(() {});

  /// Edits without moving focus or raising the keyboard. Quill reads both
  /// guards during the next build.
  void _editWithoutFocus(VoidCallback edit) {
    _isEditingWithoutFocus = true;
    _controller
      ..ignoreFocusOnTextChange = true
      ..skipRequestKeyboard = true;
    edit();
    setState(() {});
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      _isEditingWithoutFocus = false;
      _controller
        ..ignoreFocusOnTextChange = false
        ..skipRequestKeyboard = false;
    });
  }

  void _onContentInserted(KeyboardInsertedContent content) {
    final bytes = content.data;
    if (bytes == null || bytes.isEmpty) return;
    widget.onImageInserted?.call(bytes, content.mimeType, caretOffset);
  }

  /// What the text menu's "Paste picture" does, offered when the clipboard
  /// holds a picture; null where pictures can't go in.
  ValueChanged<Uint8List>? get _pastePictureAction {
    final onImage = widget.onImageInserted;
    if (onImage == null || !widget.canEdit) return null;
    return (bytes) {
      final at = caretOffset;
      _editorKey.currentState?.hideToolbar();
      onImage(bytes, imageMimeType(bytes), at);
    };
  }

  @override
  void dispose() {
    _menuReopener.dispose();
    _caretScroll.dispose();
    for (final timer in _justCheckedTimers.values) {
      timer.cancel();
    }
    _drag
      ..dragged.removeListener(_dragChanged)
      ..dispose();
    widget.scrollController.removeListener(_refreshHandles);
    _caretHandle.dispose();
    _selectionHandles.dispose();
    _sorter.dispose();
    _unlisten();
    _undoable?._closedAs = _controller.document.toDelta();
    widget.focusNode.removeListener(_onFocusChanged);
    _controller.dispose();
    _slashHint?.dispose();
    widget.collabPeers?.removeListener(_peersChanged);
    _recentPeers.dispose();
    _paintTick.dispose();
    _slashQuery.dispose();
    super.dispose();
  }

  void _onFocusChanged() {
    final wasEditing = _isEditing;
    if (!widget.canEdit && widget.focusNode.hasFocus) {
      SystemChannels.textInput.invokeMethod('TextInput.hide');
      setState(() => _isEditing = false);
    } else {
      setState(() => _isEditing = widget.focusNode.hasFocus);
    }
    if (wasEditing != _isEditing && widget.canEdit) {
      widget.onEditingChanged?.call(_isEditing);
    }
    if (!hasFocus) _caretHandle.hide();
    _selectionHandles.update(hasFocus: hasFocus);
    _checkSlash();
  }

  NoteTextController _createController(String? content) {
    // ignore: experimental_member_use
    final config = QuillControllerConfig(
      // ignore: experimental_member_use
      clipboardConfig: QuillClipboardConfig(
        // ignore: experimental_member_use
        onClipboardPaste: () async {
          await _pasteClipboard();
          return true;
        },
        // ignore: experimental_member_use
        enableExternalRichPaste: false,
      ),
    );
    return NoteTextController(
      document: _parseDocument(content)
        ..setCustomRules(const [PlainInsertRule()]),
      selection: const TextSelection.collapsed(offset: 0),
      config: config,
      onReplaceText: _noteTyping,
      isFloatingCursorActive: () => _geometry.isFloatingCursorActive,
    );
  }

  /// Quill sends typing here one character at a time, a paste all at once,
  /// and a word the keyboard corrects as the part that changed.
  bool _noteTyping(int index, int length, Object? data) {
    if (!_isApplying && data is String) _keepStyles(index, length, data);
    if (data == '' && length == 1 && _isBackspaceAtLineStart(index)) {
      return !_controller.handleBackspaceAtLineStart(index + 1);
    }
    if (_isApplying || data is! String || data.isEmpty) return true;
    if (data == '\n' &&
        length == 0 &&
        (_stepOutBelowChecked(index) || _enterAboveFolded(index))) {
      return false;
    }
    if (length > 0 && _isToTheEnd(index, length)) {
      _replaceKeepingLastBreak(index, length, data);
      return false;
    }
    if (data.length > 1 && _pasteTyped(index, length, data)) return false;
    final isRewrite =
        data.length > 1 && length > 0 && _replaceChanged(index, length, data);
    if (data == '/') _typedSlashOffset = index;
    if (data == '`') {
      final caret = index + 1;
      scheduleMicrotask(() => _afterBacktick(caret));
    }
    final isTyped = data.length == 1 || length > 0;
    if (_typedBreak.hasMatch(data) || isTyped && _enter.hasMatch(data)) {
      final caret = index + data.length;
      scheduleMicrotask(() => _afterTyping(caret, isTyped: isTyped));
    }
    return !isRewrite;
  }

  /// After Enter and a deletion Quill goes on in the styles of the text before
  /// the caret, whatever the toolbar shows.
  void _keepStyles(int index, int length, String data) {
    final isEnter = _enter.hasMatch(data) && !_isToTheEnd(index, length);
    if (!isEnter && data.isNotEmpty) return;
    final styles = _controller.keptStyles;
    final toggled = _controller.toggledStyle;
    // Quill would format the line break too.
    if (isEnter) _controller.toggledStyle = const Style();
    scheduleMicrotask(() {
      if (!mounted || !_controller.selection.isCollapsed) return;
      if (isEnter || _controller.isOnEmptyLine) {
        _controller.keepStyles(styles);
      } else if (toggled.isNotEmpty) {
        _controller.forceToggledStyle(toggled);
      }
    });
  }

  bool _isToTheEnd(int index, int length) =>
      index + length == _controller.document.length;

  /// Keeps the line break every note ends with, which Quill can't take out,
  /// when a keyboard replaces text up to the end.
  void _replaceKeepingLastBreak(int index, int length, String data) {
    final text = data.endsWith('\n')
        ? data.substring(0, data.length - 1)
        : data;
    _controller.replaceText(
      index,
      length - 1,
      text,
      TextSelection.collapsed(offset: index + text.length),
    );
  }

  /// The keyboard's text and caret when the change is the keyboard's own,
  /// null for one the app or Quill makes, such as a paste.
  TextEditingValue? _keyboardChange(int index, int length, String data) {
    final value = switch (_editorKey.currentState) {
      final TextInputClient client => client.currentTextEditingValue,
      _ => null,
    };
    if (value == null) return null;
    final after = _controller.document.toPlainText().replaceRange(
      index,
      index + length,
      data,
    );
    // Without the last line break when the keyboard replaced that too.
    return value.text == after || '${value.text}\n' == after ? value : null;
  }

  /// Replaces only the words the keyboard corrected, so the others keep their
  /// formatting. False when it's no correction.
  bool _replaceChanged(int index, int length, String data) {
    final keyboard = _keyboardChange(index, length, data);
    if (keyboard == null) return false;
    final old = _controller.document.getPlainText(index, length);
    if (old == data) {
      _controller.updateSelection(keyboard.selection, ChangeSource.local);
      return true;
    }
    final corrections = findWordCorrections(old, data);
    if (corrections == null) return false;
    // From the end, so earlier offsets stay valid.
    for (final (order, word) in corrections.reversed.indexed) {
      final start = index + word.at;
      final isLast = order == corrections.length - 1;
      _apply(
        () => _controller.replaceText(
          start,
          word.length,
          word.corrected,
          isLast
              ? keyboard.selection
              : TextSelection.collapsed(offset: start + word.corrected.length),
          // The keyboard would get the half corrected text back.
          // ignore: experimental_member_use
          shouldNotifyListeners: isLast,
        ),
      );
    }
    return true;
  }

  /// The menu's Paste: an address goes in as a link, and text copied from a
  /// note or a web page keeps its formatting.
  Future<void> _pasteClipboard() async {
    final clip = await Clipboard.getData(Clipboard.kTextPlain);
    final html = await _clipboardHtml();
    final selection = _controller.selection;
    if (!mounted || !selection.isValid) return;
    final (start, end) = (selection.start, selection.end);
    final text = clip?.text ?? '';
    if (_pasteAddress(start, end - start, text)) return;
    _controller.ownUndoStep(() {
      // Anchor's own copy also has its pictures and drawings.
      final copied = _controller.copyOf(text);
      if (copied == null &&
          html != null &&
          _controller.pasteHtml(html, plainText: text)) {
        return true;
      }
      return _pasteWords(copied, text, start, end);
    });
  }

  Future<String?> _clipboardHtml() async {
    try {
      // ignore: experimental_member_use
      return await ClipboardServiceProvider.instance.getHtmlText();
    } on PlatformException {
      return null;
    } on MissingPluginException {
      return null;
    }
  }

  /// Apple's Paste and a keyboard's clipboard put text in as if typed. As
  /// with the menu's Paste, an address goes in as a link, and words copied
  /// from a note keep their formatting.
  bool _pasteTyped(int index, int length, String data) {
    final selection = _controller.selection;
    // Quill sends only what changed: over a selection, the start the pasted
    // text shares with it is left out.
    final isOverSelection =
        !selection.isCollapsed &&
        index >= selection.start &&
        index + length == selection.end;
    final start = isOverSelection ? selection.start : index;
    final end = index + length;
    final text = isOverSelection
        ? _controller.document.getPlainText(start, index - start) + data
        : data;
    final copied =
        EditorTextMenu.copyOf(text) ??
        (_severalWords.hasMatch(text) ? _controller.copyOf(text) : null);
    // A text shortcut puts its address in place of a word that isn't selected.
    final isPaste = length == 0 || isOverSelection;
    if (isPaste && _pasteAddress(start, end - start, text)) return true;
    if (copied == null && !_addsLines(start, end, text)) return false;
    return _controller.ownUndoStep(() => _pasteWords(copied, text, start, end));
  }

  /// A keyboard that corrects several lines replaces whole lines.
  bool _addsLines(int start, int end, String text) =>
      _lines.hasMatch(text) &&
      !_controller.document.getPlainText(start, end - start).contains('\n');

  bool _pasteWords(CopiedNoteText? copied, String text, int start, int end) =>
      copied == null
      ? _controller.pasteText(text, start, end)
      : _controller.pasteCopied(copied, start, end, plainText: text);

  bool _pasteAddress(int start, int length, String text) {
    var isLinked = false;
    _apply(() => isLinked = _controller.pasteAddress(start, length, text));
    return isLinked;
  }

  bool _isBackspaceAtLineStart(int index) {
    final selection = _controller.selection;
    return !_isApplying &&
        widget.canEdit &&
        selection.end == index + 1 &&
        (selection.isCollapsed || selection.start == index) &&
        _controller.document.getPlainText(index, 1) == '\n';
  }

  bool _enterAboveFolded(int index) {
    final didEnter = _controller.ownStepFromCaret(
      () => _controller.enterAboveFolded(index),
    );
    if (didEnter) {
      _controller.ownUndoStep(() => _controller.linkTypedAddress(index));
    }
    return didEnter;
  }

  bool _stepOutBelowChecked(int index) =>
      widget.sortChecklistItems &&
      _controller.ownStepFromCaret(
        () => _controller.stepOutBelowChecked(index),
      );

  /// Runs once Quill has moved the caret past what was typed.
  void _afterTyping(int caret, {required bool isTyped}) {
    if (!mounted) return;
    final selection = _controller.selection;
    if (!selection.isCollapsed || selection.baseOffset != caret) return;
    var end = caret - 1;
    if (isTyped) {
      _controller.endLastStepWith(origin: end, () {
        final change = _controller.openItemAfterEnter(
          caret,
          isSorted: widget.sortChecklistItems,
        );
        if (change == null) return false;
        end = change.transformPosition(end, force: false);
        return true;
      });
    }
    final styles = _controller.keptStyles;
    if (_controller.ownUndoStep(_controller.applyMarkdownShortcut)) {
      _controller.keepStyles(styles);
      Haptics.selection();
    } else if (isTyped) {
      _controller.ownUndoStep(() => _controller.linkTypedAddress(end));
    }
  }

  void _afterBacktick(int caret) {
    if (!mounted) return;
    final selection = _controller.selection;
    if (!selection.isCollapsed || selection.baseOffset != caret) return;
    if (_controller.ownUndoStep(_controller.applyInlineCodeShortcut)) {
      Haptics.selection();
    }
  }

  void _apply(VoidCallback edit) {
    _isApplying = true;
    try {
      edit();
    } finally {
      _isApplying = false;
    }
  }

  Document _parseDocument(String? content) {
    final ops = decodeNoteOps(content);
    if (ops.isEmpty) return Document();
    try {
      return Document.fromJson(ops);
    } catch (_) {
      return Document();
    }
  }

  String getContent() =>
      jsonEncode({'ops': _controller.document.toDelta().toJson()});

  bool matchesContent(String? content) =>
      _parseDocument(content).toDelta() == _controller.document.toDelta();

  String getPlainText() => _controller.document.toPlainText().trim();

  bool get isEmpty => _controller.document.toPlainText().trim().isEmpty;

  bool get isBlank => _isBlank;

  bool get hasFocus => widget.focusNode.hasFocus;

  /// The text after a typed "/"; null when there is no slash to answer.
  ValueListenable<String?> get slashQuery => _slashQuery;

  TextSelection get selection => _controller.selection;

  bool get hasSelection => !_controller.selection.isCollapsed;

  /// Puts the caret back at [selection], as far as the text still reaches.
  void focusAt(TextSelection selection) {
    if (!widget.canEdit) return;
    final end = _controller.document.length - 1;
    _controller.updateSelection(
      TextSelection(
        baseOffset: selection.baseOffset.clamp(0, end),
        extentOffset: selection.extentOffset.clamp(0, end),
      ),
      ChangeSource.local,
    );
    widget.focusNode.requestFocus();
  }

  TextRange get selectedWords {
    final text = textIn(selection);
    final start = selection.start + text.length - text.trimLeft().length;
    return TextRange(start: start, end: start + text.trim().length);
  }

  EditorLink? get selectedLink {
    final editor = _renderEditor;
    final words = selectedWords;
    if (editor == null || words.isCollapsed) return null;
    return _controller.linkAt(words.start, editor);
  }

  String textIn(TextRange range) => range.isCollapsed
      ? ''
      : _controller.document.toPlainText().substring(range.start, range.end);

  void focusStart() {
    widget.focusNode.requestFocus();
    _controller.updateSelection(
      const TextSelection.collapsed(offset: 0),
      ChangeSource.local,
    );
    _showCaret();
  }

  /// Stops before checked items folded at the end.
  void focusEnd() {
    widget.focusNode.requestFocus();
    _controller.updateSelection(
      TextSelection.collapsed(
        offset: _nearestVisibleOffset(_controller.document.length - 1),
      ),
      ChangeSource.local,
    );
    _showCaret();
  }

  int _nearestVisibleOffset(int offset) {
    for (final range in _lists.folded.reversed) {
      if (range.start > 0 && offset >= range.start && offset <= range.end) {
        offset = range.start - 1;
      }
    }
    return offset;
  }

  /// In global coordinates; null until the caret's line is laid out.
  Rect? caretRect() => _caretRectAt(_controller.selection.extent);

  Rect? _caretRectAt(TextPosition caret) => _geometry.caretAt(caret);

  double get scrollSpace {
    final scroll = widget.scrollController;
    if (!scroll.hasClients || !scroll.position.hasContentDimensions) return 0;
    return math.max(0, scroll.position.maxScrollExtent - scroll.offset);
  }

  /// Scrolls the caret's line above [y] on the screen. Runs frame by frame:
  /// Quill's own scroll to the caret cuts an animateTo short.
  void keepCaretAbove(double y) {
    final caret = caretRect();
    final scroll = widget.scrollController;
    if (caret == null || !scroll.hasClients) return;
    final position = scroll.position;
    final overlap = caret.bottom - y;
    if (overlap < 0.5) return;
    final target = math.min(
      position.pixels + overlap,
      position.maxScrollExtent,
    );
    final isRunning = _caretScroll.isAnimating;
    if (isRunning && (target - _caretScrollTarget).abs() < 0.5) return;
    final velocity = isRunning ? _caretScroll.velocity : 0.0;
    _caretScrollTarget = target;
    _caretScroll.value = position.pixels;
    _caretScroll.springTo(target, spring: Spring.keyboard, velocity: velocity);
  }

  void _followCaretScroll() {
    final scroll = widget.scrollController;
    if (!scroll.hasClients ||
        scroll.position.userScrollDirection != ScrollDirection.idle) {
      _caretScroll.stop();
      return;
    }
    scroll.position.jumpTo(_caretScroll.value);
  }

  /// Without focus, adds a new line of [kind] at the end.
  void applyLineKind(LineKind kind) {
    if (hasFocus) {
      _controller.setLineKind(kind);
    } else {
      widget.focusNode.requestFocus();
      _apply(() => _controller.appendLine(kind));
    }
  }

  void applyLineStyle(LineKind kind) => _controller.setLineKind(kind);

  void startLineAtTop(LineKind kind) {
    widget.focusNode.requestFocus();
    _controller.startLineAtTop(kind);
  }

  /// Text read from one of the note's pictures, as plain lines at its end;
  /// one undo step.
  void appendText(String text) {
    if (!widget.canEdit || text.trim().isEmpty) return;
    _controller.ownUndoStep(() {
      _controller.appendPlainLines(text);
      return true;
    });
  }

  /// Where the caret is, for something to go in there later (a picture
  /// being taken); the end of the text when there is no caret.
  int get caretOffset {
    final selection = _controller.selection;
    final end = _controller.document.length - 1;
    return selection.isValid ? selection.start.clamp(0, end) : end;
  }

  /// Puts [embeds] at [offset] (the caret when null), each on a line of its
  /// own: the line there is split, keeping its style on the part before.
  /// One undo step; the caret goes after them.
  void insertBlockEmbeds(List<BlockEmbed> embeds, {int? offset}) {
    if (!widget.canEdit || embeds.isEmpty) return;
    final end = _controller.document.length - 1;
    final at = (offset ?? caretOffset).clamp(0, end);
    final line = _controller.document.queryChild(at);
    final lineStyle = line.node is Line
        ? (line.node! as Line).style.toJson()
        : null;
    final splits = line.offset > 0;
    final change = Delta()..retain(at);
    if (splits) change.insert('\n', lineStyle);
    for (final embed in embeds) {
      change
        ..insert(embed.toJson())
        ..insert('\n');
    }
    final inserted = (splits ? 1 : 0) + embeds.length * 2;
    final after = TextSelection.collapsed(offset: at + inserted);
    _controller.ownUndoStep(() {
      _apply(
        () => _controller
          ..compose(change, after, ChangeSource.local)
          // compose keeps the caret where it was in the text.
          ..updateSelection(after, ChangeSource.local),
      );
      return true;
    });
  }

  /// The data of each embed of [type] in the text, in order.
  List<Object?> embedsOf(String type) => [
    for (final op in _controller.document.toDelta().toList())
      if (op.data case final Map<dynamic, dynamic> data
          when data.containsKey(type))
        data[type],
  ];

  void addFirstLine(String text) {
    widget.focusNode.requestFocus();
    _controller.ownUndoStep(() {
      _controller.addFirstLine(text);
      return true;
    });
  }

  void paintHighlight(String name) {
    if (hasSelection) _controller.setHighlight(name);
  }

  void clearHighlight() {
    if (hasSelection) _controller.setHighlight(null);
  }

  void clearFormatting() {
    if (hasSelection) _controller.clearInlineFormats();
  }

  void setLink(TextRange range, String text, String url) => _apply(() {
    if (range.isCollapsed) {
      _controller.insertLink(range.start, text, url);
    } else {
      _controller.replaceWithLink(
        range.start,
        range.end - range.start,
        text,
        url,
      );
    }
  });

  void removeLink(EditorLink link) =>
      _controller.removeLinkAt(link.start, link.length);

  ({int items, int checked}) get checklistCount {
    final lines = parseDocumentLines(_controller.document);
    return (
      items: lines.where((line) => line.isChecklist).length,
      checked: lines.where((line) => line.isChecked).length,
    );
  }

  /// Whether "Show checkboxes" would turn a written line into an item.
  bool get canShowCheckboxes =>
      hasLinesWithoutCheckboxes(parseDocumentLines(_controller.document));

  /// Whether every written line is a checklist item, for "Hide checkboxes".
  bool get isAllChecklist =>
      allLinesAreChecklist(parseDocumentLines(_controller.document));

  UndoableEdit? uncheckAll() => _editChecked(buildUncheckAllDelta);

  UndoableEdit? deleteChecked() => _editChecked(buildDeleteCheckedDelta);

  /// Sorts every checklist A to Z, checked items still last when they move
  /// to the bottom; the count is the items.
  UndoableEdit? sortByName() => _editLines(
    (lines) => buildSortByNameDelta(
      _controller.document,
      lines,
      checkedLast: widget.sortChecklistItems,
    ),
    (line) => line.isChecklist,
  );

  /// Makes every written line an unchecked item; the count is the lines
  /// that became one.
  UndoableEdit? showCheckboxes() => _editLines(
    buildShowCheckboxesDelta,
    (line) =>
        line.length > 1 &&
        !line.isChecklist &&
        lineKindOf(line.newlineAttributes) != LineKind.code,
  );

  /// Turns every item back into a plain line; the count is the items.
  UndoableEdit? hideCheckboxes() =>
      _editLines(buildHideCheckboxesDelta, (line) => line.isChecklist);

  UndoableEdit? _editChecked(Delta? Function(List<ParsedLine> lines) build) =>
      _editLines(build, (line) => line.isChecked);

  /// Applies [build]'s change as one undo step; [counts] picks the lines
  /// the change is about, for the edit's count.
  UndoableEdit? _editLines(
    Delta? Function(List<ParsedLine> lines) build,
    bool Function(ParsedLine line) counts, {
    TextSelection? selection,
  }) {
    final lines = parseDocumentLines(_controller.document);
    final change = build(lines);
    if (change == null) return null;
    _sorter.cancelAll();
    final edit = UndoableEdit._(
      this,
      lines.where(counts).length,
      change,
      _controller.document.toDelta(),
    );
    _controller.ownUndoStep(() {
      if (selection == null) {
        _composeWithoutFocus(change);
      } else {
        _composeMove(change, selection);
      }
      return true;
    });
    edit._steps = _controller.document.history.stack.undo.length;
    return _undoable = edit;
  }

  void _followUndoable(DocChange change) {
    final edit = _undoable;
    if (edit == null) return;
    if (!edit._hasSeenOwnChange) {
      edit._hasSeenOwnChange = change.change == edit._change;
    } else if (_controller.document.history.stack.undo.length < edit._steps) {
      _undoable = null;
    } else {
      edit._since = edit._since.compose(change.change);
    }
  }

  bool _undo(UndoableEdit edit) {
    if (!mounted || _undoable != edit) return false;
    _undoable = null;
    final history = _controller.document.history;
    final inverse = edit._inverse;
    if (edit._since.isNotEmpty || history.stack.undo.length != edit._steps) {
      _controller.ownUndoStep(() {
        _composeWithoutFocus(inverse);
        return true;
      });
      return true;
    }
    history.ignoreChange = true;
    _composeWithoutFocus(inverse);
    history
      ..ignoreChange = false
      ..lastRecorded = 0;
    history.stack.undo.removeLast();
    history.stack.redo.add(edit._change);
    return true;
  }

  void clearSlash({bool withSpace = false}) {
    final slash = _slashQuery.value;
    if (slash == null) return;
    final end = _controller.selection.baseOffset;
    var start = end - slash.length - 1;
    if (start < 0) return;
    if (withSpace && _isSpareSpace(start - 1, end)) start--;
    _controller.replaceText(
      start,
      end - start,
      '',
      TextSelection.collapsed(offset: start),
    );
    _slashQuery.value = null;
  }

  void closeSlash() {
    _typedSlashOffset = null;
    _checkSlash();
  }

  bool _isSpareSpace(int index, int end) {
    final document = _controller.document;
    return index > 0 &&
        document.queryChild(index).offset > 0 &&
        document.getPlainText(index, 1) == ' ' &&
        const {' ', '\n'}.contains(document.getPlainText(end, 1));
  }

  void _checkSlash() {
    final slashOffset = _typedSlashOffset;
    final query = slashOffset != null && widget.focusNode.hasFocus
        ? slashQueryAt(
            _controller,
            slashOffset: slashOffset,
            l10n: context.l10n,
          )
        : null;
    if (query == null) _typedSlashOffset = null;
    _slashQuery.value = query;
  }

  KeyEventResult? _onKeyPressed(KeyEvent event, Node? node) {
    final selection = _controller.selection;
    if (event is! KeyDownEvent ||
        event.logicalKey != LogicalKeyboardKey.backspace ||
        !widget.canEdit ||
        !selection.isCollapsed) {
      return null;
    }
    if (_controller.handleBackspaceAtLineStart(selection.baseOffset)) {
      return KeyEventResult.handled;
    }
    final onBackspaceAtStart = widget.onBackspaceAtStart;
    if (onBackspaceAtStart == null || selection.baseOffset != 0) return null;
    String? text;
    _editWithoutFocus(
      () => _controller.ownUndoStep(
        () => (text = _controller.removeFirstLine()) != null,
      ),
    );
    if (text == null) return null;
    onBackspaceAtStart(text!);
    return KeyEventResult.handled;
  }

  SlashHint _slashHintOf(TextStyle style) {
    final textScaler = MediaQuery.textScalerOf(context);
    final current = _slashHint;
    if (current != null &&
        current.focusNode == widget.focusNode &&
        current.style == style &&
        current.textScaler == textScaler &&
        current.hint == context.l10n.editorSlashHint) {
      return current;
    }
    if (current != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) => current.dispose());
    }
    return _slashHint = SlashHint(
      controller: _controller,
      focusNode: widget.focusNode,
      editor: () => _renderEditor,
      stack: () => _overlayBox,
      style: style,
      textScaler: textScaler,
      hint: context.l10n.editorSlashHint,
    );
  }

  Widget? _buildLeading(Node node, LeadingConfig config) {
    if (node is! Line) return null;
    return buildListMarker(
      context,
      node,
      config,
      cache: _markers,
      role: _lists[node],
      palette: widget.palette,
      canEdit: widget.canEdit,
      drag: _drag,
      onToggle: _toggleCheckbox,
      wasJustChecked: _justCheckedTimers.containsKey,
      onFold: _toggleFold,
      onAddItem: _addItemAbove,
      isDragged: _isDragged(node),
    );
  }

  bool _isDragged(Line line) {
    final dragged = _drag.dragged.value;
    if (dragged == null) return false;
    final offset = line.documentOffset;
    return offset >= dragged.start && offset <= dragged.end;
  }

  /// Checked lines, the bundled fonts for `font`, and ink that reads on a
  /// custom highlight. Quill lays these over its own styles.
  TextStyle _customStyle(Attribute attribute) {
    final value = attribute.value;
    if (attribute.key == Attribute.font.key) {
      final family = TextFont.of(value)?.family;
      return family == null ? const TextStyle() : TextStyle(fontFamily: family);
    }
    if (attribute.key == highlightKey && isCustomHighlight(value)) {
      final ink = customHighlightInk(
        widget.palette.highlightFill(value as String),
        context.anchor.appText,
      );
      return TextStyle(color: ink);
    }
    return checkedLineStyle(attribute, widget.palette.muted);
  }

  InlineSpan _buildSpan(
    BuildContext context,
    Node node,
    int nodeOffset,
    String text,
    TextStyle? style,
    GestureRecognizer? recognizer,
  ) {
    final line = node.parent;
    if (line is Line && isFoldedLine(line)) {
      return TextSpan(text: text, style: foldedTextStyle);
    }
    // A run's own color wins over the ink a custom highlight gives it.
    final attributes = node.style.attributes;
    if (attributes.containsKey(highlightKey)) {
      if (textColorOf(attributes[Attribute.color.key]?.value)
          case final color?) {
        style = (style ?? const TextStyle()).copyWith(color: color);
      }
    }
    if (line is Line && isMediumLink(node, line)) {
      style = style?.copyWith(fontWeight: FontWeight.w500);
    }
    if (line is Line && _isDragged(line)) style = _draggedStyle(line, style);
    return defaultSpanBuilder(
      context,
      node,
      nodeOffset,
      text,
      style,
      recognizer,
    );
  }

  TextStyle _draggedStyle(Line line, TextStyle? style) {
    final isChecked =
        line.style.attributes[Attribute.list.key]?.value == 'checked';
    final ink = isChecked ? widget.palette.muted : context.anchor.appText;
    final color = style?.color ?? ink;
    return (style ?? const TextStyle()).copyWith(
      color: draggedColor(color),
      decorationColor: draggedColor(
        style?.decorationColor ??
            (isChecked ? ink.withValues(alpha: 0.55) : color),
      ),
    );
  }

  void _toggleCheckbox(Line line, bool checked) {
    Haptics.selection();
    if (checked) {
      _justCheckedTimers[line]?.cancel();
      _justCheckedTimers[line] = Timer(
        AnchorTokens.motionDurationTick,
        () => _justCheckedTimers.remove(line),
      );
    }
    final label = line.toPlainText().trimRight();
    // Ticked and moved to its place in one step, so it goes at once and one
    // Undo brings it back.
    final toggle = _sorter.toggleNow(
      line.documentOffset + line.length - 1,
      checked: checked,
      selection: _controller.selection,
    );
    final edit = _editLines(
      (_) => toggle.change,
      (line) => false,
      selection: toggle.selection,
    );
    if (!checked || edit == null) return;
    // Where the item went is known once the new lines are laid out.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || _isInSight(toggle.lineStart)) return;
      widget.onItemChecked?.call(edit, label);
    });
  }

  /// Whether the line starting at [lineStart] shows on the screen.
  bool _isInSight(int lineStart) {
    if (_lists.isFolded(lineStart)) return false;
    final rect = _caretRectAt(TextPosition(offset: lineStart));
    if (rect == null) return false;
    final area = _visibleArea();
    return rect.top >= area.top && rect.bottom <= area.bottom;
  }

  bool _onEditorTapUp(
    TapUpDetails details,
    TextPosition Function(Offset offset) getPosition,
  ) {
    final position = getPosition(details.globalPosition);
    // True ends the tap here: Quill won't move the caret or raise the keyboard.
    if (_showLinkAt(position.offset)) {
      _caretHandle.hide();
      return !_isEditing;
    }
    if (widget.canEdit) {
      // Quill moves the caret to the tap once this returns.
      scheduleMicrotask(_showCaret);
    } else {
      widget.onReadOnlyTap?.call();
    }
    return false;
  }

  /// Call after a tap in the text. Unfolds the item the caret is in.
  void _showCaret() {
    if (!mounted || !widget.canEdit) return;
    if (_overlapsFoldedLines(_controller.selection)) _unfoldSoon();
    if (!context.isCupertino) _caretHandle.show();
  }

  void _toggleTextMenu() {
    final editor = _editorKey.currentState;
    if (editor == null || editor.showToolbar()) return;
    _hideTextMenu();
  }

  void _hideTextMenu() => _editorKey.currentState?.hideToolbar(false);

  bool _onLongPressStart(
    LongPressStartDetails details,
    TextPosition Function(Offset offset) getPosition,
  ) {
    final isEditing = widget.canEdit && hasFocus;
    // Quill opens the text menu only with the focus.
    if (!hasFocus) widget.focusNode.requestFocus();
    return _longPress.start(details, getPosition, isEditing: isEditing);
  }

  /// Where the note shows, in global coordinates.
  Rect _visibleArea() {
    final area = widget.visibleArea?.call();
    if (area != null) return area;
    final scroll = widget.scrollController;
    final box = scroll.hasClients
        ? scroll.position.context.notificationContext?.findRenderObject()
        : null;
    if (box is! RenderBox || !box.hasSize) return Rect.largest;
    return box.localToGlobal(Offset.zero) & box.size;
  }

  /// A tap in the margin beside a line puts the caret at that side of it;
  /// below the words or beside folded checked items, where focusEnd goes.
  void tapBeside(Offset globalPosition) {
    final editor = _renderEditor;
    if (editor == null || !editor.attached || !editor.hasSize) return;
    if (!widget.canEdit) return widget.onReadOnlyTap?.call();
    final local = editor.globalToLocal(globalPosition);
    if (local.dy >= editor.size.height) return focusEnd();
    final besideLine = Offset(
      local.dx < 0 ? 0 : editor.size.width - 1,
      math.max(0, local.dy),
    );
    final position = editor.getPositionForOffset(
      editor.localToGlobal(besideLine),
    );
    if (_toggleCheckboxBeside(position.offset, local)) return;
    final offset = _nearestVisibleOffset(position.offset);
    _editorKey.currentState?.hideToolbar();
    _controller.updateSelection(
      offset == position.offset
          ? TextSelection.fromPosition(position)
          : TextSelection.collapsed(offset: offset),
      ChangeSource.local,
    );
    _editorKey.currentState?.requestKeyboard();
    _showCaret();
  }

  /// False when there is no checkbox next to [place], a point beside the
  /// editor's text.
  bool _toggleCheckboxBeside(int offset, Offset place) {
    final editor = _renderEditor!;
    final line = _controller.document.queryChild(offset).node;
    if (line is! Line || isFoldedLine(line)) return false;
    final attributes = line.style.attributes;
    final kind = attributes[Attribute.list.key]?.value;
    final isChecked = kind == Attribute.checked.value;
    if (attributes.containsKey(Attribute.indent.key) ||
        !isChecked && kind != Attribute.unchecked.value) {
      return false;
    }
    final isBoxOnRight =
        lineDirectionOf(line, Directionality.of(context)) == TextDirection.rtl;
    if (isBoxOnRight ? place.dx < editor.size.width : place.dx >= 0) {
      return false;
    }
    final firstRow = editor.getLocalRectForCaret(
      TextPosition(offset: line.documentOffset),
    );
    if ((place.dy - firstRow.center.dy).abs() > firstRow.height) return false;
    _toggleCheckbox(line, !isChecked);
    return true;
  }

  /// With this recognizer, Quill neither shows its link menu nor opens links.
  GestureRecognizer? _buildLinkRecognizer(Attribute attribute, Leaf leaf) {
    if (attribute.key != Attribute.link.key || attribute.value == null) {
      return null;
    }
    return LongPressGestureRecognizer()
      ..onLongPress = () => _showLinkAt(leaf.documentOffset);
  }

  bool _showLinkAt(int offset) {
    final editor = _renderEditor;
    final onLinkTap = widget.onLinkTap;
    if (editor == null || onLinkTap == null) return false;
    final link = _controller.linkAt(offset, editor);
    if (link == null) return false;
    Haptics.selection();
    onLinkTap(link);
    return true;
  }

  @override
  Widget build(BuildContext context) {
    final palette = widget.palette;
    final spacing = NoteBlockSpacing(context.noteTypography);
    final styles = noteEditorStyles(
      context,
      muted: palette.muted,
      surface: palette.surface,
      border: palette.border,
      spacing: spacing,
    );
    final editor = Stack(
      key: _stackKey,
      clipBehavior: Clip.none,
      children: [
        Positioned.fill(
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: widget.canEdit ? focusEnd : widget.onReadOnlyTap,
          ),
        ),
        Positioned.fill(
          child: IgnorePointer(
            child: RepaintBoundary(
              child: CustomPaint(
                painter: HighlightUnderlay(
                  repaint: _paintTick,
                  controller: _controller,
                  editor: () => _renderEditor,
                  stack: () => _overlayBox,
                  colors: palette.highlightFill,
                  isDragged: _isDragged,
                  typography: context.noteTypography,
                  textScaler: MediaQuery.textScalerOf(context),
                  searchTerm: () => _search,
                ),
              ),
            ),
          ),
        ),
        if (widget.collabPeers case final peers?)
          Positioned.fill(
            child: IgnorePointer(
              child: RepaintBoundary(
                child: CustomPaint(
                  foregroundPainter: RemoteCursorsPainter(
                    repaint: Listenable.merge([
                      _paintTick,
                      peers,
                      _recentPeers,
                      _controller,
                    ]),
                    peers: peers,
                    recent: _recentPeers,
                    controller: _controller,
                    editor: () => _renderEditor,
                    stack: () => _overlayBox,
                    textDirection: Directionality.of(context),
                  ),
                ),
              ),
            ),
          ),
        if (widget.hasSlashHint && widget.canEdit && _isBlank)
          Positioned.fill(
            child: IgnorePointer(
              child: RepaintBoundary(
                child: CustomPaint(
                  painter: _slashHintOf(
                    styles.paragraph!.style.copyWith(color: palette.muted),
                  ),
                ),
              ),
            ),
          ),
        CollapsedBlockSpacing(
          spacing: spacing,
          editor: () => _renderEditor,
          changes: _controller,
          child: LineDirections(
            editor: () => _renderEditor,
            changes: _controller,
            child: QuillEditor.basic(
              key: ObjectKey(_editorKey),
              controller: _controller,
              focusNode: widget.focusNode,
              scrollController: widget.scrollController,
              config: QuillEditorConfig(
                contentInsertionConfiguration:
                    widget.onImageInserted == null || !widget.canEdit
                    ? null
                    : ContentInsertionConfiguration(
                        allowedMimeTypes: insertableImageTypes,
                        onContentInserted: _onContentInserted,
                      ),
                contextMenuBuilder: (context, editor) => EditorTextMenu(
                  editor: editor,
                  visibleArea: _visibleArea,
                  onClosedByIos: _menuReopener.closedByIos,
                  onPastePicture: _pastePictureAction,
                ),
                placeholder: widget.canEdit && !_isEditing && _isBlank
                    ? context.l10n.editorPlaceholder
                    : null,
                padding: EdgeInsets.zero,
                autoFocus: false,
                expands: false,
                scrollable: false,
                scrollBottomInset: math.max(
                  0,
                  widget.bottomInset - _caretMargin,
                ),
                showCursor: widget.canEdit,
                enableInteractiveSelection: true,
                customStyles: styles,
                customStyleBuilder: (attribute) => _customStyle(attribute),
                textSpanBuilder: _buildSpan,
                // ignore: experimental_member_use
                customLeadingBlockBuilder: _buildLeading,
                // ignore: experimental_member_use
                onKeyPressed: _onKeyPressed,
                editorKey: _editorKey,
                onTapUp: _onEditorTapUp,
                onSingleLongTapStart: _onLongPressStart,
                onSingleLongTapMoveUpdate: _longPress.move,
                onSingleLongTapEnd: _longPress.end,
                customRecognizerBuilder: _buildLinkRecognizer,
                textSelectionControls: _hiddenControls,
                embedBuilders: widget.embedBuilders,
                unknownEmbedBuilder: _UnknownEmbedBuilder(widget.palette),
              ),
            ),
          ),
        ),
        Positioned.fill(
          child: IgnorePointer(child: ChecklistDragOverlay(drag: _drag)),
        ),
        _buildHandleAnchor(_caretHandle.link, () => _caretHandle.tip),
        for (final edge in SelectionEdge.values)
          _buildHandleAnchor(
            _selectionHandles.linkOf(edge),
            () => _selectionHandles.tipOf(edge),
          ),
      ],
    );
    return EditorHandles(
      caret: _caretHandle,
      selection: _selectionHandles,
      child: OverlayPortal(
        controller: _ghost,
        overlayChildBuilder: (context) => ChecklistDragGhost(drag: _drag),
        child: Listener(
          // Quill reports no end for a long press that iOS takes away.
          onPointerCancel: (_) => _caretHandle.endDrag(),
          child: editor,
        ),
      ),
    );
  }

  Widget _buildHandleAnchor(LayerLink link, Offset? Function() tip) =>
      Positioned.fill(
        child: IgnorePointer(
          child: TextHandleAnchor(link: link, tip: tip, repaint: _handleMoves),
        ),
      );
}

/// An embed this app can't draw (from a newer version) stays in the text,
/// shown as a box, so editing the note doesn't lose it.
class _UnknownEmbedBuilder extends EmbedBuilder {
  const _UnknownEmbedBuilder(this.palette);

  final EditorPalette palette;

  @override
  String get key => '';

  @override
  bool get expanded => true;

  @override
  Widget build(BuildContext context, EmbedContext embedContext) {
    return Container(
      height: AnchorTokens.sizeControlMedium,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: palette.surface.withValues(alpha: 0.6),
        borderRadius: context.appStyle.corners(AnchorTokens.radiusTile),
        border: Border.all(color: palette.border),
      ),
      child: Icon(
        LucideIcons.box,
        size: AnchorTokens.sizeIconSmall,
        color: palette.muted,
      ),
    );
  }
}

/// An edit made from outside the text, for a snackbar's Undo.
class UndoableEdit {
  UndoableEdit._(this._editor, this.count, this._change, this._before);

  final RichTextEditorState _editor;

  final int count;

  final Delta _change;
  final Delta _before;
  late final int _steps;
  Delta _since = Delta();
  bool _hasSeenOwnChange = false;
  Delta? _closedAs;

  Delta get _inverse {
    final after = _before.compose(_change);
    final text = _textOf(_before);
    final hasTypedInEmptiedNote =
        _textOf(after) == '\n' &&
        text != '\n' &&
        _textOf(after.compose(_since)) != '\n';
    if (hasTypedInEmptiedNote) {
      final item = after.toList().last.attributes ?? const {};
      final restore = Delta()..insert('\n', item.isEmpty ? null : item);
      _before.slice(0, text.length - 1).toList().forEach(restore.push);
      restore.retain(1, {
        for (final key in item.keys) key: null,
        ...?_before.toList().last.attributes,
      });
      return _transformLines(_since, restore);
    }
    return _transformLines(_since, _change.invert(_before));
  }

  /// False once the note is closed or the edit was undone in the text.
  bool undo() => _editor._undo(this);

  /// Null when the note changed after it was closed.
  String? undoneContent(String? content) {
    final closedAs = _closedAs;
    if (closedAs == null) return null;
    try {
      final saved = Document.fromJson(decodeNoteOps(content)).toDelta();
      if (saved != closedAs) return null;
    } catch (_) {
      return null;
    }
    return jsonEncode({'ops': closedAs.compose(_inverse).toJson()});
  }
}

String _textOf(Delta document) => [
  for (final op in document.toList())
    if (op.data case final String text) text else '\ufffc',
].join();

/// Moves each insert of [change] past [since]; one starting with a line
/// break goes after what was typed at its place.
Delta _transformLines(Delta since, Delta change) {
  var result = Delta();
  var position = 0;
  final ops = change.toList();
  for (var i = 0; i < ops.length;) {
    final op = ops[i];
    if (op.isRetain && op.isPlain) {
      position += op.length!;
      i++;
      continue;
    }
    final part = Delta();
    if (position > 0) part.retain(position);
    var isTypedFirst = false;
    if (op.isInsert) {
      isTypedFirst = op.data is String && (op.data! as String).startsWith('\n');
      for (; i < ops.length && ops[i].isInsert; i++) {
        part.push(ops[i]);
        position += ops[i].length!;
      }
    } else {
      part.push(op);
      if (op.isRetain) position += op.length!;
      i++;
    }
    result = result.compose(since.transform(part, isTypedFirst));
    since = part.transform(since, !isTypedFirst);
  }
  return result;
}

final _severalWords = RegExp(r'\S\s+\S|\n');

final _lines = RegExp(r'\n[^]');

final _typedBreak = RegExp(r'^\S*[ \u00a0\n]$');

/// Enter, with the words the keyboard corrects at it.
final _enter = RegExp(r'^[^\n]*\n$');

bool _isBlankNote(Document document) {
  for (final node in document.root.children) {
    if (node is! Line || lineKindOfLine(node) != LineKind.text) return false;
    for (final leaf in node.children) {
      if (leaf is! QuillText || leaf.value.trim().isNotEmpty) return false;
    }
  }
  return true;
}

/// The picture type [bytes] start like; PNG when unsure.
String imageMimeType(Uint8List bytes) {
  bool starts(List<int> magic) =>
      bytes.length >= magic.length &&
      Iterable.generate(magic.length).every((i) => bytes[i] == magic[i]);
  if (starts([0xFF, 0xD8, 0xFF])) return 'image/jpeg';
  if (starts([0x47, 0x49, 0x46, 0x38])) return 'image/gif';
  if (starts([0x52, 0x49, 0x46, 0x46]) &&
      bytes.length >= 12 &&
      String.fromCharCodes(bytes.sublist(8, 12)) == 'WEBP') {
    return 'image/webp';
  }
  return 'image/png';
}
