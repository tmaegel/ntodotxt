import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ntodotxt/common/misc.dart' show SnackBarHandler;
import 'package:ntodotxt/common/widget/app_bar.dart';
import 'package:ntodotxt/common/widget/chip.dart';
import 'package:ntodotxt/common/widget/confirm_dialog.dart';
import 'package:ntodotxt/common/widget/contexts_dialog.dart';
import 'package:ntodotxt/common/widget/date_picker.dart';
import 'package:ntodotxt/common/widget/key_values_dialog.dart';
import 'package:ntodotxt/common/widget/priorities_dialog.dart';
import 'package:ntodotxt/common/widget/projects_dialog.dart';
import 'package:ntodotxt/setting/state/todo_settings_cubit.dart';
import 'package:ntodotxt/setting/state/todo_settings_state.dart';
import 'package:ntodotxt/todo/model/todo_model.dart';
import 'package:ntodotxt/todo/state/todo_cubit.dart';
import 'package:ntodotxt/todo/state/todo_list_bloc.dart';
import 'package:ntodotxt/todo/state/todo_list_event.dart';
import 'package:ntodotxt/todo/state/todo_state.dart';

class TodoCreateEditPage extends StatelessWidget {
  final Todo initTodo;
  final Set<String> projects;
  final Set<String> contexts;
  final Set<String> keyValues;
  final bool newTodo;

  const TodoCreateEditPage({
    required this.initTodo,
    this.projects = const {},
    this.contexts = const {},
    this.keyValues = const {},
    this.newTodo = true,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (BuildContext context) {
        final TodoSettingsState todoSettingsState = context
            .read<TodoSettingsCubit>()
            .state;

        final Todo todo =
            newTodo &&
                todoSettingsState.autoCreationDateEnabled &&
                initTodo.creationDate == null
            ? initTodo.copyWith(creationDate: DateTime.now())
            : initTodo;

        return TodoCubit(todo: todo);
      },
      child: GestureDetector(
        onTap: () {
          FocusScopeNode currentFocus = FocusScope.of(context);
          if (!currentFocus.hasPrimaryFocus) {
            currentFocus.unfocus();
          }
        },
        child: TodoDialogWrapper(
          initTodo: initTodo,
          newTodo: newTodo,
          child: Scaffold(
            body: CustomScrollView(
              slivers: [
                MainSliverAppBar(
                  title: newTodo ? 'Create' : 'Edit',
                  toolbar: Row(
                    children: <Widget>[
                      if (!newTodo) const DeleteTodoIconButton(),
                      SaveTodoIconButton(initTodo: initTodo),
                    ],
                  ),
                ),
                SliverSafeArea(
                  sliver: SliverList(
                    delegate: SliverChildListDelegate(
                      [
                        TodoDescriptionTextField(autofocus: newTodo),
                        const Divider(),
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 8.0),
                          child: ListTile(
                            title: Text(
                              'General',
                              style: Theme.of(context).textTheme.titleSmall,
                            ),
                          ),
                        ),
                        const TodoPriorityItem(),
                        const Divider(),
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 8.0),
                          child: ListTile(
                            title: Text(
                              'Dates',
                              style: Theme.of(context).textTheme.titleSmall,
                            ),
                          ),
                        ),
                        TodoCreationDateItem(newTodo: newTodo),
                        if (!newTodo) const TodoCompletionDateItem(),
                        const TodoDueDateItem(),
                        const Divider(),
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 8.0),
                          child: ListTile(
                            title: Text(
                              'Tags',
                              style: Theme.of(context).textTheme.titleSmall,
                            ),
                          ),
                        ),
                        TodoProjectTagsItem(availableTags: projects),
                        TodoContextTagsItem(availableTags: contexts),
                        TodoKeyValueTagsItem(availableTags: keyValues),
                        const SizedBox(height: 16),
                      ],
                    ),
                  ),
                ),
              ],
            ),
            floatingActionButton: !newTodo ? DoneUndonePrimaryButton() : null,
          ),
        ),
      ),
    );
  }
}

class TodoDialogWrapper extends StatelessWidget {
  final Widget child;
  final Todo? initTodo;
  final bool newTodo;

