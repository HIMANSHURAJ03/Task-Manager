import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:task_manager/core/app_routes.dart';
import 'package:task_manager/data/repositories/auth_service.dart';
import 'package:task_manager/ui/auth/auth_screen.dart';
import 'package:task_manager/ui/task/task_list_screen.dart';
import 'data/local/local_store.dart';
import 'data/remote/firestore_data_source.dart';
import 'data/repositories/task_repository.dart';
import 'bloc/auth_bloc.dart';
import 'bloc/task_bloc.dart';
import 'bloc/theme_cubit.dart';
import 'core/notification_service.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp();
  FirebaseMessaging.onBackgroundMessage(
      firebaseMessagingBackgroundHandler);
  await NotificationService().initialize();
  final local = LocalStore();
  await local.init();
  runApp(
    TaskManagerApp(
      repository: TaskRepository(
          local: local, remote: FirestoreDataSource()),
    ),
  );
}

class TaskManagerApp extends StatelessWidget {
  final TaskRepository repository;

  const TaskManagerApp({super.key, required this.repository});

  @override
  Widget build(BuildContext context) => MultiBlocProvider(
    providers: [
      BlocProvider(create: (_) => AuthBloc(AuthService())..add(AuthStarted())),
      BlocProvider(create: (_) => ThemeCubit()),
      BlocProvider(create: (_) => TaskBloc(repository)..add(LoadTasks())),
    ],
    child: BlocBuilder<ThemeCubit, bool>(
      builder: (context, dark) => MaterialApp(
        debugShowCheckedModeBanner: false,
        title: 'Task Manager',
        themeMode: dark ? ThemeMode.dark : ThemeMode.light,
        theme: ThemeData(
          useMaterial3: true,
          colorSchemeSeed: const Color(0xff5b5bd6),
          scaffoldBackgroundColor: const Color(0xfff7f7fb),
          inputDecorationTheme: const InputDecorationTheme(
            border: OutlineInputBorder(),
            filled: true,
            fillColor: Colors.white,
          ),
        ),
        darkTheme: ThemeData.dark(useMaterial3: true).copyWith(
          colorScheme: ColorScheme.fromSeed(
            seedColor: const Color(0xff8b8bf4),
            brightness: Brightness.dark,
          ),
        ),
        onGenerateRoute: AppRoutes.onGenerateRoute,
        home: AuthGate(repository: repository),
      ),
    ),
  );
}

class AuthGate extends StatelessWidget {
  final TaskRepository repository;

  const AuthGate({super.key, required this.repository});

  @override
  Widget build(BuildContext context) => BlocBuilder<AuthBloc, AuthState>(
    builder: (context, state) {
      if (state.loading) {
        return const Scaffold(body: Center(child: CircularProgressIndicator()));
      }
      if (!state.authenticated) return const AuthScreen();
      return RepositoryProvider.value(
        value: repository,
        child: BlocProvider(
          create: (_) => TaskBloc(repository)..add(LoadTasks()),
          child: const TaskListScreen(),
        ),
      );
    },
  );
}
