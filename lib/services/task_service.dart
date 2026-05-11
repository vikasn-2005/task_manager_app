import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/task_model.dart';

class TaskService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;
  final String _collection = 'tasks';

  // Real-time stream of user's tasks
  Stream<List<Task>> getTasksStream(String userId) {
    return _db
        .collection(_collection)
        .where('userId', isEqualTo: userId)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snap) =>
        snap.docs.map((doc) => Task.fromDocument(doc)).toList());
  }

  // Add
  Future<void> addTask(Task task) async {
    await _db.collection(_collection).add(task.toMap());
  }

  // Update
  Future<void> updateTask(Task task) async {
    await _db.collection(_collection).doc(task.id).update(task.toMap());
  }

  // Delete
  Future<void> deleteTask(String taskId) async {
    await _db.collection(_collection).doc(taskId).delete();
  }

  // Toggle complete/pending
  Future<void> toggleTaskStatus(Task task) async {
    final newStatus =
    task.isCompleted ? TaskStatus.pending : TaskStatus.completed;
    await _db
        .collection(_collection)
        .doc(task.id)
        .update({'status': newStatus.name});
  }
}
