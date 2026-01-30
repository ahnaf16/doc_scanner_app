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
          crossAxisAlignment: .start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: .start,
                    children: [
                      Text('Document Details', style: context.text.titleMedium),
                      Container(
                        height: 3,
                        width: 140,
                        margin: const EdgeInsets.only(bottom: 16),
                        decoration: BoxDecoration(
                          color: context.colors.primary.op5,
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                    ],
                  ),
                ),
                IconButton.filled(
                  onPressed: () {
                    docCtrl.toggleFavorite(doc);
                    context.nPop();
                  },
                  icon: Icon(doc.isFavorite ? Icons.star_rounded : Icons.star_border_rounded),
                ),
              ],
            ),
            _Tile(icon: Icons.label_outline_rounded, title: 'File Name', value: doc.name),
            const Gap(6),
            _Tile(icon: Icons.folder_outlined, title: 'File path', value: doc.path),
            const Gap(6),
            _Tile(icon: Icons.file_copy_outlined, title: 'File type', value: doc.type),
            const Gap(6),
            _Tile(icon: Icons.storage_rounded, title: 'File Size', value: doc.size.formatBytes()),
            const Gap(6),
            _Tile(
              icon: Icons.schedule_rounded,
              title: 'Created at',
              value: doc.createdAt.formatDate('dd-MM-yyyy hh:mm a'),
            ),

            const Gap(12),

            Row(
              spacing: 8,
              children: [
                Expanded(
                  child: FilledButton.icon(
                    style: FilledButton.styleFrom(
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                    onPressed: () {
                      context.nPop();
                      context.nPush(PdfViewerPage(doc: doc));
                    },
                    icon: const Icon(Icons.remove_red_eye_rounded),
                    label: const Text('View'),
                  ),
                ),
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
              ],
            ),

            const Gap(12),
          ],
        ),
      ),
    );
  }
}

class _Tile extends StatelessWidget {
  const _Tile({required this.icon, required this.title, required this.value});

  final IconData icon;
  final String title;
  final String value;
  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: .start,
      spacing: 8,
      children: [
        Icon(icon, size: 15),
        Expanded(
          child: Text.rich(
            TextSpan(
              text: '$title: ',
              children: [TextSpan(text: value, style: context.text.bodyMedium)],
            ),
            style: context.text.bodyMedium?.bold.textHeight(1),
          ),
        ),
      ],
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
