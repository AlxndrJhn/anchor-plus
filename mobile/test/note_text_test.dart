import 'dart:convert';

import 'package:anchor/features/notes/domain/note_text.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  String content(List<Map<String, Object>> ops) => jsonEncode({'ops': ops});

  test('writes checklists, bullets and numbers as text', () {
    expect(
      noteToPlainText(
        'Trip',
        content([
          {'insert': 'Pack\nSocks'},
          {
            'insert': '\n',
            'attributes': {'list': 'checked'},
          },
          {'insert': 'Hat'},
          {
            'insert': '\n',
            'attributes': {'list': 'unchecked', 'indent': 1},
          },
          {'insert': 'One'},
          {
            'insert': '\n',
            'attributes': {'list': 'ordered'},
          },
          {'insert': 'Two'},
          {
            'insert': '\n',
            'attributes': {'list': 'ordered'},
          },
          {'insert': 'Dot'},
          {
            'insert': '\n',
            'attributes': {'list': 'bullet'},
          },
        ]),
      ),
      'Trip\n\nPack\n☑ Socks\n  ☐ Hat\n1. One\n2. Two\n• Dot',
    );
  });

  test('numbers items as the note does, across a quote and under each', () {
    List<Map<String, Object>> line(
      String text,
      Map<String, Object> attributes,
    ) => [
      {'insert': text},
      {'insert': '\n', 'attributes': attributes},
    ];
    final content = jsonEncode({
      'ops': [
        ...line('a', {'list': 'ordered'}),
        ...line('sub', {'list': 'ordered', 'indent': 1}),
        ...line('quote', {'blockquote': true}),
        ...line('b', {'list': 'ordered'}),
        ...line('sub', {'list': 'ordered', 'indent': 1}),
      ],
    });
    expect(
      noteToPlainText('', content),
      '1. a\n  1. sub\nquote\n2. b\n  1. sub',
    );
  });

  test('leaves out an empty title or body', () {
    expect(
      noteToPlainText(
        '',
        content([
          {'insert': 'Hi\n'},
        ]),
      ),
      'Hi',
    );
    expect(noteToPlainText('Only', null), 'Only');
  });
}
