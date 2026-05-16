class Reminder {
  final int? id;
  final int medicineId;
  final String medicineName;
  final int hour;
  final int minute;
  final bool isEnabled;
  final String daysOfWeek;
  final DateTime createdAt;
  final String userId;
  final String firebaseId;

  Reminder({
    this.id,
    required this.medicineId,
    required this.medicineName,
    required this.hour,
    required this.minute,
    this.isEnabled = true,
    this.daysOfWeek = '1,2,3,4,5,6,7',
    DateTime? createdAt,
    required this.userId,
    this.firebaseId = '',
  }) : createdAt = createdAt ?? DateTime.now();

  String getFormattedTime() {
    final h = hour > 12 ? hour - 12 : (hour == 0 ? 12 : hour);
    final amPm = hour >= 12 ? 'PM' : 'AM';
    return '${h.toString().padLeft(2, '0')}:${minute.toString().padLeft(2, '0')} $amPm';
  }

  List<int> getDaysList() =>
      daysOfWeek.split(',').map((e) => int.tryParse(e) ?? 0).toList();

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'medicineId': medicineId,
      'medicineName': medicineName,
      'hour': hour,
      'minute': minute,
      'isEnabled': isEnabled ? 1 : 0,
      'daysOfWeek': daysOfWeek,
      'createdAt': createdAt.millisecondsSinceEpoch,
      'userId': userId,
      'firebaseId': firebaseId,
    };
  }

  factory Reminder.fromMap(Map<String, dynamic> map) {
    return Reminder(
      id: map['id'] as int?,
      medicineId: map['medicineId'] as int,
      medicineName: map['medicineName'] as String,
      hour: map['hour'] as int,
      minute: map['minute'] as int,
      isEnabled: (map['isEnabled'] as int?) == 1,
      daysOfWeek: map['daysOfWeek'] as String? ?? '1,2,3,4,5,6,7',
      createdAt:
          DateTime.fromMillisecondsSinceEpoch(map['createdAt'] as int),
      userId: map['userId'] as String,
      firebaseId: map['firebaseId'] as String? ?? '',
    );
  }

  Map<String, dynamic> toFirestoreMap() {
    return {
      'medicineId': medicineId,
      'medicineName': medicineName,
      'hour': hour,
      'minute': minute,
      'isEnabled': isEnabled,
      'daysOfWeek': daysOfWeek,
      'createdAt': createdAt.millisecondsSinceEpoch,
      'userId': userId,
    };
  }

  factory Reminder.fromFirestore(Map<String, dynamic> map, String docId) {
    return Reminder(
      medicineId: (map['medicineId'] as num?)?.toInt() ?? 0,
      medicineName: map['medicineName'] as String? ?? '',
      hour: (map['hour'] as num?)?.toInt() ?? 0,
      minute: (map['minute'] as num?)?.toInt() ?? 0,
      isEnabled: map['isEnabled'] as bool? ?? true,
      daysOfWeek: map['daysOfWeek'] as String? ?? '1,2,3,4,5,6,7',
      createdAt: DateTime.fromMillisecondsSinceEpoch(
          (map['createdAt'] as num?)?.toInt() ?? 0),
      userId: map['userId'] as String? ?? '',
      firebaseId: docId,
    );
  }

  Reminder copyWith({
    int? id,
    int? medicineId,
    String? medicineName,
    int? hour,
    int? minute,
    bool? isEnabled,
    String? daysOfWeek,
    DateTime? createdAt,
    String? userId,
    String? firebaseId,
  }) {
    return Reminder(
      id: id ?? this.id,
      medicineId: medicineId ?? this.medicineId,
      medicineName: medicineName ?? this.medicineName,
      hour: hour ?? this.hour,
      minute: minute ?? this.minute,
      isEnabled: isEnabled ?? this.isEnabled,
      daysOfWeek: daysOfWeek ?? this.daysOfWeek,
      createdAt: createdAt ?? this.createdAt,
      userId: userId ?? this.userId,
      firebaseId: firebaseId ?? this.firebaseId,
    );
  }

  @override
  String toString() {
    return 'Reminder(id: $id, medicineName: $medicineName, time: ${getFormattedTime()})';
  }
}
