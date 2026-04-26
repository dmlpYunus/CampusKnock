class AppConstants {
  static const String appName = 'CampusKnock';
  static const String appVersion = '1.0.0';

  // Firestore collections
  static const String usersCollection = 'users';
  static const String studentsCollection = 'students';
  static const String instructorsCollection = 'instructors';
  static const String departmentsCollection = 'departments';
  static const String appointmentsCollection = 'appointments';
  static const String notificationsCollection = 'notifications';
  static const String rejectionReasonsCollection = 'rejectionReasons';
  static const String logsCollection = 'logs';
  static const String settingsCollection = 'settings';
  static const String globalSettingsDoc = 'global';

  // Appointment
  static const int slotDurationMinutes = 30;
  static const int defaultMaxActiveAppointments = 2;
  static const int defaultResponseDeadlineHours = 24;
  static const int pastAppointmentsMonths = 6;

  // File upload limits
  static const int maxFileSizeMb = 25;

  // Password policy
  static const int minPasswordLength = 8;

  // Date format
  static const String dateFormat = 'dd.MM.yyyy';
  static const String timeFormat = 'HH:mm';
  static const String dateTimeFormat = 'dd.MM.yyyy HH:mm';
}
