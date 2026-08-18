import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../../models/task.dart';

class FirestoreDataSource {
  final FirebaseFirestore firestore;
  final FirebaseAuth auth;

  FirestoreDataSource({
    FirebaseFirestore? firestore,
    FirebaseAuth? auth,
  })  : firestore = firestore ?? FirebaseFirestore.instance,
        auth = auth ?? FirebaseAuth.instance;

  CollectionReference<Map<String, dynamic>> get _tasks =>
      firestore.collection('tasks');

  Future<List<Task>> fetchTasks() async {
    final user = auth.currentUser;
    if (user == null) return [];

    final snapshot = await _tasks
        .where('userId', isEqualTo: user.uid)
        .get();

    return snapshot.docs
        .map((doc) => Task.fromJson({
      ...doc.data(),
      'id': doc.id,
    }))
        .toList();
  }

  Future<void> upsert(Task task) async {
    final user = auth.currentUser;
    if (user == null) {
      throw Exception('User is not logged in');
    }

    await _tasks.doc(task.id).set(
      {
        ...task.toJson(includeSync: false),
        'userId': user.uid,
        'updatedAt': FieldValue.serverTimestamp(),
      },
      SetOptions(merge: true),
    );
  }

  Future<void> delete(String id) async {
    final user = auth.currentUser;
    if (user == null) return;

    await _tasks.doc(id).delete();
  }
}