  const TodoDialogWrapper({
    required this.child,
    required this.initTodo,
    required this.newTodo,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<TodoCubit, TodoState>(
      builder: (BuildContext context, TodoState state) {
        return PopScope(
          canPop: false,
          onPopInvokedWithResult: <T>(bool didPop, T? result) async {
            if (didPop) {
              return;
            }
            if (state.todo.description.isEmpty) {
              if (!await ConfirmationDialog.dialog(
                context: context,
                title: newTodo ? 'Create todo' : 'Edit todo',
                message: 'Cannot save a todo with an empty name.',
                cancelLabel: 'Cancel',
                actionLabel: 'Continue',
              )) {
                if (context.mounted) {
                  Navigator.of(context).pop();
                }
              }
            } else {
              if (initTodo != state.todo) {
                final bool confirm = await ConfirmationDialog.dialog(
                  context: context,
                  title: 'Save todo',
                  message:
                      'Todo contains unsaved changes. These will be irrecoverably lost.',
                  actionLabel: 'Save',
                  cancelLabel: 'Discard',
                );
                if (context.mounted && confirm) {
                  context.read<TodoListBloc>().add(
                    TodoListTodoSubmitted(todo: state.todo),
                  );
                  if (newTodo) {
                    if (context.mounted) {
                      SnackBarHandler.info(context, 'Todo has been created');
                    }
                  } else {
                    if (context.mounted) {
                      SnackBarHandler.info(context, 'Todo has been updated');
                    }
                  }
                }
              }
              if (context.mounted) {
                Navigator.of(context).pop();
              }
            }
          },
          child: child,
        );
      },
    );
  }
}

class DoneUndonePrimaryButton extends StatelessWidget {
  const DoneUndonePrimaryButton({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<TodoCubit, TodoState>(
      builder: (BuildContext context, TodoState state) {
        return FloatingActionButton(
          tooltip: state.todo.completion ? 'Done' : 'Undone',
          child: state.todo.completion
              ? Icon(Icons.remove_done)
              : Icon(Icons.done_all),
          onPressed: () async {
            if (state.todo.completion) {
              unsetCompletionDate(context);
            } else {
              setCompletionDate(context, state);
            }
          },
        );
      },
    );
  }

  void setCompletionDate(BuildContext context, TodoState state) {
    context.read<TodoCubit>().toggleCompletion(
      completion: true,
      completionDate: DateTime.now(),
    );
  }

  void unsetCompletionDate(BuildContext context) {
    context.read<TodoCubit>().toggleCompletion(
      completion: false,
    );
  }
}

class SaveTodoIconButton extends StatelessWidget {
  final Todo? initTodo;
  const SaveTodoIconButton({
    required this.initTodo,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<TodoCubit, TodoState>(
      builder: (BuildContext context, TodoState state) {
        return Visibility(
          visible: initTodo != state.todo && state.todo.description.isNotEmpty,
          child: IconButton(
            tooltip: 'Save',
            icon: const Icon(Icons.save),
            onPressed: () async {
              context.read<TodoListBloc>().add(
                TodoListTodoSubmitted(todo: state.todo),
              );
              if (context.mounted) {
                SnackBarHandler.info(context, 'Todo saved');
                Navigator.of(context).pop();
              }
            },
          ),
        );
      },
    );
  }
}

class DeleteTodoIconButton extends StatelessWidget {
  const DeleteTodoIconButton({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<TodoCubit, TodoState>(
      builder: (BuildContext context, TodoState state) {
        return IconButton(
          tooltip: 'Delete',
          icon: const Icon(Icons.delete),
          onPressed: () async {
            final bool confirm = await ConfirmationDialog.dialog(
              context: context,
              title: 'Delete todo',
              message: 'Do you want to delete the todo?',
              actionLabel: 'Delete',
              cancelLabel: 'Cancel',
            );
            if (context.mounted && confirm) {
              context.read<TodoListBloc>().add(
                TodoListTodoDeleted(todo: state.todo),
              );
              if (context.mounted) {
                SnackBarHandler.info(context, 'Todo has been deleted');
                Navigator.of(context).pop();
              }
            }
          },
        );
      },
    );
  }
}

class TodoDescriptionTextField extends StatefulWidget {
  final bool autofocus;

  const TodoDescriptionTextField({
    this.autofocus = false,
    super.key,
  });

  @override
  State<TodoDescriptionTextField> createState() =>
      _TodoDescriptionTextFieldState();
}

class _TodoDescriptionTextFieldState extends State<TodoDescriptionTextField> {
  late GlobalKey<FormFieldState> _textFormKey;
  late TextEditingController _controller;

  @override
  void initState() {
    super.initState();
    _textFormKey = GlobalKey<FormFieldState>();
    _controller = TextEditingController();
  }

