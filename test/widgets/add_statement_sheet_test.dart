import 'package:estatement_app/widgets/add_statement_sheet.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/fake_api.dart';

// stands in for the native picker so the sheet can be tested without a device
class _ThrowingPicker extends FilePicker {
  @override
  Future<FilePickerResult?> pickFiles({
    String? dialogTitle,
    String? initialDirectory,
    FileType type = FileType.any,
    List<String>? allowedExtensions,
    Function(FilePickerStatus)? onFileLoading,
    bool allowCompression = false,
    int compressionQuality = 0,
    bool allowMultiple = false,
    bool withData = false,
    bool withReadStream = false,
    bool lockParentWindow = false,
    bool readSequential = false,
  }) async {
    // the same error samsung's media provider raised on a real device
    throw PlatformException(code: 'unknown_path', message: 'Failed to retrieve path.');
  }
}

void main() {
  testWidgets('a picker failure shows a message and keeps the sheet open', (tester) async {
    FilePicker.platform = _ThrowingPicker();
    await tester.pumpWidget(MaterialApp(
      home: Scaffold(
        body: Builder(
          builder: (context) => TextButton(
            onPressed: () => showAddStatementSheet(context, api: fakeApi()),
            child: const Text('open'),
          ),
        ),
      ),
    ));
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Browse'));
    await tester.pumpAndSettle();

    expect(find.textContaining("Couldn't open that file"), findsOneWidget);
    expect(find.text('Add statement'), findsOneWidget);
  });
}
