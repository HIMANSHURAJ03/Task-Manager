import 'package:flutter/material.dart';
import 'package:task_manager/ui/auth/auth_screen.dart';
import 'package:task_manager/ui/task/task_details_screen.dart';
import 'package:task_manager/ui/task/task_form_screen.dart';
import 'package:task_manager/ui/task/task_list_screen.dart';
import '../models/task.dart';

class AppRoutes {
  static const taskList = '/tasks';
  static const taskForm = '/tasks/form';
  static const taskDetails = '/tasks/details';
  static const auth = '/auth';

  static Route<dynamic> onGenerateRoute(
      RouteSettings settings,
      ) {
    switch (settings.name) {
      case taskList:
        return _page(
          const TaskListScreen(),
          settings,
        );

      case auth:
        return _page(
          const AuthScreen(),
          settings,
        );

      case taskForm:
        return _page(
          TaskFormScreen(
            task: settings.arguments is Task
                ? settings.arguments as Task
                : null,
          ),
          settings,
        );

      case taskDetails:
        final task = settings.arguments;

        if (task is! Task) {
          return _page(
            const TaskListScreen(),
            settings,
          );
        }

        return _page(
          TaskDetailsScreen(
            task: task,
          ),
          settings,
        );

      default:
        return _page(
          const TaskListScreen(),
          settings,
        );
    }
  }

  static MaterialPageRoute<dynamic> _page(
      Widget child,
      RouteSettings settings,
      ) {
    return MaterialPageRoute(
      builder: (_) => child,
      settings: settings,
    );
  }
}