// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'file_history_ctrl.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(DocumentCtrl)
const documentCtrlProvider = DocumentCtrlProvider._();

final class DocumentCtrlProvider
    extends $NotifierProvider<DocumentCtrl, List<DocumentFile>> {
  const DocumentCtrlProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'documentCtrlProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$documentCtrlHash();

  @$internal
  @override
  DocumentCtrl create() => DocumentCtrl();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(List<DocumentFile> value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<List<DocumentFile>>(value),
    );
  }
}

String _$documentCtrlHash() => r'f26eddd3eb84b27783ffad6827d79d50805d9da2';

abstract class _$DocumentCtrl extends $Notifier<List<DocumentFile>> {
  List<DocumentFile> build();
  @$mustCallSuper
  @override
  void runBuild() {
    final created = build();
    final ref = this.ref as $Ref<List<DocumentFile>, List<DocumentFile>>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<List<DocumentFile>, List<DocumentFile>>,
              List<DocumentFile>,
              Object?,
              Object?
            >;
    element.handleValue(ref, created);
  }
}
