import 'package:doc_scanner_app/features/file_history/repository/file_history_repo.dart';
import 'package:doc_scanner_app/models/document_file.dart';
import 'package:get_it/get_it.dart';
import 'package:hive_ce/hive_ce.dart';

final locate = GetIt.instance;

Future<void> initDependency() async {
  final box = await Hive.openBox<DocumentFile>('documents');

  locate.registerFactory(() => DocumentRepo(box));
}
