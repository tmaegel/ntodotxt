// coverage:ignore-file

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ntodotxt/adaptive_layout/widget/adaptive_layout.dart';
import 'package:ntodotxt/app_info/page/app_details_page.dart';
import 'package:ntodotxt/filter/model/filter_model.dart';
import 'package:ntodotxt/filter/page/filter_create_edit_page.dart';
import 'package:ntodotxt/filter/page/filter_list_page.dart';
import 'package:ntodotxt/licenses/page/licenses_page.dart';
import 'package:ntodotxt/setting/page/settings_page.dart';
import 'package:ntodotxt/todo/model/todo_model.dart';
import 'package:ntodotxt/todo/page/todo_create_edit_page.dart';
import 'package:ntodotxt/todo/page/todo_list_page.dart';
import 'package:ntodotxt/todo/page/todo_search_page.dart';
import 'package:ntodotxt/todo/state/todo_list_bloc.dart';

class ShellNavigator extends StatefulWidget {
  final String initialRoute;

  const ShellNavigator({super.key, this.initialRoute = '/todo'});

  @override
  State<ShellNavigator> createState() => _ShellNavigatorState();
}

class _ShellNavigatorState extends State<ShellNavigator> {
  final _navigatorKey = GlobalKey<NavigatorState>();

  @override
  Widget build(BuildContext context) {
    final Map<
      String,
      Widget Function(BuildContext context, RouteSettings settings)
    >
    routes = {
      /**
       * Todo routes
      **/
      '/todo': (context, settings) {
        final Filter? filter = settings.arguments as Filter?;
        return TodoListPage(
          filter: filter,
          key: ValueKey(filter?.id ?? 'default'),
        );
      },
      '/todo/create': (context, settings) {
        final Todo todo = settings.arguments as Todo;
        return TodoCreateEditPage(
          initTodo: todo,
          newTodo: true,
          projects: context.read<TodoListBloc>().state.projects,
          contexts: context.read<TodoListBloc>().state.contexts,
          keyValues: context.read<TodoListBloc>().state.keyValues,
        );
      },
      '/todo/edit': (context, settings) {
        final Todo todo = settings.arguments as Todo;
        return TodoCreateEditPage(
          initTodo: todo,
          newTodo: false,
          projects: context.read<TodoListBloc>().state.projects,
          contexts: context.read<TodoListBloc>().state.contexts,
          keyValues: context.read<TodoListBloc>().state.keyValues,
        );
      },
      '/todo/search': (context, settings) {
        final Filter? filter = settings.arguments as Filter?;
        return TodoSearchPage(filter: filter);
      },
      /**
       * Filter routes
      **/
      '/filter': (context, settings) => const FilterListPage(),
      '/filter/create': (context, settings) {
        return FilterCreateEditPage(
          projects: context.read<TodoListBloc>().state.projects,
          contexts: context.read<TodoListBloc>().state.contexts,
        );
      },
      '/filter/edit': (context, settings) {
        final Filter filter = settings.arguments as Filter;
        return FilterCreateEditPage(
          initFilter: filter,
          projects: context.read<TodoListBloc>().state.projects,
          contexts: context.read<TodoListBloc>().state.contexts,
        );
      },
      /**
       * Settings routes
      **/
      '/settings': (context, settings) => const SettingsPage(),
      '/settings/app-info': (context, settings) => const AppInfoPage(),
      '/settings/app-info/licenses': (context, settings) =>
          const LicenceListPage(),
    };

    return AdaptiveLayout(
      child: NavigatorPopHandler<Object?>(
        onPopWithResult: (result) {
          _navigatorKey.currentState?.maybePop(result);
        },
        child: Navigator(
          key: _navigatorKey,
          initialRoute: widget.initialRoute,
          onGenerateInitialRoutes: (navigator, initialRoute) {
            final builder = routes[initialRoute];

            if (builder == null) {
              throw FlutterError('Unknown initial route: $initialRoute');
            }

            return [
              MaterialPageRoute(
                builder: (context) => builder(
                  context,
                  RouteSettings(name: initialRoute),
                ),
                settings: RouteSettings(name: initialRoute),
              ),
            ];
          },
          onGenerateRoute: (settings) {
            final builder = routes[settings.name];

            if (builder == null) {
              throw FlutterError('Unknown route: ${settings.name}');
            }

            return MaterialPageRoute(
              builder: (context) => builder(context, settings),
              settings: settings,
            );
          },
        ),
      ),
    );
  }
}
