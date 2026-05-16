import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/medicine.dart';
import '../models/reminder.dart';
import '../utils/constants.dart';

class FirestoreService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  // ================= USER =================

  Future<void> createUserDocument(String userId, String email) async {
    await _db.collection(AppConstants.collectionUsers).doc(userId).set({
      'email': email,
      'createdAt': DateTime.now().millisecondsSinceEpoch,
    });
  }

  // ================= MEDICINES =================

  /// Sync a medicine to Firestore. Returns the document ID.
  Future<String> syncMedicine(Medicine medicine) async {
    final docId = _generateMedicineDocId(medicine.name);

    if (medicine.firebaseId.isNotEmpty) {
      // Update existing document
      await _db
          .collection(AppConstants.collectionMedicines)
          .doc(medicine.firebaseId)
          .update(medicine.toFirestoreMap());
      return medicine.firebaseId;
    } else {
      // Create new document
      await _db
          .collection(AppConstants.collectionMedicines)
          .doc(docId)
          .set(medicine.toFirestoreMap());
      return docId;
    }
  }

  Future<void> updateMedicineQuantity(
      String firebaseId, int newQuantity) async {
    if (firebaseId.isEmpty) return;
    await _db
        .collection(AppConstants.collectionMedicines)
        .doc(firebaseId)
        .update({
      'quantity': newQuantity,
      'updatedAt': DateTime.now().millisecondsSinceEpoch,
    });
  }

  Future<void> deleteMedicine(String firebaseId) async {
    if (firebaseId.isEmpty) return;
    await _db
        .collection(AppConstants.collectionMedicines)
        .doc(firebaseId)
        .delete();
  }

  Future<List<Medicine>> getMedicines(String userId) async {
    final snapshot = await _db
        .collection(AppConstants.collectionMedicines)
        .where('userId', isEqualTo: userId)
        .get();

    return snapshot.docs
        .map((doc) => Medicine.fromFirestore(doc.data(), doc.id))
        .toList();
  }

  // ================= REMINDERS =================

  /// Sync a reminder to Firestore. Returns the document ID.
  Future<String> syncReminder(Reminder reminder) async {
    final docId = _generateReminderDocId(
        reminder.medicineName, reminder.hour, reminder.minute);

    if (reminder.firebaseId.isNotEmpty) {
      await _db
          .collection(AppConstants.collectionReminders)
          .doc(reminder.firebaseId)
          .update(reminder.toFirestoreMap());
      return reminder.firebaseId;
    } else {
      await _db
          .collection(AppConstants.collectionReminders)
          .doc(docId)
          .set(reminder.toFirestoreMap());
      return docId;
    }
  }

  Future<void> deleteReminder(String firebaseId) async {
    if (firebaseId.isEmpty) return;
    await _db
        .collection(AppConstants.collectionReminders)
        .doc(firebaseId)
        .delete();
  }

  Future<void> deleteRemindersByMedicineName(
      String userId, String medicineName) async {
    final snapshot = await _db
        .collection(AppConstants.collectionReminders)
        .where('userId', isEqualTo: userId)
        .where('medicineName', isEqualTo: medicineName)
        .get();

    for (final doc in snapshot.docs) {
      await doc.reference.delete();
    }
  }

  Future<List<Reminder>> getReminders(String userId) async {
    final snapshot = await _db
        .collection(AppConstants.collectionReminders)
        .where('userId', isEqualTo: userId)
        .get();

    return snapshot.docs
        .map((doc) => Reminder.fromFirestore(doc.data(), doc.id))
        .toList();
  }

  // ================= HELPERS =================

  String _generateMedicineDocId(String name) {
    final cleanName = name
        .replaceAll(RegExp(r'[^a-zA-Z0-9]'), '_')
        .substring(0, name.length > 30 ? 30 : name.length);
    return '${cleanName}_${DateTime.now().millisecondsSinceEpoch}';
  }

  String _generateReminderDocId(String medicineName, int hour, int minute) {
    final cleanName = medicineName
        .replaceAll(RegExp(r'[^a-zA-Z0-9]'), '_')
        .substring(
            0, medicineName.length > 30 ? 30 : medicineName.length);
    final timeStr =
        '${hour.toString().padLeft(2, '0')}-${minute.toString().padLeft(2, '0')}';
    return '${cleanName}_${timeStr}_${DateTime.now().millisecondsSinceEpoch}';
  }
}
