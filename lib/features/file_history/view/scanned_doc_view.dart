import 'dart:typed_data';

import 'package:doc_scanner_app/features/file_history/controller/file_history_ctrl.dart';
import 'package:doc_scanner_app/main.dart';
import 'package:doc_scanner_app/main.export.dart';
import 'package:flutter/material.dart';
import 'package:simplest_document_scanner/simplest_document_scanner.dart';
import 'package:stupid_simple_sheet/stupid_simple_sheet.dart';

class ScannedDocView extends HookConsumerWidget {
  const ScannedDocView({super.key, required this.pages, required this.pdfBytes});

  final List<ScannedPage> pages;
  final Uint8List pdfBytes;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final docCtrl = useMemoized(() => ref.read(documentCtrlProvider.notifier));

    final loading = useState(false);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Scanned Document'),
        actions: [
          FilledButton.icon(
            onPressed: () async {
              if (loading.value) return;
              await Navigator.of(context).push(
                StupidSimpleSheetRoute(
                  originateAboveBottomViewInset: true,
                  child: DocSaveSheet(
                    pdfBytes: pdfBytes,
                    onSave: (name) async {
                      try {
                        loading.value = true;
                        final isOk = await docCtrl.savePdf(pdfBytes, name);
                        loading.value = false;

                        if (isOk && context.mounted) context.nPop();
                      } catch (_) {
                        loading.value = false;
                        showSM('Something went wrong');
                      }
                    },
                  ),
                ),
              );
            },
            label: const Text('Save PDF'),
            icon: loading.value
                ? SizedBox.square(
                    dimension: 20,
                    child: CircularProgressIndicator(strokeWidth: 2, color: context.colors.onPrimary),
                  )
                : const Icon(Icons.save_alt_rounded),
          ),
          const Gap(8),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(12),
        physics: const AlwaysScrollableScrollPhysics(),
        child: Column(
          children: [
            for (final page in pages)
              Card(
                margin: const EdgeInsets.symmetric(vertical: 8),
                clipBehavior: Clip.antiAlias,
                child: Padding(
                  padding: const EdgeInsets.all(8.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text('Page ${page.index + 1}', style: context.text.titleMedium),
                      Text('Size: ${page.bytes.length.formatBytes()}', style: context.text.labelMedium?.op(.6)),
                      const Gap(12),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(12),
                        child: Image.memory(page.bytes, fit: BoxFit.cover),
                      ),
                    ],
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class DocSaveSheet extends HookConsumerWidget {
  const DocSaveSheet({super.key, required this.pdfBytes, required this.onSave});

  final Uint8List pdfBytes;
  final Function(String? name) onSave;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final txtCtrl = useTextEditingController();

    return Card(
      margin: const EdgeInsets.all(8),
      shape: RoundedSuperellipseBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('Save As PDF', style: context.text.bodyLarge?.semiBold),

            const Gap(18),

            TextField(
              controller: txtCtrl,
              decoration: InputDecoration(
                isDense: true,
                hintText: 'File Name',
                helper: Row(
                  spacing: 4,
                  children: [
                    Icon(Icons.info_outline_rounded, size: 14, color: context.colors.outline),
                    Expanded(
                      child: Text(
                        'If empty, name will be generated automatically',
                        style: context.text.labelMedium?.op(.5),
                      ),
                    ),
                  ],
                ),

                enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
              ),
            ),

            const Gap(18),
            SizedBox(
              width: context.width,
              child: FilledButton.icon(
                style: FilledButton.styleFrom(shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12))),
                onPressed: () async {
                  final name = txtCtrl.text.trim();

                  onSave(name.isEmpty ? null : name);
                  if (context.mounted) context.nPop();
                },
                icon: const Icon(Icons.save_rounded),
                label: const Text('Save'),
              ),
            ),

            const Gap(12),
          ],
        ),
      ),
    );
  }
}