  @override
  void dispose() {
    // Clean up the controller when the widget is disposed.
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<TodoCubit, TodoState>(
      builder: (BuildContext context, TodoState state) {
        // Setting text and selection together.
        int base = _controller.selection.base.offset;
        _controller.value = _controller.value.copyWith(
          text: state.todo.description,
          selection: TextSelection.fromPosition(
            TextPosition(
              offset: base < 0 || base > state.todo.description.length
                  ? state.todo.description.length
                  : base,
            ),
          ),
        );
        return TextFormField(
          key: _textFormKey,
          controller: _controller,
          minLines: 1,
          maxLines: 3,
          autofocus: widget.autofocus,
          keyboardType: TextInputType.text,
          inputFormatters: [
            FilteringTextInputFormatter.deny(RegExp(r'\n')),
          ],
          style: Theme.of(context).textTheme.titleMedium,
          textCapitalization: TextCapitalization.sentences,
          decoration: const InputDecoration(
            hintText: 'todo +project @context key:val',
            contentPadding: EdgeInsets.symmetric(
              horizontal: 20.0,
              vertical: 16.0,
            ),
          ),
          onChanged: (String value) =>
              context.read<TodoCubit>().updateDescription(_controller.text),
        );
      },
    );
  }
}

class TodoPriorityItem extends StatelessWidget {
  const TodoPriorityItem({
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<TodoCubit, TodoState>(
      buildWhen: (TodoState previousState, TodoState state) {
        return previousState.todo.priority != state.todo.priority;
      },
      builder: (BuildContext context, TodoState state) {
        return Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8.0),
          child: ListTile(
            key: key,
            leading: const Icon(Icons.outlined_flag),
            title: const Text('Priority'),
            subtitle: Text(state.todo.priority.name),
            onTap: () => TodoPriorityTagDialog.dialog(
              context: context,
              cubit: BlocProvider.of<TodoCubit>(context),
              availableTags: Priorities.priorities,
            ),
          ),
        );
      },
    );
  }
}

class TodoProjectTagsItem extends StatelessWidget {
  final Set<String> availableTags;

  const TodoProjectTagsItem({
    this.availableTags = const {},
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<TodoCubit, TodoState>(
      buildWhen: (TodoState previousState, TodoState state) {
        return previousState.todo.projects != state.todo.projects;
      },
      builder: (BuildContext context, TodoState state) {
        return Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8.0),
          child: ListTile(
            key: key,
            leading: const Icon(Icons.rocket_launch_outlined),
            title: const Text('Projects'),
            subtitle: state.todo.projects.isEmpty
                ? const Text('-')
                : GenericChipGroup(
                    children: [
                      for (var t in state.todo.projects) BasicChip(label: t),
                    ],
                  ),
            onTap: () => TodoProjectTagDialog.dialog(
              context: context,
              cubit: BlocProvider.of<TodoCubit>(context),
              availableTags: availableTags,
            ),
          ),
        );
      },
    );
  }
}

class TodoContextTagsItem extends StatelessWidget {
  final Set<String> availableTags;

  const TodoContextTagsItem({
    this.availableTags = const {},
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<TodoCubit, TodoState>(
      buildWhen: (TodoState previousState, TodoState state) {
        return previousState.todo.contexts != state.todo.contexts;
      },
      builder: (BuildContext context, TodoState state) {
        return Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8.0),
          child: ListTile(
            key: key,
            leading: const Icon(Icons.tag),
            title: const Text('Contexts'),
            subtitle: state.todo.contexts.isEmpty
                ? const Text('-')
                : GenericChipGroup(
                    children: [
                      for (var t in state.todo.contexts) BasicChip(label: t),
                    ],
                  ),
            onTap: () => TodoContextTagDialog.dialog(
              context: context,
              cubit: BlocProvider.of<TodoCubit>(context),
              availableTags: availableTags,
            ),
          ),
        );
      },
    );
  }
}

class TodoKeyValueTagsItem extends StatelessWidget {
  final Set<String> availableTags;

  const TodoKeyValueTagsItem({
    this.availableTags = const {},
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<TodoCubit, TodoState>(
      buildWhen: (TodoState previousState, TodoState state) {
        return previousState.todo.keyValues != state.todo.keyValues;
      },
      builder: (BuildContext context, TodoState state) {
        return Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8.0),
          child: ListTile(
            key: key,
            leading: const Icon(Icons.join_inner_outlined),
            title: const Text('Key values'),
            subtitle: state.todo.fmtKeyValues.isEmpty
                ? const Text('-')
                : GenericChipGroup(
                    children: [
                      for (var t in state.todo.fmtKeyValues)
                        BasicChip(label: t),
                    ],
                  ),
            onTap: () => TodoKeyValueTagDialog.dialog(
              context: context,
              cubit: BlocProvider.of<TodoCubit>(context),
              availableTags: availableTags,
            ),
          ),
        );
      },
    );
  }
}

class TodoCreationDateItem extends StatelessWidget {
  final bool newTodo;

