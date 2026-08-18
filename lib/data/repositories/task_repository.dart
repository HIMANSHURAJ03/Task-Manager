import 'package:connectivity_plus/connectivity_plus.dart';
import '../../models/task.dart';
import '../local/local_store.dart';
import '../remote/firestore_data_source.dart';

class TaskRepository {
  final LocalStore local;
  final FirestoreDataSource remote;
  final Connectivity connectivity;

  TaskRepository({
    required this.local,
    required this.remote,
    Connectivity? connectivity,
  }) : connectivity = connectivity ?? Connectivity();

  Future<List<Task>> load() async {
    final cached = local.readAll();
    try {
      if (await _online()) {
        final remoteTasks = await remote.fetchTasks();
        final merged = _merge(cached, remoteTasks);
        await local.replaceAll(merged);
        return merged;
      }
    } catch (_) {}
    return cached;
  }

  List<Task> _merge(List<Task> cached, List<Task> server) {
    final map = {for (final t in server) t.id: t};
    for (final t in cached) {
      if (t.isPendingSync || !map.containsKey(t.id)) map[t.id] = t;
    }
    return map.values.toList();
  }

  Future<void> save(Task task) async {
    await local.put(task);
    if (await _online()) {
      try {
        await remote.upsert(task);
        await local.put(task.copyWith(isPendingSync: false));
      } catch (_) {}
    }
  }

  Future<void> remove(Task task) async {
    await local.delete(task.id);
    if (await _online()) {
      try {
        await remote.delete(task.id);
      } catch (_) {}
    }
  }

  Future<void> sync() async {
    if (!await _online()) return;
    for (final task in local.readAll().where((t) => t.isPendingSync)) {
      try {
        await remote.upsert(task);
        await local.put(task.copyWith(isPendingSync: false));
      } catch (_) {}
    }
  }

  Future<bool> _online() async => (await connectivity.checkConnectivity()).any(
    (r) => r != ConnectivityResult.none,
  );
}
