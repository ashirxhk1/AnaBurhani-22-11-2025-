import 'package:cloud_firestore/cloud_firestore.dart';

import '../../models/task.dart';
import '../../models/task_completion.dart';

class TaskService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  CollectionReference get _tasks => _firestore.collection('tasks');

  CollectionReference get _completions =>
      _firestore.collection('task_completions');

  // Create a new task
  Future<void> createTask(Task task) async {
    await _tasks.add(task.toMap());
  }

  // Get all tasks assigned to a specific mureed
  Stream<List<Task>> getTasksForMureed(String mureedId) {
    return _tasks
        .where('assignedToMureedIds', arrayContains: mureedId)
        .snapshots()
        .map((snap) => snap.docs
            .map((d) => Task.fromMap(d.data() as Map<String, dynamic>, d.id))
            .toList());
  }

  // Get tasks assigned by a Murshid
  Stream<List<Task>> getTasksAssignedByMurshid(String murshidId) {
    return _tasks
        .where('assignedByMurshidId', isEqualTo: murshidId)
        .snapshots()
        .map((snap) => snap.docs
            .map((d) => Task.fromMap(d.data() as Map<String, dynamic>, d.id))
            .toList());
  }

  // Update a task
  Future<void> updateTask(String taskId, Map<String, dynamic> updates) async {
    await _tasks.doc(taskId).update(updates);
  }

  // Delete a task
  Future<void> deleteTask(String taskId) async {
    await _tasks.doc(taskId).delete();
  }

  // Mark a task as completed (by mureed, for a specific date)
  Future<void> markTaskComplete({
    required String taskId,
    required String mureedId,
    required DateTime date,
  }) async {
    final id = '${taskId}_${mureedId}_${date.toIso8601String()}';

    await _completions.doc(id).set({
      'taskId': taskId,
      'mureedId': mureedId,
      'date': Timestamp.fromDate(date),
      'completed': true,
    });
  }

  // Unmark a completed task
  Future<void> unmarkTaskComplete({
    required String taskId,
    required String mureedId,
    required DateTime date,
  }) async {
    final id = '${taskId}_${mureedId}_${date.toIso8601String()}';
    await _completions.doc(id).delete();
  }

  // Get completion calendar for a mureed
  Stream<List<TaskCompletion>> getTaskCompletions(
      String taskId, String mureedId) {
    return _completions
        .where('taskId', isEqualTo: taskId)
        .where('mureedId', isEqualTo: mureedId)
        .snapshots()
        .map((snap) => snap.docs
            .map((doc) => TaskCompletion.fromMap(
                doc.data() as Map<String, dynamic>, doc.id))
            .toList());
  }

  // Does the mureed have task completed for a specific date?
  Future<bool> isTaskCompleted(
      String taskId, String mureedId, DateTime date) async {
    final id = '${taskId}_${mureedId}_${date.toIso8601String()}';

    final doc = await _completions.doc(id).get();
    return doc.exists;
  }
}
