import 'package:flutter/material.dart';
import '../models/medicine.dart';
import '../models/reminder.dart';
import '../services/database_service.dart';
import '../services/firestore_service.dart';
import '../services/notification_service.dart';
import '../utils/constants.dart';

class MedicineProvider extends ChangeNotifier {
  final DatabaseService _dbService = DatabaseService();
  final FirestoreService _firestoreService = FirestoreService();
  final NotificationService _notificationService = NotificationService();

  List<Medicine> _medicines = [];
  List<Reminder> _reminders = [];
  List<Reminder> _todayReminders = [];
  bool _isLoading = false;
  String? _errorMessage;
  String _searchQuery = '';

  List<Medicine> get medicines => _searchQuery.isEmpty
      ? _medicines
      : _medicines
          .where(
              (m) => m.name.toLowerCase().contains(_searchQuery.toLowerCase()))
          .toList();
  List<Reminder> get reminders => _reminders;
  List<Reminder> get todayReminders => _todayReminders;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  int get totalMedicines => _medicines.length;
  int get todayRemindersCount => _todayReminders.length;

  List<Medicine> get lowStockMedicines =>
      _medicines.where((m) => m.isLowStock()).toList();

  List<Medicine> get expiringSoonMedicines =>
      _medicines.where((m) => m.isExpiringSoon() || m.isExpired()).toList();

  void setSearchQuery(String query) {
    _searchQuery = query;
    notifyListeners();
  }

  Future<void> loadMedicines(String userId) async {
    _isLoading = true;
    notifyListeners();

    try {
      _medicines = await _dbService.getMedicines(userId);
      _reminders = await _dbService.getReminders(userId);
      _todayReminders = await _dbService.getTodayReminders(userId);
      _errorMessage = null;
    } catch (e) {
      _errorMessage = 'Failed to load medicines: $e';
    }

    _isLoading = false;
    notifyListeners();
  }

  Future<Medicine?> getMedicineById(int id) async {
    return await _dbService.getMedicineById(id);
  }

