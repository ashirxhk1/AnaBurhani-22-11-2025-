class Task {
  final String id;
  final String title;
  final String description;
  final String assignedByMurshidId;
  final List<String> assignedToMureedIds;
  final String frequency; // daily/weekly/monthly
  final DateTime startDate;
  final DateTime? endDate;

  Task({
    required this.id,
    required this.title,
    required this.description,
    required this.assignedByMurshidId,
    required this.assignedToMureedIds,
    required this.frequency,
    required this.startDate,
    this.endDate,
  });

  Map<String, dynamic> toMap() => {
        'title': title,
        'description': description,
        'assignedByMurshidId': assignedByMurshidId,
        'assignedToMureedIds': assignedToMureedIds,
        'frequency': frequency,
        'startDate': startDate.toIso8601String(),
        'endDate': endDate?.toIso8601String(),
      };

  static Task fromMap(Map<String, dynamic> map, String id) {
    return Task(
      id: id,
      title: map['title'],
      description: map['description'],
      assignedByMurshidId: map['assignedByMurshidId'],
      assignedToMureedIds: List<String>.from(map['assignedToMureedIds']),
      frequency: map['frequency'],
      startDate: DateTime.parse(map['startDate']),
      endDate: map['endDate'] != null ? DateTime.parse(map['endDate']) : null,
    );
  }
}
