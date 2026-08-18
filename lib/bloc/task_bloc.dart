import 'dart:async';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:uuid/uuid.dart';
import '../models/task.dart';
import '../data/repositories/task_repository.dart';

enum TaskFilter { all, completed, pending }

enum TaskSort { dueDate, priority }

sealed class TaskEvent extends Equatable {
  const TaskEvent();

  @override
  List<Object?> get props => [];
}

class LoadTasks extends TaskEvent {}

class SaveTask extends TaskEvent {
  final Task? existing;
  final String title, description;
  final int priority;
  final DateTime dueDate;

  const SaveTask({
    this.existing,
    required this.title,
    required this.description,
    required this.priority,
    required this.dueDate,
  });

  @override
  List<Object?> get props => [existing, title, description, priority, dueDate];
}

class ToggleTask extends TaskEvent {
  final Task task;

  const ToggleTask(this.task);

  @override
  List<Object?> get props => [task];
}

class DeleteTask extends TaskEvent {
  final Task task;

  const DeleteTask(this.task);

  @override
  List<Object?> get props => [task];
}

class ChangeQuery extends TaskEvent {
  final String query;

  const ChangeQuery(this.query);

  @override
  List<Object?> get props => [query];
}

class ChangeFilter extends TaskEvent {
  final TaskFilter filter;

  const ChangeFilter(this.filter);

  @override
  List<Object?> get props => [filter];
}

class ChangeSort extends TaskEvent {
  final TaskSort sort;

  const ChangeSort(this.sort);

  @override
  List<Object?> get props => [sort];
}

class SyncTasks extends TaskEvent {}

class TaskState extends Equatable {
  final List<Task> tasks, visibleTasks;
  final bool loading, syncing;
  final String? error, query;
  final TaskFilter filter;
  final TaskSort sort;

  const TaskState({
    this.tasks = const [],
    this.visibleTasks = const [],
    this.loading = false,
    this.syncing = false,
    this.error,
    this.query,
    this.filter = TaskFilter.all,
    this.sort = TaskSort.dueDate,
  });

  TaskState copyWith({
    List<Task>? tasks,
    List<Task>? visibleTasks,
    bool? loading,
    bool? syncing,
    String? error,
    bool clearError = false,
    String? query,
    TaskFilter? filter,
    TaskSort? sort,
  }) => TaskState(
    tasks: tasks ?? this.tasks,
    visibleTasks: visibleTasks ?? this.visibleTasks,
    loading: loading ?? this.loading,
    syncing: syncing ?? this.syncing,
    error: clearError ? null : error ?? this.error,
    query: query ?? this.query,
    filter: filter ?? this.filter,
    sort: sort ?? this.sort,
  );

  @override
  List<Object?> get props => [
    tasks,
    visibleTasks,
    loading,
    syncing,
    error,
    query,
    filter,
    sort,
  ];
}

class TaskBloc extends Bloc<TaskEvent, TaskState> {
  final TaskRepository repository;
  final _uuid = const Uuid();

  TaskBloc(this.repository) : super(const TaskState()) {
    on<LoadTasks>(_load);
    on<SaveTask>(_save);
    on<ToggleTask>(_toggle);
    on<DeleteTask>(_delete);
    on<ChangeQuery>(
      (e, emit) => emit(_derived(state.copyWith(query: e.query))),
    );
    on<ChangeFilter>(
      (e, emit) => emit(_derived(state.copyWith(filter: e.filter))),
    );
    on<ChangeSort>((e, emit) => emit(_derived(state.copyWith(sort: e.sort))));
    on<SyncTasks>(_sync);
  }

  Future<void> _load(LoadTasks e, Emitter<TaskState> emit) async {
    emit(state.copyWith(loading: true, clearError: true));
    try {
      final tasks = await repository.load();
      emit(_derived(state.copyWith(tasks: tasks, loading: false)));
    } catch (e) {
      emit(
        state.copyWith(
          loading: false,
          error: 'Unable to load tasks. Please try again.',
        ),
      );
    }
  }

  Future<void> _save(SaveTask e, Emitter<TaskState> emit) async {
    final task =
        e.existing?.copyWith(
          title: e.title,
          description: e.description,
          priority: e.priority,
          dueDate: e.dueDate,
          isPendingSync: true,
        ) ??
        Task(
          id: _uuid.v4(),
          title: e.title,
          description: e.description,
          priority: e.priority,
          dueDate: e.dueDate,
          isCompleted: false,
          createdAt: DateTime.now(),
          isPendingSync: true,
        );
    await repository.save(task);
    final list = [...state.tasks.where((t) => t.id != task.id), task];
    emit(_derived(state.copyWith(tasks: list)));
    add(SyncTasks());
  }

  Future<void> _toggle(ToggleTask e, Emitter<TaskState> emit) async {
    final task = e.task.copyWith(
      isCompleted: !e.task.isCompleted,
      isPendingSync: true,
    );
    await repository.save(task);
    emit(
      _derived(
        state.copyWith(
          tasks: state.tasks.map((t) => t.id == task.id ? task : t).toList(),
        ),
      ),
    );
  }

  Future<void> _delete(DeleteTask e, Emitter<TaskState> emit) async {
    await repository.remove(e.task);
    emit(
      _derived(
        state.copyWith(
          tasks: state.tasks.where((t) => t.id != e.task.id).toList(),
        ),
      ),
    );
  }

  Future<void> _sync(SyncTasks e, Emitter<TaskState> emit) async {
    emit(state.copyWith(syncing: true));
    await repository.sync();
    final tasks = repository.local.readAll();
    emit(_derived(state.copyWith(tasks: tasks, syncing: false)));
  }

  TaskState _derived(TaskState s) {
    var list = [...s.tasks];
    final q = (s.query ?? '').trim().toLowerCase();
    if (q.isNotEmpty)
      list = list.where((t) => t.title.toLowerCase().contains(q)).toList();
    if (s.filter == TaskFilter.completed)
      list = list.where((t) => t.isCompleted).toList();
    if (s.filter == TaskFilter.pending)
      list = list.where((t) => !t.isCompleted).toList();
    list.sort(
      (a, b) => s.sort == TaskSort.priority
          ? a.priority.compareTo(b.priority)
          : a.dueDate.compareTo(b.dueDate),
    );
    return s.copyWith(visibleTasks: list);
  }
}