  Future<bool> addMedicine(Medicine medicine,
      {int? reminderHour, int? reminderMinute}) async {
    _isLoading = true;
    notifyListeners();

    try {
      // Save to local DB
      final localId = await _dbService.insertMedicine(medicine);

      // Sync to Firestore
      String firebaseId = '';
      try {
        firebaseId =
            await _firestoreService.syncMedicine(medicine.copyWith(id: localId));
        await _dbService.updateMedicineFirebaseId(localId, firebaseId);
      } catch (e) {
        // Firestore sync failed, but local save succeeded
        debugPrint('Firestore sync failed: $e');
      }

      // Create reminder if enabled
      if (medicine.reminderEnabled &&
          reminderHour != null &&
          reminderMinute != null) {
        final reminder = Reminder(
          medicineId: localId,
          medicineName: medicine.name,
          hour: reminderHour,
          minute: reminderMinute,
          userId: medicine.userId,
        );

        final reminderId = await _dbService.insertReminder(reminder);

        // Schedule notification
        await _notificationService.scheduleReminder(
          id: reminderId,
          medicineName: medicine.name,
          dosage: medicine.dosage,
          timing: medicine.timing,
          hour: reminderHour,
          minute: reminderMinute,
        );

        // Sync reminder to Firestore
        try {
          final reminderFirebaseId = await _firestoreService
              .syncReminder(reminder.copyWith(id: reminderId));
          await _dbService.updateReminderFirebaseId(
              reminderId, reminderFirebaseId);
        } catch (e) {
          debugPrint('Reminder Firestore sync failed: $e');
        }
      }

      // Reload data
      await loadMedicines(medicine.userId);
      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _errorMessage = 'Failed to add medicine: $e';
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  Future<bool> updateMedicine(Medicine medicine,
      {int? reminderHour, int? reminderMinute}) async {
    _isLoading = true;
    notifyListeners();

    try {
      // Update local DB
      await _dbService.updateMedicine(medicine);

      // Sync to Firestore
      try {
        final firebaseId = await _firestoreService.syncMedicine(medicine);
        if (medicine.firebaseId.isEmpty) {
          await _dbService.updateMedicineFirebaseId(medicine.id!, firebaseId);
        }
      } catch (e) {
        debugPrint('Firestore sync failed: $e');
      }

      // Handle reminder
      if (medicine.reminderEnabled &&
          reminderHour != null &&
          reminderMinute != null) {
        // Delete old reminders for this medicine
        final oldReminders =
            await _dbService.getRemindersByMedicineId(medicine.id!);
        for (final r in oldReminders) {
          await _notificationService.cancelReminder(r.id!);
          if (r.firebaseId.isNotEmpty) {
            try {
              await _firestoreService.deleteReminder(r.firebaseId);
            } catch (e) {
              debugPrint('Failed to delete old reminder from Firestore: $e');
            }
          }
        }
        await _dbService.deleteRemindersByMedicineId(medicine.id!);

        // Create new reminder
        final reminder = Reminder(
          medicineId: medicine.id!,
          medicineName: medicine.name,
          hour: reminderHour,
          minute: reminderMinute,
          userId: medicine.userId,
        );

        final reminderId = await _dbService.insertReminder(reminder);

        await _notificationService.scheduleReminder(
          id: reminderId,
          medicineName: medicine.name,
          dosage: medicine.dosage,
          timing: medicine.timing,
          hour: reminderHour,
          minute: reminderMinute,
        );

        try {
          final reminderFirebaseId = await _firestoreService
              .syncReminder(reminder.copyWith(id: reminderId));
          await _dbService.updateReminderFirebaseId(
              reminderId, reminderFirebaseId);
        } catch (e) {
          debugPrint('Reminder Firestore sync failed: $e');
        }
      } else if (!medicine.reminderEnabled) {
        // Remove all reminders for this medicine
        final oldReminders =
            await _dbService.getRemindersByMedicineId(medicine.id!);
        for (final r in oldReminders) {
          await _notificationService.cancelReminder(r.id!);
          if (r.firebaseId.isNotEmpty) {
            try {
              await _firestoreService.deleteReminder(r.firebaseId);
            } catch (e) {
              debugPrint('Failed to delete reminder from Firestore: $e');
            }
          }
        }
        await _dbService.deleteRemindersByMedicineId(medicine.id!);
      }

      await loadMedicines(medicine.userId);
      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _errorMessage = 'Failed to update medicine: $e';
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  Future<bool> deleteMedicine(int medicineId, String userId) async {
    _isLoading = true;
    notifyListeners();

    try {
      final medicine = await _dbService.getMedicineById(medicineId);
      if (medicine == null) {
        _isLoading = false;
        notifyListeners();
        return false;
      }

      // Cancel all reminders for this medicine
      final medicineReminders =
          await _dbService.getRemindersByMedicineId(medicineId);
      for (final r in medicineReminders) {
        await _notificationService.cancelReminder(r.id!);
        if (r.firebaseId.isNotEmpty) {
          try {
            await _firestoreService.deleteReminder(r.firebaseId);
          } catch (e) {
            debugPrint('Failed to delete reminder from Firestore: $e');
          }
        }
      }

      // Delete from local DB (cascades to reminders)
      await _dbService.deleteMedicine(medicineId);

      // Delete from Firestore
      if (medicine.firebaseId.isNotEmpty) {
        try {
          await _firestoreService.deleteMedicine(medicine.firebaseId);
        } catch (e) {
          debugPrint('Failed to delete from Firestore: $e');
        }
      }

      await loadMedicines(userId);
      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _errorMessage = 'Failed to delete medicine: $e';
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  Future<bool> deleteReminder(int reminderId, String userId) async {
    try {
      final reminder = await _dbService.getReminderById(reminderId);
      if (reminder == null) return false;

      await _notificationService.cancelReminder(reminderId);
      await _dbService.deleteReminder(reminderId);

      if (reminder.firebaseId.isNotEmpty) {
        try {
          await _firestoreService.deleteReminder(reminder.firebaseId);
        } catch (e) {
          debugPrint('Failed to delete reminder from Firestore: $e');
        }
      }

      await loadMedicines(userId);
      return true;
    } catch (e) {
      _errorMessage = 'Failed to delete reminder: $e';
      notifyListeners();
      return false;
    }
  }

  Future<void> decrementMedicineQuantity(
      int medicineId, String userId) async {
    try {
      final medicine = await _dbService.getMedicineById(medicineId);
      if (medicine == null || medicine.quantity <= 0) return;

      final newQty = medicine.quantity - 1;
      await _dbService.updateMedicineQuantity(medicineId, newQty);

      // Sync to Firestore
      if (medicine.firebaseId.isNotEmpty) {
        try {
          await _firestoreService.updateMedicineQuantity(
              medicine.firebaseId, newQty);
        } catch (e) {
          debugPrint('Firestore quantity sync failed: $e');
        }
      }

      // Check and alert low stock
      if (newQty <= AppConstants.lowStockThreshold) {
        await _notificationService.showLowStockAlert(
            medicine.name, newQty);
      }

      await loadMedicines(userId);
    } catch (e) {
      debugPrint('Failed to decrement quantity: $e');
    }
  }

  Future<List<Reminder>> getRemindersForMedicine(int medicineId) async {
    return await _dbService.getRemindersByMedicineId(medicineId);
  }
}
