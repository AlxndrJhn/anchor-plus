// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'pdf_page_provider.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// A picture of a PDF's first page, as a PNG file kept between runs; null
/// while the PDF isn't here (offline) or when it can't be drawn.
///
/// Drawn once per attachment and kept in the app's cache folder.

@ProviderFor(pdfFirstPage)
final pdfFirstPageProvider = PdfFirstPageFamily._();

/// A picture of a PDF's first page, as a PNG file kept between runs; null
/// while the PDF isn't here (offline) or when it can't be drawn.
///
/// Drawn once per attachment and kept in the app's cache folder.

final class PdfFirstPageProvider
    extends $FunctionalProvider<AsyncValue<String?>, String?, FutureOr<String?>>
    with $FutureModifier<String?>, $FutureProvider<String?> {
  /// A picture of a PDF's first page, as a PNG file kept between runs; null
  /// while the PDF isn't here (offline) or when it can't be drawn.
  ///
  /// Drawn once per attachment and kept in the app's cache folder.
  PdfFirstPageProvider._({
    required PdfFirstPageFamily super.from,
    required AttachmentFileKey super.argument,
  }) : super(
         retry: _noRetry,
         name: r'pdfFirstPageProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$pdfFirstPageHash();

  @override
  String toString() {
    return r'pdfFirstPageProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $FutureProviderElement<String?> $createElement($ProviderPointer pointer) =>
      $FutureProviderElement(pointer);

  @override
  FutureOr<String?> create(Ref ref) {
    final argument = this.argument as AttachmentFileKey;
    return pdfFirstPage(ref, argument);
  }

  @override
  bool operator ==(Object other) {
    return other is PdfFirstPageProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$pdfFirstPageHash() => r'e16937a17e988a53a06e7aabc2dbedcd625d3fe3';

/// A picture of a PDF's first page, as a PNG file kept between runs; null
/// while the PDF isn't here (offline) or when it can't be drawn.
///
/// Drawn once per attachment and kept in the app's cache folder.

final class PdfFirstPageFamily extends $Family
    with $FunctionalFamilyOverride<FutureOr<String?>, AttachmentFileKey> {
  PdfFirstPageFamily._()
    : super(
        retry: _noRetry,
        name: r'pdfFirstPageProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  /// A picture of a PDF's first page, as a PNG file kept between runs; null
  /// while the PDF isn't here (offline) or when it can't be drawn.
  ///
  /// Drawn once per attachment and kept in the app's cache folder.

  PdfFirstPageProvider call(AttachmentFileKey key) =>
      PdfFirstPageProvider._(argument: key, from: this);

  @override
  String toString() => r'pdfFirstPageProvider';
}
