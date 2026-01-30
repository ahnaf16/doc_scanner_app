import 'dart:io';
import 'dart:typed_data';

import 'package:doc_scanner_app/main.export.dart';
import 'package:doc_scanner_app/models/document_file.dart';
import 'package:fpdart/fpdart.dart';
import 'package:hive_ce/hive_ce.dart';
import 'package:hive_ce_flutter/adapters.dart';
import 'package:path/path.dart' as path;
import 'package:path_provider/path_provider.dart';

class DocumentRepo {
  DocumentRepo(this.box);

  final Box<DocumentFile> box;

  List<DocumentFile> getAll() {
    final list = box.values.toList();
    list.sort((a, b) {
      if (a.isFavorite != b.isFavorite) return b.isFavorite ? 1 : -1;

      return b.createdAt.compareTo(a.createdAt);
    });
    return list;
  }

  Future<void> save(DocumentFile doc) async {
    if (!box.containsKey(doc.id)) {
      await box.put(doc.id, doc);
    }
  }

  Future<void> delete(DocumentFile doc) async {
    await box.delete(doc.id);
  }

  Future<void> toggleFavorite(DocumentFile doc) async {
    final updated = doc.copyWith(isFavorite: !doc.isFavorite);
    await box.put(doc.id, updated);
  }

  bool fileExists(DocumentFile doc) {
    return File(doc.path).existsSync();
  }

  FutureReport<File> savePDFFromBytes(Uint8List bytes, String? name) async {
    try {
      final directory = await getApplicationDocumentsDirectory();
      final fileName = name ?? 'scan_${DateTime.now().formatDate('yyyyMMdd_HHmmss')}';
      final filePath = path.join(directory.path, '$fileName.pdf');
      final file = File(filePath);
      await file.writeAsBytes(bytes);
      return right(file);
    } catch (e, s) {
      return failure('Failed to save PDF', e: e, s: s);
    }
  }

  FutureReport<File> exportPDF(DocumentFile doc) async {
    try {
      const exportDirPath = '/storage/emulated/0/Download/DocScanner';
      final dir = Directory(exportDirPath);
      if (!await dir.exists()) await dir.create(recursive: true);

      final sourceFile = File(doc.path);

      final targetFile = await sourceFile.copy('$exportDirPath/${doc.name}');
      return right(targetFile);
    } catch (e, s) {
      return failure('Failed to save PDF', e: e, s: s);
    }
  }

  FutureReport<Unit> deleteFile(String path) async {
    try {
      final file = File(path);
      if (await file.exists()) await file.delete();
      return right(unit);
    } catch (e, s) {
      return failure('Failed to delete PDF', e: e, s: s);
    }
  }
}
