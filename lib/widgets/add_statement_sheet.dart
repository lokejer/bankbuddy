import 'dart:convert';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

import '../config.dart';

/// Opens the Add Statement bottom sheet. Resolves to the derived statement
/// month (e.g. "2026-01") on a successful upload, or null if dismissed.
Future<String?> showAddStatementSheet(
  BuildContext context, {
  required String sessionId,
}) {
  return showModalBottomSheet<String>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (_) => _AddStatementSheet(sessionId: sessionId),
  );
}

class _AddStatementSheet extends StatefulWidget {
  final String sessionId;
  const _AddStatementSheet({required this.sessionId});

  @override
  State<_AddStatementSheet> createState() => _AddStatementSheetState();
}

class _AddStatementSheetState extends State<_AddStatementSheet> {
  static const _bg = Color(0xFF0D0D0D);
  static const _surface = Color(0xFF1A1A1A);
  static const _border = Color(0xFF2A2A2A);
  static const _orange = Color(0xFFFF6B00);
  static const _textPrimary = Color(0xFFFFFFFF);
  static const _textSecondary = Color(0xFF888888);
  static const _errorRed = Color(0xFFFF3B3B);

  PlatformFile? _pickedFile;
  bool _isLoading = false;
  String? _error;

  Future<void> _pickFile() async {
    final result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['pdf'],
      withData: true,
    );
    if (result != null && mounted) {
      setState(() {
        _pickedFile = result.files.single;
        _error = null;
      });
    }
  }

  Future<void> _upload() async {
    if (_pickedFile == null) {
      setState(() => _error = 'Please select a PDF statement first.');
      return;
    }

    setState(() {
      _isLoading = true;
      _error = null;
    });

    try {
      final request = http.MultipartRequest(
        'POST',
        Uri.parse('$baseUrl/upload'),
      );
      request.fields['session_id'] = widget.sessionId;
      request.files.add(
        http.MultipartFile.fromBytes(
          'file',
          _pickedFile!.bytes!,
          filename: _pickedFile!.name,
        ),
      );

      final response = await request.send();
      final body = await response.stream.bytesToString();

      if (response.statusCode == 200) {
        final data = jsonDecode(body) as Map<String, dynamic>;
        final month = data['month'] as String?;
        if (mounted) Navigator.pop(context, month);
        return;
      }

      // Non-200 (including 422) — surface the backend's friendly detail
      // verbatim when present; keep the sheet open and the file selected.
      String message = 'Upload failed: $body';
      try {
        final data = jsonDecode(body) as Map<String, dynamic>;
        if (data['detail'] != null) message = data['detail'].toString();
      } catch (_) {
        // body wasn't JSON — fall back to the raw message above
      }
      if (mounted) setState(() => _error = message);
    } catch (e) {
      if (mounted) setState(() => _error = 'Connection error: $e');
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).viewInsets.bottom,
      ),
      child: Container(
        decoration: const BoxDecoration(
          color: _bg,
          borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
        ),
        padding: EdgeInsets.fromLTRB(
          24,
          16,
          24,
          24 + MediaQuery.of(context).padding.bottom,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 36,
                height: 4,
                margin: const EdgeInsets.only(bottom: 20),
                decoration: BoxDecoration(
                  color: _border,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            const Text(
              'Add Statement',
              style: TextStyle(
                fontFamily: 'Lato',
                fontSize: 20,
                fontWeight: FontWeight.w800,
                color: _textPrimary,
              ),
            ),
            const SizedBox(height: 6),
            const Text(
              'Upload your UOB eStatement PDF — the month is detected automatically.',
              style: TextStyle(
                fontFamily: 'Lato',
                fontSize: 13,
                color: _textSecondary,
                height: 1.4,
              ),
            ),
            const SizedBox(height: 24),
            _buildPickZone(),
            const SizedBox(height: 20),
            if (_error != null) ...[
              _buildErrorBanner(),
              const SizedBox(height: 16),
            ],
            SizedBox(
              width: double.infinity,
              height: 52,
              child: ElevatedButton(
                onPressed: _isLoading ? null : _upload,
                style: ElevatedButton.styleFrom(
                  backgroundColor: _orange,
                  disabledBackgroundColor: _orange.withOpacity(0.3),
                  foregroundColor: Colors.white,
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                ),
                child: _isLoading
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(
                          color: Colors.white,
                          strokeWidth: 2.5,
                        ),
                      )
                    : const Text(
                        'Upload',
                        style: TextStyle(
                          fontFamily: 'Lato',
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPickZone() {
    final hasFile = _pickedFile != null;
    return GestureDetector(
      onTap: _pickFile,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(vertical: 24, horizontal: 20),
        decoration: BoxDecoration(
          color: hasFile ? const Color(0xFF1A2A1A) : _surface,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(
            color: hasFile
                ? const Color(0xFF00C076).withOpacity(0.5)
                : _border,
          ),
        ),
        child: Row(
          children: [
            Icon(
              hasFile ? Icons.check_circle_rounded : Icons.upload_file_rounded,
              color: hasFile ? const Color(0xFF00C076) : _orange,
              size: 28,
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Text(
                hasFile ? _pickedFile!.name : 'Tap to select a PDF statement',
                style: TextStyle(
                  fontFamily: 'Lato',
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: hasFile ? _textPrimary : _textSecondary,
                ),
                overflow: TextOverflow.ellipsis,
              ),
            ),
            if (hasFile)
              const Text(
                'Change',
                style: TextStyle(
                  fontFamily: 'Lato',
                  fontSize: 12,
                  color: _textSecondary,
                  decoration: TextDecoration.underline,
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildErrorBanner() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      decoration: BoxDecoration(
        color: _errorRed.withOpacity(0.08),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: _errorRed.withOpacity(0.3)),
      ),
      child: Row(
        children: [
          const Icon(Icons.error_outline_rounded, color: _errorRed, size: 18),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              _error!,
              style: const TextStyle(
                fontFamily: 'Lato',
                fontSize: 12,
                color: _errorRed,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
