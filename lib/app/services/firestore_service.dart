import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/task_model.dart';

class FirestoreService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;
  final String _collection = 'tasks';

  // CREATE
  Future<void> addTask(TaskModel task) async {
    await _db.collection(_collection).add(task.toMap());
  }

  // READ - stream all task milik user
  Stream<List<TaskModel>> getTasks(String userId) {
    return _db
        .collection(_collection)
        .where('user_id', isEqualTo: userId)
        .orderBy('created_at', descending: true)
        .snapshots()
        .map((snap) => snap.docs
            .map((doc) => TaskModel.fromMap(doc.data(), doc.id))
            .toList());
  }

  // UPDATE
  Future<void> updateTask(String id, Map<String, dynamic> data) async {
    await _db.collection(_collection).doc(id).update(data);
  }

  // DELETE
  Future<void> deleteTask(String id) async {
    await _db.collection(_collection).doc(id).delete();
  }
}