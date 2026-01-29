import 'dart:developer';

import 'package:doc_scanner_app/features/file_history/controller/file_history_ctrl.dart';
import 'package:doc_scanner_app/features/file_history/view/local/doc_action_sheet.dart';
import 'package:doc_scanner_app/features/file_history/view/scanned_doc_view.dart';
import 'package:doc_scanner_app/main.dart';
import 'package:doc_scanner_app/main.export.dart';
import 'package:flutter/material.dart';
import 'package:simplest_document_scanner/simplest_document_scanner.dart';
import 'package:stupid_simple_sheet/stupid_simple_sheet.dart';

class FileHistoryView extends HookConsumerWidget {
  const FileHistoryView({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final searchCtrl = useTextEditingController();

    final documents = ref.watch(documentCtrlProvider);
    final docCtrl = useMemoized(() => ref.read(documentCtrlProvider.notifier));
    final de = useMemoized(() => DeBouncer());

    return Scaffold(
      appBar: AppBar(
        title: const Text('File History'),
        actions: [
          FilledButton.icon(
            onPressed: () async {
              await _beginDocumentScanning(context);
            },
            icon: const Icon(Icons.camera_alt_rounded),
            label: const Text('Start Scanning'),
          ),
          const Gap(8),
        ],
      ),
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.all(12),
              child: Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: searchCtrl,
                      decoration: InputDecoration(
                        isDense: true,
                        hintText: 'Search',
                        enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                        focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                        suffixIcon: IconButton(
                          onPressed: () {
                            if (searchCtrl.text.isNotEmpty) {
                              docCtrl.reload();
                              searchCtrl.clear();
                            }
                          },
                          icon: const Icon(Icons.close_rounded),
                        ),
                      ),
                      onChanged: (v) => de.run(() => docCtrl.search(v)),
                    ),
                  ),
                ],
              ),
            ),

            if (documents.isEmpty)
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.symmetric(horizontal: 12).copyWith(top: 150),
                  children: [
                    Text('No scans yet!', style: context.text.titleLarge, textAlign: .center),
                    const Gap(16),

                    const Text(
                      'Use the camera button to try different combinations of '
                      'JPEG/PDF outputs and platform-specific options.',
                      textAlign: .center,
                    ),
                  ],
                ),
              )
            else
              Expanded(
                child: Refresher(
                  onRefresh: () async => docCtrl.reload(),
                  child: ListView.separated(
                    itemCount: documents.length,
                    separatorBuilder: (_, _) => const Gap(12),
                    padding: const EdgeInsets.symmetric(horizontal: 12).copyWith(bottom: 24),
                    itemBuilder: (BuildContext context, int index) {
                      final doc = documents[index];
                      return GestureDetector(
                        onTap: () {
                          Navigator.of(context).push(
                            StupidSimpleSheetRoute(
                              originateAboveBottomViewInset: true,
                              child: DocActionSheet(doc: doc),
                            ),
                          );
                        },
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(12),
                            color: context.colors.surfaceContainerHigh,
                          ),
                          child: Row(
                            spacing: 12,
                            children: [
                              const Icon(Icons.file_copy_outlined, size: 18),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(doc.name, style: context.text.titleSmall),
                                    Text('Size: ${doc.size.formatBytes()}', style: context.text.labelMedium?.op(.6)),
                                  ],
                                ),
                              ),
                              if (doc.isFavorite) Icon(Icons.star_rounded, color: context.colors.primary),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Future<void> _beginDocumentScanning(BuildContext context) async {
    try {
      const options = DocumentScannerOptions(maxPages: 8, returnPdf: true);
      final document = await SimplestDocumentScanner.scanDocuments(options: options);
      if (document == null) {
        showSM('Document scanning was cancelled');
        return;
      }
      if (document.pages.isEmpty && !document.hasPdf) {
        showSM('No content was captured');
        return;
      }
      if (context.mounted && document.pdfBytes != null) {
        await context.nPush(ScannedDocView(pages: document.pages, pdfBytes: document.pdfBytes!));
      }
    } on DocumentScanException catch (error, s) {
      showSM(error.message);
      log(error.message, error: error, stackTrace: s);
    } catch (error, s) {
      showSM('Scan Failed');
      log('Scan Failed', error: error, stackTrace: s);
    }
  }
}
