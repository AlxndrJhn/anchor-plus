/// The checklists of a note whose checked items are folded away, by their
/// place among its checklists.
class FoldedChecklists {
  const FoldedChecklists(this._places);

  /// Every checklist of the note.
  const FoldedChecklists.all() : _places = null;

  static const none = FoldedChecklists({});

  final Set<int>? _places;

  bool contains(int checklist) => _places?.contains(checklist) ?? true;

  bool get isEmpty => _places?.isEmpty ?? false;

  /// Whether this says of [folds], one per checklist, what they say, and
  /// nothing of any checklist past them.
  bool describes(List<bool> folds) {
    for (var i = 0; i < folds.length; i++) {
      if (contains(i) != folds[i]) return false;
    }
    return _places?.every((place) => place < folds.length) ?? true;
  }

  /// "id" alone, as it was saved when a note folded as a whole, is every list.
  static MapEntry<String, FoldedChecklists> parse(String saved) {
    final at = saved.lastIndexOf('#');
    if (at < 0) return MapEntry(saved, const FoldedChecklists.all());
    return MapEntry(
      saved.substring(0, at),
      FoldedChecklists({
        for (final place in saved.substring(at + 1).split(','))
          ?int.tryParse(place),
      }),
    );
  }

  String save(String noteId) {
    final places = _places;
    return places == null ? noteId : '$noteId#${places.join(',')}';
  }

  @override
  bool operator ==(Object other) =>
      other is FoldedChecklists && other.save('') == save('');

  @override
  int get hashCode => save('').hashCode;

  @override
  String toString() => 'FoldedChecklists(${_places ?? 'all'})';
}
