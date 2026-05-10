// lib/services/firestore_service.dart
import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/task_model.dart';

class FirestoreService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  CollectionReference<Map<String, dynamic>> _tasksRef(String uid) =>
      _db.collection('users').doc(uid).collection('tasks');

  Stream<List<TaskModel>> getTasks(String uid) {
    return _tasksRef(uid)
        .orderBy('dueDate', descending: false)
        .snapshots()
        .map((s) => s.docs.map((d) => TaskModel.fromMap(d.id, d.data())).toList());
  }

  Future<void> addTask(String uid, TaskModel task) async {
    try {
      await _tasksRef(uid).add(task.toMap());
    } catch (e) {
      throw 'Failed to add task. Please try again.';
    }
  }

  Future<void> updateTask(String uid, TaskModel task) async {
    try {
      await _tasksRef(uid).doc(task.id).update(task.toMap());
    } catch (e) {
      throw 'Failed to update task. Please try again.';
    }
  }

  Future<void> deleteTask(String uid, String taskId) async {
    try {
      await _tasksRef(uid).doc(taskId).delete();
    } catch (e) {
      throw 'Failed to delete task. Please try again.';
    }
  }

  Future<void> toggleComplete(String uid, String taskId, bool isCompleted) async {
    try {
      await _tasksRef(uid).doc(taskId).update({'status': isCompleted ? 'completed' : 'pending'});
    } catch (e) {
      throw 'Failed to update task status.';
    }
  }
}
