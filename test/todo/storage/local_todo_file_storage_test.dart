import 'dart:io';

import 'package:file/memory.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ntodotxt/todo/storage/local_todo_file_storage.dart';

void main() {
  late File file;
  late LocalTodoFileStorage storage;

  setUp(() {
    file = MemoryFileSystem().file('todo.txt');
    storage = LocalTodoFileStorage.fromFile(file);
  });

  group('LocalTodoFileStorage', () {
    test('initialize creates a missing empty file', () async {
      await storage.initialize();

      expect(await file.exists(), isTrue);
      expect(await file.readAsString(), isEmpty);
    });

    test('initialize preserves an existing file', () async {
      await file.writeAsString('Existing todo');

      await storage.initialize();

      expect(await file.readAsString(), 'Existing todo');
    });

    test('read returns the complete file content', () async {
      const content = 'First todo\r\nSecond todo\n';
      await file.writeAsString(content);

      expect(await storage.read(), content);
    });

    test('write replaces the complete file content', () async {
      await file.writeAsString('A longer previous todo');

      await storage.write('New todo');

      expect(await file.readAsString(), 'New todo');
    });

    test(
      'initialize propagates errors when the parent directory is missing',
      () async {
        final missingParent = LocalTodoFileStorage.fromFile(
          MemoryFileSystem().file('missing/todo.txt'),
        );

        await expectLater(
          missingParent.initialize(),
          throwsA(isA<FileSystemException>()),
        );
      },
    );
  });
}