  const TodoCreationDateItem({
    this.newTodo = false,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<TodoSettingsCubit, TodoSettingsState>(
      buildWhen:
          (
            TodoSettingsState previousTodoSettingsState,
            TodoSettingsState todoSettingsState,
          ) {
            return previousTodoSettingsState.autoCreationDateEnabled !=
                todoSettingsState.autoCreationDateEnabled;
          },
      builder: (BuildContext context, TodoSettingsState todoSettingsState) {
        return BlocBuilder<TodoCubit, TodoState>(
          buildWhen: (TodoState previousTodoState, TodoState todoState) {
            return previousTodoState.todo.creationDate !=
                todoState.todo.creationDate;
          },
          builder: (BuildContext context, TodoState todoState) {
            return Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8.0),
              child: ListTile(
                key: key,
                leading: const Icon(Icons.edit_calendar),
                title: const Text('Creation date'),
                subtitle: newTodo
                    ? Text(
                        todoSettingsState.autoCreationDateEnabled
                            ? Todo.date2Str(DateTime.now())!
                            : '-',
                      )
                    : Text(
                        todoState.todo.creationDate != null
                            ? todoState.todo.fmtCreationDate
                            : '-',
                      ),
                trailing: !newTodo
                    ? todoState.todo.creationDate != null
                          ? IconButton(
                              icon: const Icon(Icons.clear),
                              onPressed: () => unsetCreationDate(context),
                            )
                          : null
                    : null,
                onTap: !newTodo
                    ? () async => await setCreationDate(context, todoState)
                    : null,
              ),
            );
          },
        );
      },
    );
  }

  Future<void> setCreationDate(BuildContext context, TodoState state) async {
    final DateTime? date = await TodoDatePicker.pickDate(
      context: context,
      initialDate: state.todo.creationDate,
      endDateDaysOffset: 0, // You can not set creation date in the future.
    );
    if (date != null && context.mounted) {
      final TodoCubit cubit = context.read<TodoCubit>();
      cubit.updateTodo(
        cubit.state.todo.copyWith(creationDate: date),
      );
    }
  }

  void unsetCreationDate(BuildContext context) {
    final TodoCubit cubit = context.read<TodoCubit>();
    final Todo todo = cubit.state.todo;
    cubit.updateTodo(
      Todo(
        id: todo.id,
        completion: todo.completion,
        priority: todo.priority,
        completionDate: todo.completionDate,
        description: todo.description,
      ),
    );
  }
}

class TodoCompletionDateItem extends StatelessWidget {
  const TodoCompletionDateItem({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<TodoCubit, TodoState>(
      buildWhen: (TodoState previousState, TodoState state) {
        return previousState.todo.completionDate != state.todo.completionDate;
      },
      builder: (BuildContext context, TodoState state) {
        return Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8.0),
          child: ListTile(
            key: key,
            leading: const Icon(Icons.event_available),
            title: const Text('Completion date'),
            subtitle: Text(
              state.todo.completionDate != null
                  ? state.todo.fmtCompletionDate
                  : '-',
            ),
            onTap: () async => await setCompletionDate(context, state),
          ),
        );
      },
    );
  }

  Future<void> setCompletionDate(BuildContext context, TodoState state) async {
    final DateTime? date = await TodoDatePicker.pickDate(
      context: context,
      initialDate: state.todo.completionDate,
      endDateDaysOffset: 0, // You can not complete a todo in the future.
    );
    if (date != null) {
      final String? formattedDate = Todo.date2Str(date);
      if (formattedDate != null) {
        if (context.mounted) {
          context.read<TodoCubit>().toggleCompletion(
            completion: true,
            completionDate: date,
          );
        }
      }
    }
  }
}

class TodoDueDateItem extends StatelessWidget {
  const TodoDueDateItem({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<TodoCubit, TodoState>(
      buildWhen: (TodoState previousState, TodoState state) {
        return previousState.todo.keyValues != state.todo.keyValues;
      },
      builder: (BuildContext context, TodoState state) {
        final String? dueDate = Todo.date2Str(state.todo.dueDate);
        return Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8.0),
          child: ListTile(
            key: key,
            leading: const Icon(Icons.event),
            title: const Text('Due date'),
            subtitle: Text(dueDate ?? '-'),
            trailing: state.todo.dueDate == null
                ? null
                : IconButton(
                    icon: const Icon(Icons.clear),
                    onPressed: () => unsetDueDate(context, dueDate!),
                  ),
            onTap: () async => await setDueDate(context, state),
          ),
        );
      },
    );
  }

  Future<void> setDueDate(BuildContext context, TodoState state) async {
    final DateTime? date = await TodoDatePicker.pickDate(
      context: context,
      initialDate: state.todo.dueDate,
      startDateDaysOffset: 0, // You can not set due date in the past.
    );
    if (date != null) {
      final String? formattedDate = Todo.date2Str(date);
      if (formattedDate != null) {
        if (context.mounted) {
          context.read<TodoCubit>().addKeyValue('due:$formattedDate');
        }
      }
    }
  }

  void unsetDueDate(BuildContext context, String dueDate) {
    context.read<TodoCubit>().removeKeyValue('due:$dueDate');
  }
}
