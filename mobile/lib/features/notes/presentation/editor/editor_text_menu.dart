import 'package:dart_quill_delta/dart_quill_delta.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:flutter_quill/flutter_quill.dart';
// Reads pictures from the clipboard; flutter_quill exports it for this.
// ignore: experimental_member_use
import 'package:flutter_quill/internal.dart' show ClipboardServiceProvider;
// Quill doesn't export its lines' render object.
// ignore: implementation_imports
import 'package:flutter_quill/src/editor/widgets/box.dart'
    show RenderEditableBox;
import 'package:material_ui/material_ui.dart';

import '../../../../core/text_menu/android_text_menu.dart';
import '../../../../core/text_menu/ios_text_menu.dart';
import '../../../../l10n/l10n.dart';

/// The note editor's text menu: Android's floating menu or Apple's edit menu
/// with what they offer in a text field, or Flutter's drawing of it. "Paste
/// picture" joins it once the clipboard turns out to hold a picture.
class EditorTextMenu extends StatefulWidget {
  const EditorTextMenu({
    super.key,
    required this.editor,
    required this.visibleArea,
    this.onClosedByIos,
    this.onPastePicture,
  });

  final QuillRawEditorState editor;

  /// In global coordinates. No menu while the selection is outside it.
  final Rect Function() visibleArea;

  /// Called when iOS closes Apple's menu itself, such as at a touch elsewhere.
  final VoidCallback? onClosedByIos;

  /// Puts in the clipboard's picture. Null leaves "Paste picture" out.
  final ValueChanged<Uint8List>? onPastePicture;

  static List<ProcessTextAction> _processTextActions = const [];
  static bool _isLiveTextAvailable = false;

  /// The words Apple's Copy or Cut last put on the clipboard, with the
  /// formatting it leaves out.
  static ({String text, Delta formatting})? _copied;

  /// Loads what the phone adds to the menu: other apps' text actions on
  /// Android, Scan Text on iOS.
  static Future<void> prepare() async {
    if (AndroidTextMenu.isSupported) {
      _processTextActions = await DefaultProcessTextService()
          .queryTextActions();
    } else if (!kIsWeb && defaultTargetPlatform == TargetPlatform.iOS) {
      try {
        _isLiveTextAvailable = await LiveText.isLiveTextInputAvailable();
      } on MissingPluginException {
        _isLiveTextAvailable = false;
      } on PlatformException {
        _isLiveTextAvailable = false;
      }
    }
  }

  /// The formatting of [text] when Apple's Paste puts in words copied from a
  /// note, null otherwise.
  static Delta? copiedFormatting(String text) {
    final copied = _copied;
    if (copied == null || copied.text != text || !IOSTextMenu.holdsLastCopy) {
      return null;
    }
    return copied.formatting;
  }

  @visibleForTesting
  static void resetForTesting() {
    _processTextActions = const [];
    _isLiveTextAvailable = false;
    _copied = null;
  }

  @visibleForTesting
  static set processTextActionsForTesting(List<ProcessTextAction> actions) =>
      _processTextActions = actions;

  @visibleForTesting
  static set isLiveTextAvailableForTesting(bool isAvailable) =>
      _isLiveTextAvailable = isAvailable;

  @override
  State<EditorTextMenu> createState() => _EditorTextMenuState();
}

class _EditorTextMenuState extends State<EditorTextMenu> {
  static final _objectReplacement = String.fromCharCode(
    Embed.kObjectReplacementInt,
  );

  final _processText = DefaultProcessTextService();
  ValueListenable<bool>? _isScrolling;

  /// The clipboard's picture, once asking for it (which takes a moment) has
  /// found one.
  Uint8List? _picture;

  /// What the menu last showed, kept while the text is laid out again.
  Widget _shown = const SizedBox.shrink();
  bool _isWaitingForLayout = false;

  QuillRawEditorState get _editor => widget.editor;

  @override
  void initState() {
    super.initState();
    _listenToScrolling();
    if (widget.onPastePicture != null) _readPicture();
  }

  Future<void> _readPicture() async {
    try {
      // ignore: experimental_member_use
      final bytes = await ClipboardServiceProvider.instance.getImageFile();
      if (mounted && bytes != null && bytes.isNotEmpty) {
        setState(() => _picture = bytes);
      }
    } catch (_) {
      // No picture, or no way to read one here.
    }
  }

  void _pastePicture() {
    final picture = _picture;
    final onPaste = widget.onPastePicture;
    if (picture == null || onPaste == null) return;
    onPaste(picture);
  }

  bool get _canPastePicture =>
      _picture != null && widget.onPastePicture != null;

