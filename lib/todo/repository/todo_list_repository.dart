import 'dart:convert';
import 'dart:io';

import 'package:collection/collection.dart';
import 'package:ntodotxt/logger.dart';
import 'package:ntodotxt/todo/model/todo_model.dart';
import 'package:ntodotxt/todo/storage/todo_file_storage.dart';
import 'package:rxdart/subjects.dart';

/// A repository that handles `todo` related requests.
class TodoListRepository {
  final TodoFileStorage storage;

  /// Provides a [Stream] of all todos.
  // A special Streamcontroller that captures the latest item that has been
  // added to the controller, and emits that as the first item to any new listener.
  final BehaviorSubject<List<Todo>> controller =
      BehaviorSubject<List<Todo>>.seeded(const []);

  List<Todo> get _todoList => controller.value;

  TodoListRepository(this.storage);

  /// Provides a [Stream] of all todos read from the source.
  Stream<List<Todo>> getTodoList() => controller.asBroadcastStream();

  Future<void> initSource() async {
    log.info('Initialize todo file');
    await storage.initialize();
    await readFromSource();
  }

  /// Read [todoList] from source.
  Future<void> readFromSource() async {
    final content = await storage.read();

    final todos = [
      for (final line in const LineSplitter().convert(content))
        if (line.isNotEmpty) Todo.fromString(value: line),
    ];

    updateList(todos);
  }

  /// Write [todoList] to source.
  Future<void> writeToSource() =>
      storage.write(_todoList.join(Platform.lineTerminator));

  bool existsTodo(Todo todo) =>
      _todoList.indexWhere((t) => t.id == todo.id) == -1 ? false : true;

  /// Saves a [todo].
  /// If a [todo] with [id] already exists, it will be replaced.
  /// If the [todo] with [id] already exists it will be updated/merged.
  void saveTodo(Todo todo) {
    log.info('Save todo ${todo.id}');
    List<Todo> todoList = [..._todoList];
    updateList(_save(todoList, todo));
  }

  /// Saves multiple [todos] by [id] at once.
  void saveMultipleTodos(List<Todo> todos) {
    log.info('Save todos ${[for (var t in todos) t.id]}');
    List<Todo> todoList = [..._todoList];
    for (var todo in todos) {
      todoList = _save(todoList, todo);
    }
    updateList(todoList);
  }

  /// Deletes the given [todo] by [id].
  void deleteTodo(Todo todo) {
    log.info('Delete todo ${todo.id}');
    List<Todo> todoList = [..._todoList];
    updateList(_delete(todoList, todo));
  }

  /// Deletes multiple [todos] by [id] at once.
  void deleteMultipleTodos(List<Todo> todos) {
    log.info('Delete todos ${[for (var t in todos) t.id]}');
    List<Todo> todoList = [..._todoList];
    for (var todo in todos) {
      todoList = _delete(todoList, todo);
    }
    updateList(todoList);
  }

  void updateList(List<Todo> todoList) {
    // Update only if list does'nt match to prevent weird state changes.
    if (const ListEquality().equals(_todoList, todoList) == false) {
      log.fine('Update todo list.');
      _dispatch(todoList);
    } else {
      log.fine('Skip update todo list. List matches with the previous one.');
    }
  }

  void _dispatch(List<Todo> todoList) {
    controller.add(todoList);
    log.finest(
      'Updated todos ${[for (var todo in _todoList) todo]}',
    );
  }

  List<Todo> _save(List<Todo> todoList, Todo todo) {
    int index = todoList.indexWhere((t) => t.id == todo.id);
    if (index == -1) {
      // If not exist save the todo.
      log.info('Create new todo');
      todoList.add(todo.copyWith());
    } else {
      // If exist update todo and merge changes only.
      log.info('Update existing todo');
      todoList[index] = Todo(
        id: todoList[index].id, // Using existing id to prevent changes.
        completion: todo.completion,
        priority: todo.priority,
        completionDate: todo.completionDate,
        creationDate: todo.creationDate,
        description: todo.description,
      );
    }

    return todoList;
  }

  List<Todo> _delete(List<Todo> todoList, Todo todo) {
    todoList.removeWhere((t) => t.id == todo.id);
    return todoList;
  }
}
