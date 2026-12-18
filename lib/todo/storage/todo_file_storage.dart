abstract interface class TodoFileStorage {
  /// Prepares the storage, creating the todo file if necessary.
  Future<void> initialize();

  /// Reads the complete todo list content.
  Future<String> read();

  /// Replaces the stored content with [content].
  Future<void> write(String content);
}
