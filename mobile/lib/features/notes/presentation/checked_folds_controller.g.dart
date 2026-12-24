// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'checked_folds_controller.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(CheckedFolds)
final checkedFoldsProvider = CheckedFoldsProvider._();

final class CheckedFoldsProvider
    extends $NotifierProvider<CheckedFolds, Map<String, FoldedChecklists>> {
  CheckedFoldsProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'checkedFoldsProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$checkedFoldsHash();

  @$internal
  @override
  CheckedFolds create() => CheckedFolds();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(Map<String, FoldedChecklists> value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<Map<String, FoldedChecklists>>(
        value,
      ),
    );
  }
}

String _$checkedFoldsHash() => r'f75be80f0b962a288acb39c8a183e9c8592042b3';

abstract class _$CheckedFolds extends $Notifier<Map<String, FoldedChecklists>> {
  Map<String, FoldedChecklists> build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref =
        this.ref
            as $Ref<
              Map<String, FoldedChecklists>,
              Map<String, FoldedChecklists>
            >;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<
                Map<String, FoldedChecklists>,
                Map<String, FoldedChecklists>
              >,
              Map<String, FoldedChecklists>,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}
