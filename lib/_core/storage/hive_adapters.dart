import 'package:doc_scanner_app/models/document_file.dart';
import 'package:hive_ce/hive_ce.dart';

@GenerateAdapters([AdapterSpec<DocumentFile>()])
part 'hive_adapters.g.dart';
