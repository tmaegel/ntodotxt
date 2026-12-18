import 'package:ntodotxt/todo/storage/todo_file_storage.dart';

class WebdavTodoFileStorage implements TodoFileStorage {
  WebdavTodoFileStorage();

  @override
  Future<void> initialize() async {}

  @override
  Future<String> read() async {
    // Implement WebDAV read logic here.
    return '';
  }

  @override
  Future<void> write(String content) async {
    // Implement WebDAV write logic here.
  }
}
