import 'package:doc_scanner_app/_core/storage/hive_registrar.g.dart';
import 'package:doc_scanner_app/features/file_history/view/file_history_view.dart';
import 'package:doc_scanner_app/main.export.dart';
import 'package:flutter/material.dart';
import 'package:hive_ce_flutter/adapters.dart';

final smKey = GlobalKey<ScaffoldMessengerState>();

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Hive.initFlutter();
  Hive.registerAdapters();

  await initDependency();

  runApp(const ProviderScope(child: _APP()));
}

class _APP extends StatelessWidget {
  const _APP();

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      scaffoldMessengerKey: smKey,
      title: 'DOC SCANNER',
      theme: ThemeData(colorScheme: .fromSeed(seedColor: Colors.deepPurple)),
      home: const FileHistoryView(),
    );
  }
}

/// Show snackbar message
void showSM(String msg) {
  smKey.currentState?.showSnackBar(SnackBar(content: Text(msg)));
}
