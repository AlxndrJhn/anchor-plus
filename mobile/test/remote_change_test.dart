import 'dart:math';

import 'package:anchor/features/notes/presentation/editor/remote_change.dart';
import 'package:dart_quill_delta/dart_quill_delta.dart';
import 'package:flutter_quill/flutter_quill.dart';
import 'package:flutter_test/flutter_test.dart';

const _open = {'list': 'unchecked'};
const _checked = {'list': 'checked'};

Delta _list(List<(String, Map<String, dynamic>?)> lines) {
  final delta = Delta();
  for (final (text, attributes) in lines) {
    if (text.isNotEmpty) delta.insert(text);
    delta.insert('\n', attributes);
  }
  return delta;
}

/// What Quill makes of [change], which checks its lines against its delta.
Delta _applied(Delta before, Delta change) {
  final document = Document.fromDelta(before);
  final fitted = keepingLastBreak(before, change);
  if (fitted.isNotEmpty) document.compose(fitted, ChangeSource.remote);
  expect(document.root.toDelta(), document.toDelta());
  return document.toDelta();
}

void main() {
  test('an item added after the last line break becomes the last line', () {
    final before = _list([('Kimchi', _open), ('Cord', _checked)]);
    final change = Delta()
      ..retain(12)
      ..insert('Rice')
      ..insert('\n', _open);
    expect(
      _applied(before, change),
      _list([('Kimchi', _open), ('Cord', _checked), ('Rice', _open)]),
    );
  });

  test('a deleted last item goes with its line break', () {
    final before = _list([('Kimchi', _open), ('Cord', _checked)]);
    final change = Delta()
      ..retain(7)
      ..delete(5);
    expect(_applied(before, change), _list([('Kimchi', _open)]));
  });

  test('a change before the last line break is left as it is', () {
    final before = _list([('Kimchi', _open), ('Cord', _open)]);
    final change = Delta()
      ..retain(11)
      ..insert('s')
      ..retain(1, _checked);
    expect(keepingLastBreak(before, change), same(change));
  });

  test('any change from one note to another gives the same text', () {
    final random = Random(272);
    Delta note() => _list([
      for (var i = 0; i <= random.nextInt(5); i++)
        (
          const ['', 'a', 'Cord', 'a b'][random.nextInt(4)],
          const [
            null,
            _open,
            _checked,
            {'header': 2},
          ][random.nextInt(4)],
        ),
    ]);
    for (var i = 0; i < 2000; i++) {
      final before = note();
      final after = note();
      final change = before.diff(after);
      expect(_applied(before, change), after, reason: '$before\n$change');
    }
  });
}
