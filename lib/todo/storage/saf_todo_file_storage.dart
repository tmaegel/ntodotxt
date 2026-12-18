import 'dart:convert';
import 'dart:typed_data';

import 'package:ntodotxt/todo/storage/todo_file_storage.dart';
import 'package:saf/saf.dart';

class SafTodoFileStorage implements TodoFileStorage {
  final Saf saf;
  final String directoryUri;
  final String fileName;

  SafTodoFileStorage({
    required this.saf,
    required this.directoryUri,
    required this.fileName,
  });

  @override
  Future<void> initialize() async {
    final SafDocumentFile? existingFile = await saf.child(
      directoryUri,
      [fileName],
    );
    if (existingFile != null) {
      if (existingFile.isDir) {
        throw StateError(
          'A directory named "$fileName" already exists in the selected '
          'SAF directory.',
        );
      }
      return;
    }

    await saf.writeFileBytes(
      directoryUri,
      fileName,
      'text/plain',
      Uint8List(0),
      overwrite: true,
    );
  }

  @override
  Future<String> read() async {
    final SafDocumentFile? file = await saf.child(directoryUri, [fileName]);
    if (file == null || file.isDir) {
      throw StateError(
        'Todo file "$fileName" does not exist in the selected SAF directory.',
      );
    }
    return utf8.decode(await saf.readFileBytes(file.uri));
  }

  @override
  Future<void> write(String content) async {
    await saf.writeFileBytes(
      directoryUri,
      fileName,
      'text/plain',
      Uint8List.fromList(utf8.encode(content)),
      overwrite: true,
    );
  }
}
