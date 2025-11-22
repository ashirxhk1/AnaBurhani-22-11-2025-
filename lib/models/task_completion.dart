import 'package:cloud_firestore/cloud_firestore.dart';

class TaskCompletion {
  final String id;
  final String taskId;
  final String mureedId;
  final DateTime date;

  TaskCompletion({
    required this.id,
    required this.taskId,
    required this.mureedId,
    required this.date,
  });

  static TaskCompletion fromMap(Map<String, dynamic> map, String id) {
    return TaskCompletion(
      id: id,
      taskId: map['taskId'],
      mureedId: map['mureedId'],
      date: (map['date'] as Timestamp).toDate(),
    );
  }
}
