import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../data/repositories/auth_repository.dart';
import '../../../data/repositories/user_repository.dart';
import '../../../data/repositories/appointment_repository.dart';
import '../../../data/repositories/instructor_repository.dart';
import '../../../data/repositories/student_repository.dart';
import '../../../data/repositories/notification_repository.dart';
import '../../../data/repositories/department_repository.dart';
import '../../../data/repositories/settings_repository.dart';
import '../../../data/repositories/zoom_repository.dart';
import '../../../data/repositories/log_repository.dart';
import 'datasource_providers.dart';

final logRepositoryProvider = Provider<LogRepository>(
  (ref) => LogRepository(ref.watch(logDatasourceProvider)),
);

final authRepositoryProvider = Provider<AuthRepository>(
  (ref) => AuthRepository(
    authDatasource: ref.watch(authDatasourceProvider),
    userDatasource: ref.watch(userDatasourceProvider),
    studentDatasource: ref.watch(studentDatasourceProvider),
    logRepository: ref.watch(logRepositoryProvider),
  ),
);

final userRepositoryProvider = Provider<UserRepository>(
  (ref) => UserRepository(ref.watch(userDatasourceProvider)),
);

final appointmentRepositoryProvider = Provider<AppointmentRepository>(
  (ref) => AppointmentRepository(ref.watch(appointmentDatasourceProvider)),
);

final instructorRepositoryProvider = Provider<InstructorRepository>(
  (ref) => InstructorRepository(
    instructorDatasource: ref.watch(instructorDatasourceProvider),
    userDatasource: ref.watch(userDatasourceProvider),
  ),
);

final notificationRepositoryProvider = Provider<NotificationRepository>(
  (ref) => NotificationRepository(
    ref.watch(notificationDatasourceProvider),
    ref.watch(userDatasourceProvider),
  ),
);

final departmentRepositoryProvider = Provider<DepartmentRepository>(
  (ref) => DepartmentRepository(ref.watch(departmentDatasourceProvider)),
);

final settingsRepositoryProvider = Provider<SettingsRepository>(
  (ref) => SettingsRepository(ref.watch(settingsDatasourceProvider)),
);

final zoomRepositoryProvider = Provider<ZoomRepository>(
  (ref) => ZoomRepository(ref.watch(zoomDatasourceProvider)),
);

final studentRepositoryProvider = Provider<StudentRepository>(
  (ref) => StudentRepository(ref.watch(studentDatasourceProvider)),
);
