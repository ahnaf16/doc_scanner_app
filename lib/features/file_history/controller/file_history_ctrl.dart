import 'dart:developer';
import 'dart:io';
import 'dart:typed_data';

import 'package:doc_scanner_app/features/file_history/repository/file_history_repo.dart';
import 'package:doc_scanner_app/main.dart';
import 'package:doc_scanner_app/main.export.dart';
import 'package:doc_scanner_app/models/document_file.dart';
import 'package:path/path.dart' as path;
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'file_history_ctrl.g.dart';

@riverpod
class DocumentCtrl extends _$DocumentCtrl {
  final _repo = locate<DocumentRepo>();

  @override
  List<DocumentFile> build() {
    return _repo.getAll();
  }

  void reload() {
    state = build();
  }

  Future<bool> savePdf(Uint8List bytes, String? name) async {
    final file = await _repo.savePDFFromBytes(bytes, name);

    return await file.fold(
      (l) async {
        showSM(l.msg);
        return false;
      },
      (r) async {
        await addFromFile(r);
        showSM('Scanned images have been saved as a PDF');
        return true;
      },
    );
  }

  Future<bool> exportPDF(DocumentFile doc) async {
    final file = await _repo.exportPDF(doc);

    return await file.fold(
      (l) async {
        showSM(l.msg);
        return false;
      },
      (r) async {
        showSM('PDF has been exported to ${r.path}');
        return true;
      },
    );
  }

  Future<void> addFromFile(File file) async {
    final stat = await file.stat();

    final doc = DocumentFile(
      id: file.path.hashCode.toString(),
      name: path.basename(file.path),
      path: file.path,
      size: stat.size,
      createdAt: stat.modified,
      type: file.path.split('.').last,
    );
    inspect(doc);
    await _repo.save(doc);
    ref.invalidateSelf();
  }

  Future<void> delete(DocumentFile doc, {bool deleteFile = true}) async {
    if (deleteFile) {
      final res = await _repo.deleteFile(doc.path);
      res.fold((l) => showSM(l.msg), (r) {});
      if (res.isLeft()) return;
    }
    await _repo.delete(doc);
    ref.invalidateSelf();
  }

  Future<void> toggleFavorite(DocumentFile doc) async {
    await _repo.toggleFavorite(doc);
    ref.invalidateSelf();
  }

  void search(String query) {
    query = query.trim().low;

    if (query.isEmpty) {
      state = _repo.getAll();
      return;
    }

    state = state.where((d) => d.name.low.contains(query)).toList();
  }
}
