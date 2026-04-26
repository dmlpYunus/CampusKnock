import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../data/datasources/auth_datasource.dart';
import '../../../data/datasources/user_datasource.dart';
import '../../../data/datasources/student_datasource.dart';
import '../../../data/datasources/instructor_datasource.dart';
import '../../../data/datasources/appointment_datasource.dart';
import '../../../data/datasources/notification_datasource.dart';
import '../../../data/datasources/department_datasource.dart';
import '../../../data/datasources/settings_datasource.dart';
import '../../../data/datasources/zoom_datasource.dart';
import '../../../data/datasources/log_datasource.dart';
import 'firebase_providers.dart';

final authDatasourceProvider = Provider<AuthDatasource>(
  (ref) => AuthDatasource(ref.watch(firebaseAuthProvider)),
);

final userDatasourceProvider = Provider<UserDatasource>(
  (ref) => UserDatasource(ref.watch(firestoreProvider)),
);

final studentDatasourceProvider = Provider<StudentDatasource>(
  (ref) => StudentDatasource(ref.watch(firestoreProvider)),
);

final instructorDatasourceProvider = Provider<InstructorDatasource>(
  (ref) => InstructorDatasource(ref.watch(firestoreProvider)),
);

final appointmentDatasourceProvider = Provider<AppointmentDatasource>(
  (ref) => AppointmentDatasource(ref.watch(firestoreProvider)),
);

final notificationDatasourceProvider = Provider<NotificationDatasource>(
  (ref) => NotificationDatasource(ref.watch(firestoreProvider)),
);

final departmentDatasourceProvider = Provider<DepartmentDatasource>(
  (ref) => DepartmentDatasource(ref.watch(firestoreProvider)),
);

final settingsDatasourceProvider = Provider<SettingsDatasource>(
  (ref) => SettingsDatasource(ref.watch(firestoreProvider)),
);

final zoomDatasourceProvider = Provider<ZoomDatasource>(
  (ref) => ZoomDatasource(ref.watch(dioProvider)),
);

final logDatasourceProvider = Provider<LogDatasource>(
  (ref) => LogDatasource(ref.watch(firestoreProvider)),
);
