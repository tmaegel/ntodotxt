import 'dart:io';

import 'package:ntodotxt/logger.dart';
import 'package:ntodotxt/todo/storage/todo_file_storage.dart';

class LocalTodoFileStorage implements TodoFileStorage {
  final File file;

  LocalTodoFileStorage(this.file);

  LocalTodoFileStorage.fromFile(this.file);

  LocalTodoFileStorage.fromString(String filePath)
    : file = File(
        filePath.replaceAllMapped(RegExp(r'\/{2,}'), (match) => '/'),
      );

  @override
  Future<void> initialize() async {
    if (!await file.exists()) {
      log.fine('File $file does not exist. Creating ...');
      await file.create();
    } else {
      log.fine('File $file exists already.');
    }
  }

  @override
  Future<String> read() => file.readAsString();

  @override
  Future<void> write(String content) => file.writeAsString(content);
}