  @override
  void didUpdateWidget(covariant EditorTextMenu oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.editor != widget.editor) _listenToScrolling();
  }

  @override
  void dispose() {
    _isScrolling?.removeListener(_onScrolling);
    super.dispose();
  }

  /// The menu hides while the note scrolls and comes back where the selection
  /// ends up.
  void _listenToScrolling() {
    _isScrolling?.removeListener(_onScrolling);
    _isScrolling = _editor.context
        .findAncestorStateOfType<ScrollableState>()
        ?.position
        .isScrollingNotifier;
    _isScrolling?.addListener(_onScrolling);
  }

  void _onScrolling() {
    if (mounted) setState(() {});
  }

  Rect _anchorOf(TextSelection selection) {
    final renderEditor = _editor.renderEditor;
    return TextSelectionToolbarAnchors.getSelectionRect(
      renderEditor,
      renderEditor.preferredLineHeight(TextPosition(offset: selection.start)),
      renderEditor.preferredLineHeight(TextPosition(offset: selection.end)),
      renderEditor.getEndpointsForSelection(selection),
    );
  }

  /// Whether the line at [offset] is laid out. One that just changed, such as
  /// a checklist item ticked with the menu open, isn't until the frame ends,
  /// and Quill throws when asked where it is.
  bool _isLaidOut(int offset) {
    Node? node = _editor.controller.document.root;
    RenderObject box = _editor.renderEditor;
    var rest = offset;
    while (true) {
      final child = switch (node) {
        final Root root => root.queryChild(rest, false),
        final Block block => block.queryChild(rest, false),
        _ => null,
      };
      if (child == null) return true;
      RenderEditableBox? found;
      box.visitChildren((other) {
        if (other is RenderEditableBox && other.container == child.node) {
          found = other;
        }
      });
      final next = found;
      if (next == null || !next.hasSize) return false;
      node = child.node;
      rest = child.offset;
      box = next;
    }
  }

  void _rebuildAfterLayout() {
    if (_isWaitingForLayout) return;
    _isWaitingForLayout = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _isWaitingForLayout = false;
      if (mounted) setState(() {});
    });
  }

  @override
  Widget build(BuildContext context) {
    final value = _editor.textEditingValue;
    final selection = value.selection;
    if (!selection.isValid) return _shown = const SizedBox.shrink();
    if (!_isLaidOut(selection.start) || !_isLaidOut(selection.end)) {
      _rebuildAfterLayout();
      return _shown;
    }
    return _shown = _buildMenu(context, value);
  }

  Widget _buildMenu(BuildContext context, TextEditingValue value) {
    final selection = value.selection;
    final selected = selection.textInside(value.text);
    final hasText =
        !selection.isCollapsed &&
        selected.replaceAll(_objectReplacement, '').trim().isNotEmpty;
    final anchor = _anchorOf(selection);
    final isHidden =
        (_isScrolling?.value ?? false) ||
        !widget.visibleArea().overlaps(anchor);

    if (SystemContextMenu.isSupported(context) && _editor.hasConnection) {
      // Read now, as Cut has removed the words by the time the menu closes.
      final shown = isHidden || !hasText
          ? null
          : (
              text: selected,
              formatting: _editor.controller.document.toDelta().slice(
                selection.start,
                selection.end,
              ),
            );
      return IOSTextMenu(
        anchor: anchor,
        items: isHidden ? const [] : _appleItems(value, hasText: hasText),
        onSystemHide: () {
          widget.onClosedByIos?.call();
          _editor.hideToolbar(false);
        },
        onCopied: shown == null ? null : () => EditorTextMenu._copied = shown,
      );
    }
    if (isHidden) return const SizedBox.shrink();
    final items = _buttonItems(selection, selected, hasText: hasText);
    if (AndroidTextMenu.isSupported) {
      return AndroidTextMenu(
        anchor: anchor,
        buttonItems: items,
        field: AndroidTextMenuField(
          identity: _editor,
          readValue: () => _editor.textEditingValue,
          onSmartSelection: (selection) =>
              _editor.controller.updateSelection(selection, ChangeSource.local),
        ),
        onSystemHide: _onAndroidHide,
      );
    }
    return TextFieldTapRegion(
      child: AdaptiveTextSelectionToolbar.buttonItems(
        buttonItems: items,
        anchors: _editor.contextMenuAnchors,
      ),
    );
  }

  List<IOSSystemContextMenuItem> _appleItems(
    TextEditingValue value, {
    required bool hasText,
  }) {
    final selection = value.selection;
    return [
      if (!selection.isCollapsed) const IOSSystemContextMenuItemCut(),
      if (!selection.isCollapsed) const IOSSystemContextMenuItemCopy(),
      const IOSSystemContextMenuItemPaste(),
      // The text always ends in a line break.
      if (selection.isCollapsed && value.text.length > 1)
        const IOSSystemContextMenuItemSelectAll(),
      if (hasText) const IOSSystemContextMenuItemLookUp(),
      if (hasText) const IOSSystemContextMenuItemSearchWeb(),
      if (hasText) const IOSSystemContextMenuItemShare(),
      if (selection.isCollapsed && EditorTextMenu._isLiveTextAvailable)
        const IOSSystemContextMenuItemLiveText(),
      if (_canPastePicture)
        IOSSystemContextMenuItemCustom(
          title: context.l10n.editorPastePicture,
          onPressed: _pastePicture,
        ),
    ];
  }

  /// Quill's own items without Cut and Copy at a bare caret, then what a
  /// text field on this platform adds.
  List<ContextMenuButtonItem> _buttonItems(
    TextSelection selection,
    String selected, {
    required bool hasText,
  }) {
    final isApple = defaultTargetPlatform == TargetPlatform.iOS;
    return [
      for (final item in _editor.contextMenuButtonItems)
        if (_keeps(item, selection, isApple: isApple)) item,
      if (_canPastePicture)
        ContextMenuButtonItem(
          label: context.l10n.editorPastePicture,
          onPressed: _pastePicture,
        ),
      if (hasText && isApple)
        ContextMenuButtonItem(
          kind: ContextMenuButtonKind.lookUp,
          onPressed: () {
            _editor.hideToolbar(false);
            _editor.lookUpSelection(SelectionChangedCause.toolbar);
          },
        ),
      if (hasText && isApple)
        ContextMenuButtonItem(
          kind: ContextMenuButtonKind.searchWeb,
          onPressed: () {
            _editor.hideToolbar(false);
            _editor.searchWebForSelection(SelectionChangedCause.toolbar);
          },
        ),
      if (hasText)
        ContextMenuButtonItem(
          kind: ContextMenuButtonKind.share,
          onPressed: () {
            _editor.hideToolbar(false);
            _editor.shareSelection(SelectionChangedCause.toolbar);
          },
        ),
      if (hasText && AndroidTextMenu.isSupported)
        for (final action in EditorTextMenu._processTextActions)
          ContextMenuButtonItem(
            label: action.label,
            onPressed: () => _processSelection(action, selection, selected),
          ),
    ];
  }

  bool _keeps(
    ContextMenuButtonItem item,
    TextSelection selection, {
    required bool isApple,
  }) {
    final kind = item.kind;
    if (selection.isCollapsed &&
        (kind == ContextMenuButtonKind.cut ||
            kind == ContextMenuButtonKind.copy)) {
      return false;
    }
    return !(isApple &&
        !selection.isCollapsed &&
        kind == ContextMenuButtonKind.selectAll);
  }

  /// Another app works on the selection and may send back new text for it.
  Future<void> _processSelection(
    ProcessTextAction action,
    TextSelection selection,
    String selected,
  ) async {
    final controller = _editor.controller;
    final isReadOnly = controller.readOnly;
    final result = await _processText.processTextAction(
      action.id,
      selected,
      isReadOnly,
    );
    if (!_editor.mounted) return;
    if (result != null &&
        !isReadOnly &&
        controller.selection == selection &&
        controller.document.length > selection.end) {
      controller.replaceText(
        selection.start,
        selection.end - selection.start,
        result,
        TextSelection.collapsed(offset: selection.start + result.length),
      );
    }
    _editor.hideToolbar();
  }

  /// Back also drops the selection.
  void _onAndroidHide({required bool isBack}) {
    if (!isBack) {
      _editor.hideToolbar(false);
      return;
    }
    final offset = _editor.textEditingValue.selection.extentOffset;
    _editor.controller.updateSelection(
      TextSelection.collapsed(offset: offset),
      ChangeSource.local,
    );
    _editor.hideToolbar();
  }
}

