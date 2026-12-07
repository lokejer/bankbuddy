import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';

import '../core/api_client.dart';
import '../theme/app_colors.dart';
import '../theme/app_text.dart';
import 'primary_button.dart';

// resolves to the statement month the backend derived (e.g. "2026-01"), or null if dismissed
Future<String?> showAddStatementSheet(BuildContext context, {required ApiClient api}) {
  return showModalBottomSheet<String>(
    context: context,
    isScrollControlled: true,
    backgroundColor: AppColors.scrim.withAlpha(0),
    barrierColor: AppColors.scrim.withValues(alpha: 0.55),
    builder: (_) => _AddStatementSheet(api: api),
  );
}

class _AddStatementSheet extends StatefulWidget {
  const _AddStatementSheet({required this.api});

  final ApiClient api;

  @override
  State<_AddStatementSheet> createState() => _AddStatementSheetState();
}

class _AddStatementSheetState extends State<_AddStatementSheet> {
  PlatformFile? _pickedFile;
  bool _isLoading = false;
  String? _error;

  Future<void> _pickFile() async {
    final FilePickerResult? result;
    try {
      result = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['pdf'],
        withData: true,
      );
    } catch (_) {
      // some android file providers refuse to hand the file over (samsung blocks pdfs
      // saved by other apps when picked from the downloads view), so explain instead of failing silently
      if (mounted) {
        setState(() {
          _error = "Couldn't open that file. Try Browse, then the ☰ menu, then your phone's storage, then Download.";
        });
      }
      return;
    }
    final picked = result?.files.single;
    if (picked != null && mounted) {
      setState(() {
        _pickedFile = picked;
        _error = null;
      });
    }
  }

  Future<void> _upload() async {
    final file = _pickedFile;
    if (file == null || file.bytes == null) {
      setState(() => _error = 'Please select a PDF statement first.');
      return;
    }
    setState(() {
      _isLoading = true;
      _error = null;
    });
    try {
      final month = await widget.api.uploadStatement(bytes: file.bytes!, filename: file.name);
      if (mounted) Navigator.pop(context, month);
    } on ApiException catch (e) {
      // the sheet stays open and keeps the file so the user can retry or pick another
      if (mounted) setState(() => _error = e.message);
    } catch (_) {
      if (mounted) setState(() => _error = 'Upload failed. Please try again.');
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      padding: EdgeInsets.fromLTRB(24, 10, 24, 24 + MediaQuery.paddingOf(context).bottom),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Center(
            child: Container(
              width: 36,
              height: 5,
              decoration: BoxDecoration(color: AppColors.text3, borderRadius: BorderRadius.circular(3)),
            ),
          ),
          const SizedBox(height: 20),
          const Text('Add statement', style: AppText.title),
          const SizedBox(height: 4),
          const Text('UOB eStatement, PDF', style: AppText.caption),
          const SizedBox(height: 20),
          _FileTile(file: _pickedFile, onTap: _isLoading ? null : _pickFile),
          if (_error != null) ...[
            const SizedBox(height: 12),
            Text(_error!, style: AppText.caption.copyWith(color: AppColors.neg)),
          ],
          const SizedBox(height: 20),
          PrimaryButton(
            label: 'Upload',
            expand: true,
            busy: _isLoading,
            onPressed: _pickedFile == null ? null : _upload,
          ),
        ],
      ),
    );
  }
}

class _FileTile extends StatelessWidget {
  const _FileTile({required this.file, required this.onTap});

  final PlatformFile? file;
  final VoidCallback? onTap;

  static String _size(int bytes) {
    if (bytes >= 1024 * 1024) return '${(bytes / (1024 * 1024)).toStringAsFixed(1)} MB';
    return '${(bytes / 1024).round()} KB';
  }

  @override
  Widget build(BuildContext context) {
    final picked = file;
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.fromLTRB(14, 14, 16, 14),
        decoration: BoxDecoration(color: AppColors.surface2, borderRadius: BorderRadius.circular(16)),
        child: Row(children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(color: AppColors.accentTint, borderRadius: BorderRadius.circular(10)),
            child: const Icon(Icons.description_outlined, size: 20, color: AppColors.accent),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  picked?.name ?? 'Choose a PDF',
                  style: AppText.body,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                Text(picked == null ? 'UOB eStatement' : _size(picked.size), style: AppText.caption),
              ],
            ),
          ),
          const SizedBox(width: 12),
          Text(picked == null ? 'Browse' : 'Change', style: AppText.link),
        ]),
      ),
    );
  }
}
