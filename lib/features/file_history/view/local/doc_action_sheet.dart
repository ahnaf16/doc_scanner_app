import 'package:doc_scanner_app/features/file_history/controller/file_history_ctrl.dart';
import 'package:doc_scanner_app/features/file_history/view/pdf_viewer_page.dart';
import 'package:doc_scanner_app/main.export.dart';
import 'package:doc_scanner_app/models/document_file.dart';
import 'package:flutter/material.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:stupid_simple_sheet/stupid_simple_sheet.dart';

class DocActionSheet extends HookConsumerWidget {
  const DocActionSheet({super.key, required this.doc});

  final DocumentFile doc;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final docCtrl = useMemoized(() => ref.read(documentCtrlProvider.notifier));

    return Card(
      margin: const EdgeInsets.all(8),
      shape: RoundedSuperellipseBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('Document Actions', style: context.text.bodyLarge?.semiBold),
            Container(
              height: 3,
              width: 150,
              margin: const EdgeInsets.only(bottom: 16, top: 4),
              decoration: BoxDecoration(color: context.colors.primary.op5, borderRadius: BorderRadius.circular(10)),
            ),

            SizedBox(
              width: context.width,
              child: FilledButton.icon(
                style: FilledButton.styleFrom(
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  backgroundColor: context.colors.primary.op3,
                  foregroundColor: context.colors.primary,
                ),
                onPressed: () {
                  context.nPop();
                  context.nPush(PdfViewerPage(doc: doc));
                },
                icon: const Icon(Icons.remove_red_eye_rounded),
                label: const Text('View'),
              ),
            ),
            const Gap(4),
            Row(
              spacing: 8,
              children: [
                Expanded(
                  child: FilledButton.icon(
                    style: FilledButton.styleFrom(
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      backgroundColor: context.colors.primaryContainer,
                      foregroundColor: context.colors.primary,
                    ),
                    onPressed: () async {
                      if (!await Permission.manageExternalStorage.isGranted) {
                        await Permission.manageExternalStorage.request();
                        return;
                      }
                      await docCtrl.exportPDF(doc);
                      if (context.mounted) context.nPop();
                    },
                    icon: const Icon(Icons.upload_file_rounded),
                    label: const Text('Export'),
                  ),
                ),
                Expanded(
                  child: FilledButton.icon(
                    style: FilledButton.styleFrom(
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      backgroundColor: context.colors.tertiary.op2,
                      foregroundColor: context.colors.tertiary,
                    ),
                    onPressed: () {
                      docCtrl.toggleFavorite(doc);
                      context.nPop();
                    },
                    icon: const Icon(Icons.star_rounded),
                    label: const Text('Make Favorite'),
                  ),
                ),
              ],
            ),
            const Gap(4),
            SizedBox(
              width: context.width,
              child: FilledButton.icon(
                style: FilledButton.styleFrom(
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  backgroundColor: context.colors.error.op2,
                  foregroundColor: context.colors.error,
                ),
                onPressed: () {
                  Navigator.of(context).push(
                    StupidSimpleSheetRoute(
                      originateAboveBottomViewInset: true,
                      child: ActionConfirmSheet(
                        title: 'Delete Document?',
                        content: 'Are you sure you want to delete this document?',
                        cancelText: 'Delete',
                        confirmText: 'Cancel',
                        onCancel: () {
                          docCtrl.delete(doc);
                          context.nPop();
                        },
                      ),
                    ),
                  );
                },
                icon: const Icon(Icons.delete_rounded),
                label: const Text('Delete'),
              ),
            ),
            const Gap(12),
          ],
        ),
      ),
    );
  }
}

class ActionConfirmSheet extends HookConsumerWidget {
  const ActionConfirmSheet({
    super.key,
    required this.title,
    this.content,
    this.onConfirm,
    this.onCancel,
    this.confirmText,
    this.cancelText,
  });

  final String title;
  final String? content;
  final Function()? onConfirm;
  final Function()? onCancel;

  final String? confirmText;
  final String? cancelText;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Card(
      margin: const EdgeInsets.all(8),
      shape: RoundedSuperellipseBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(title, style: context.text.bodyLarge?.semiBold),
            if (content != null) ...[const Gap(8), Text(content!, style: context.text.labelMedium)],

            const Gap(18),

            SizedBox(
              width: context.width,
              child: FilledButton(
                style: FilledButton.styleFrom(
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  backgroundColor: context.colors.primary.op2,
                  foregroundColor: context.colors.primary,
                ),
                onPressed: () async {
                  await onConfirm?.call();
                  if (context.mounted) context.nPop();
                },
                child: Text(confirmText ?? 'Confirm'),
              ),
            ),
            const Gap(4),

            const Gap(4),
            SizedBox(
              width: context.width,
              child: FilledButton(
                style: FilledButton.styleFrom(
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  backgroundColor: context.colors.error.op2,
                  foregroundColor: context.colors.error,
                ),
                onPressed: () async {
                  await onCancel?.call();
                  if (context.mounted) context.nPop();
                },
                child: Text(cancelText ?? 'Cancel'),
              ),
            ),
            const Gap(12),
          ],
        ),
      ),
    );
  }
}
