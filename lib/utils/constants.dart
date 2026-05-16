class AppConstants {
  AppConstants._();

  // Notification
  static const notificationChannelId = 'medicine_reminder_channel';
  static const notificationChannelName = 'Medicine Reminders';
  static const notificationChannelDesc = 'Notifications for medicine reminders';

  // SharedPreferences keys
  static const prefsName = 'MedicineReminderPrefs';
  static const prefUserId = 'user_id';
  static const prefUserEmail = 'user_email';
  static const prefIsLoggedIn = 'is_logged_in';

  // Firebase Collections
  static const collectionUsers = 'users';
  static const collectionMedicines = 'medicines';
  static const collectionReminders = 'reminders';

  // Thresholds
  static const lowStockThreshold = 5;
  static const expiryWarningDays = 7;

  // Date Formats
  static const dateFormat = 'dd MMM yyyy';
  static const timeFormat12H = 'hh:mm a';
  static const dateTimeFormat = 'dd MMM yyyy, hh:mm a';

  // Frequency Options
  static const frequencyOptions = [
    'Once daily',
    'Twice daily',
    'Thrice daily',
    'As needed',
  ];

  // Timing Options
  static const timingOptions = [
    'Before meals',
    'After meals',
    'Morning',
    'Afternoon',
    'Night',
  ];
}
