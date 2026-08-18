import 'package:hive_flutter/hive_flutter.dart';
import '../../models/task.dart';

class LocalStore {
  static const boxName = 'tasks_box';
  late Box box;

  Future<void> init() async {
    await Hive.initFlutter();
    box = await Hive.openBox(boxName);
  }

  List<Task> readAll() => box.values
      .map((e) => Task.fromJson(Map<String, dynamic>.from(e as Map)))
      .toList();

  Future<void> put(Task task) => box.put(task.id, task.toJson());

  Future<void> delete(String id) => box.delete(id);

  Future<void> replaceAll(List<Task> tasks) async {
    await box.clear();
    for (final task in tasks) {
      await put(task);
    }
  }
}
