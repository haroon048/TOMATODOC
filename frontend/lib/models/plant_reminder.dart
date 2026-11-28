class PlantReminder {
  final String id;
  final String plantId;
  final String recordId;
  final DateTime dueDate;
  final String note;
  final DateTime createdAt;

  PlantReminder({
    required this.id,
    required this.plantId,
    required this.recordId,
    required this.dueDate,
    required this.note,
    required this.createdAt,
  });

  static DateTime dueDateFor(DateTime from, int days) =>
      from.add(Duration(days: days));

  int get notificationId {
    final numeric = int.tryParse(id);
    if (numeric != null) return numeric % 2147483647;
    var value = 0;
    for (final unit in id.codeUnits) {
      value = (value * 31 + unit) & 0x7fffffff;
    }
    return value;
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'plantId': plantId,
        'recordId': recordId,
        'dueDate': dueDate.toIso8601String(),
        'note': note,
        'createdAt': createdAt.toIso8601String(),
      };

  factory PlantReminder.fromJson(Map<String, dynamic> json) =>
      PlantReminder(
        id: json['id'] ?? '',
        plantId: json['plantId'] ?? '',
        recordId: json['recordId'] ?? '',
        dueDate: DateTime.tryParse(json['dueDate'] ?? '') ?? DateTime.now(),
        note: json['note'] ?? '',
        createdAt:
            DateTime.tryParse(json['createdAt'] ?? '') ?? DateTime.now(),
      );
}
