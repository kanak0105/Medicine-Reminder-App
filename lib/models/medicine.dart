class Medicine {
  final int? id;
  final String name;
  final String dosage;
  final String frequency;
  final String timing;
  final int quantity;
  final DateTime expiryDate;
  final String notes;
  final bool reminderEnabled;
  final DateTime createdAt;
  final DateTime updatedAt;
  final String userId;
  final String firebaseId;

  Medicine({
    this.id,
    required this.name,
    required this.dosage,
    required this.frequency,
    required this.timing,
    required this.quantity,
    required this.expiryDate,
    this.notes = '',
    this.reminderEnabled = true,
    DateTime? createdAt,
    DateTime? updatedAt,
    required this.userId,
    this.firebaseId = '',
  })  : createdAt = createdAt ?? DateTime.now(),
        updatedAt = updatedAt ?? DateTime.now();

  bool isLowStock({int threshold = 5}) => quantity <= threshold;

  bool isExpiringSoon({int warningDays = 7}) {
    final daysUntil = expiryDate.difference(DateTime.now()).inDays;
    return daysUntil >= 0 && daysUntil <= warningDays;
  }

  bool isExpired() => expiryDate.isBefore(DateTime.now());

  /// Estimates days until stock runs out based on frequency
  int predictDaysUntilStockOut() {
    if (quantity <= 0) return 0;
    int dailyDosage;
    if (frequency.toLowerCase().contains('once')) {
      dailyDosage = 1;
    } else if (frequency.toLowerCase().contains('twice')) {
      dailyDosage = 2;
    } else if (frequency.toLowerCase().contains('thrice') ||
        frequency.toLowerCase().contains('three')) {
      dailyDosage = 3;
    } else {
      dailyDosage = 1;
    }
    return quantity ~/ dailyDosage;
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'dosage': dosage,
      'frequency': frequency,
      'timing': timing,
      'quantity': quantity,
      'expiryDate': expiryDate.millisecondsSinceEpoch,
      'notes': notes,
      'reminderEnabled': reminderEnabled ? 1 : 0,
      'createdAt': createdAt.millisecondsSinceEpoch,
      'updatedAt': updatedAt.millisecondsSinceEpoch,
      'userId': userId,
      'firebaseId': firebaseId,
    };
  }

  factory Medicine.fromMap(Map<String, dynamic> map) {
    return Medicine(
      id: map['id'] as int?,
      name: map['name'] as String,
      dosage: map['dosage'] as String,
      frequency: map['frequency'] as String,
      timing: map['timing'] as String,
      quantity: map['quantity'] as int,
      expiryDate:
          DateTime.fromMillisecondsSinceEpoch(map['expiryDate'] as int),
      notes: map['notes'] as String? ?? '',
      reminderEnabled: (map['reminderEnabled'] as int?) == 1,
      createdAt:
          DateTime.fromMillisecondsSinceEpoch(map['createdAt'] as int),
      updatedAt:
          DateTime.fromMillisecondsSinceEpoch(map['updatedAt'] as int),
      userId: map['userId'] as String,
      firebaseId: map['firebaseId'] as String? ?? '',
    );
  }

  Map<String, dynamic> toFirestoreMap() {
    return {
      'name': name,
      'dosage': dosage,
      'frequency': frequency,
      'timing': timing,
      'quantity': quantity,
      'expiryDate': expiryDate.millisecondsSinceEpoch,
      'notes': notes,
      'reminderEnabled': reminderEnabled,
      'createdAt': createdAt.millisecondsSinceEpoch,
      'updatedAt': updatedAt.millisecondsSinceEpoch,
      'userId': userId,
    };
  }

  factory Medicine.fromFirestore(Map<String, dynamic> map, String docId) {
    return Medicine(
      name: map['name'] as String? ?? '',
      dosage: map['dosage'] as String? ?? '',
      frequency: map['frequency'] as String? ?? '',
      timing: map['timing'] as String? ?? '',
      quantity: (map['quantity'] as num?)?.toInt() ?? 0,
      expiryDate: DateTime.fromMillisecondsSinceEpoch(
          (map['expiryDate'] as num?)?.toInt() ?? 0),
      notes: map['notes'] as String? ?? '',
      reminderEnabled: map['reminderEnabled'] as bool? ?? true,
      createdAt: DateTime.fromMillisecondsSinceEpoch(
          (map['createdAt'] as num?)?.toInt() ?? 0),
      updatedAt: DateTime.fromMillisecondsSinceEpoch(
          (map['updatedAt'] as num?)?.toInt() ?? 0),
      userId: map['userId'] as String? ?? '',
      firebaseId: docId,
    );
  }

  Medicine copyWith({
    int? id,
    String? name,
    String? dosage,
    String? frequency,
    String? timing,
    int? quantity,
    DateTime? expiryDate,
    String? notes,
    bool? reminderEnabled,
    DateTime? createdAt,
    DateTime? updatedAt,
    String? userId,
    String? firebaseId,
  }) {
    return Medicine(
      id: id ?? this.id,
      name: name ?? this.name,
      dosage: dosage ?? this.dosage,
      frequency: frequency ?? this.frequency,
      timing: timing ?? this.timing,
      quantity: quantity ?? this.quantity,
      expiryDate: expiryDate ?? this.expiryDate,
      notes: notes ?? this.notes,
      reminderEnabled: reminderEnabled ?? this.reminderEnabled,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      userId: userId ?? this.userId,
      firebaseId: firebaseId ?? this.firebaseId,
    );
  }

  @override
  String toString() {
    return 'Medicine(id: $id, name: $name, dosage: $dosage, quantity: $quantity)';
  }
}