/// Opens Apple's menu again once the touch that closed it is up and the note
/// has stopped: after a scroll that kept the selection, or a handle drag that
/// changed it. iOS closes the menu at any touch outside it.
class EditorMenuReopener {
  EditorMenuReopener({
    required this.isScrolling,
    required this.selection,
    required this.open,
  }) {
    GestureBinding.instance.pointerRouter.addGlobalRoute(_onPointer);
  }

  final ValueGetter<ValueListenable<bool>?> isScrolling;
  final ValueGetter<TextSelection> selection;
  final VoidCallback open;

  var _touches = 0;
  TextSelection? _closed;
  ValueListenable<bool>? _scrolling;
  var _hasScrolled = false;

  void dispose() {
    GestureBinding.instance.pointerRouter.removeGlobalRoute(_onPointer);
    _forget();
  }

  /// For [EditorTextMenu.onClosedByIos].
  void closedByIos() {
    _forget();
    if (_touches == 0) return;
    _closed = selection();
    _scrolling = isScrolling()?..addListener(_onScrolling);
  }

  void _onPointer(PointerEvent event) {
    if (event is PointerDownEvent) {
      _touches++;
    } else if (event is PointerUpEvent || event is PointerCancelEvent) {
      if (_touches > 0) _touches--;
      _settle();
    }
  }

  void _onScrolling() {
    if (_scrolling?.value ?? false) {
      _hasScrolled = true;
    } else {
      _settle();
    }
  }

  void _settle() {
    final closed = _closed;
    if (closed == null || _touches > 0 || (_scrolling?.value ?? false)) return;
    final hasScrolled = _hasScrolled;
    _forget();
    final now = selection();
    // A tap that moves the caret leaves no range.
    final isHandleDrag = !now.isCollapsed && now != closed;
    if (isHandleDrag || (hasScrolled && now == closed)) open();
  }

  void _forget() {
    _scrolling?.removeListener(_onScrolling);
    _scrolling = null;
    _closed = null;
    _hasScrolled = false;
  }
}
