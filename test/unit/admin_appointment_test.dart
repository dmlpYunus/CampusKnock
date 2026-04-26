// Tests verifying:
//   Issue #1 — Admin can create appointments (datasource-level; Firestore rules
//              are verified separately via the emulator / CI).
//   Issue #2 — Department name is correctly retrieved and localised when
//              displaying the instructor's department on the student side.

import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:campusknock/data/datasources/appointment_datasource.dart';
import 'package:campusknock/data/datasources/department_datasource.dart';
import 'package:campusknock/data/models/appointment_model.dart';

// ─── helpers ──────────────────────────────────────────────────────────────────

AppointmentModel _pendingAppt({
  String studentId = 'student-1',
  String departmentId = 'dept-1',
}) =>
    AppointmentModel(
      id: '',
      studentId: studentId,
      instructorId: 'instructor-1',
      departmentId: departmentId,
      slotDate: '01.01.2050',
      startTime: '10:00',
      endTime: '10:30',
      status: AppointmentStatus.pending,
    );

Future<void> _seedDepartment(
  FakeFirebaseFirestore db, {
  String id = 'dept-1',
  String nameTr = 'Bilgisayar Mühendisliği',
  String nameEn = 'Computer Engineering',
}) async {
  await db.collection('departments').doc(id).set({
    'name': {'tr': nameTr, 'en': nameEn},
    'createdBy': 'admin-1',
  });
}

// ─────────────────────────────────────────────────────────────────────────────

void main() {
  // ─── Issue #1 — Admin appointment creation ──────────────────────────────────

  group('Admin appointment creation (AppointmentDatasource)', () {
    late FakeFirebaseFirestore fake;
    late AppointmentDatasource datasource;

    setUp(() {
      fake = FakeFirebaseFirestore();
      datasource = AppointmentDatasource(fake);
    });

    test('createAppointment persists document with correct studentId', () async {
      // Represents an admin creating an appointment on behalf of a student.
      // The Firestore rule fix ensures isAdmin() is allowed; here we verify
      // the write itself is correctly formed.
      final appt = _pendingAppt(studentId: 'student-99');
      final result = await datasource.createAppointment(appt);

      expect(result.id, isNotEmpty);

      final doc = await fake.collection('appointments').doc(result.id).get();
      expect(doc.exists, isTrue);
      expect(doc.data()!['studentId'], 'student-99');
      expect(doc.data()!['status'], 'pending');
    });

    test('createAppointment stores departmentId from the appointment model',
        () async {
      final appt = _pendingAppt(departmentId: 'dept-xyz');
      final result = await datasource.createAppointment(appt);
      final doc = await fake.collection('appointments').doc(result.id).get();
      expect(doc.data()!['departmentId'], 'dept-xyz');
    });

    test('createAppointment returns model with a non-empty Firestore id',
        () async {
      final result = await datasource.createAppointment(_pendingAppt());
      expect(result.id, isNotEmpty);
    });

    test('instructorId and slotDate are stored correctly', () async {
      const appt = AppointmentModel(
        id: '',
        studentId: 's1',
        instructorId: 'inst-XY',
        departmentId: 'dept-1',
        slotDate: '15.06.2050',
        startTime: '14:00',
        endTime: '14:30',
        status: AppointmentStatus.pending,
      );
      final result = await datasource.createAppointment(appt);
      final doc = await fake.collection('appointments').doc(result.id).get();
      expect(doc.data()!['instructorId'], 'inst-XY');
      expect(doc.data()!['slotDate'], '15.06.2050');
    });
  });

  // ─── Issue #2 — Department lookup for student appointment detail ─────────────

  group('Department lookup (DepartmentDatasource)', () {
    late FakeFirebaseFirestore fake;
    late DepartmentDatasource datasource;

    setUp(() async {
      fake = FakeFirebaseFirestore();
      datasource = DepartmentDatasource(fake);
      await _seedDepartment(fake);
    });

    test('getDepartment returns correct department for a known id', () async {
      final dept = await datasource.getDepartment('dept-1');
      expect(dept, isNotNull);
      expect(dept!.id, 'dept-1');
      expect(dept.name.tr, 'Bilgisayar Mühendisliği');
      expect(dept.name.en, 'Computer Engineering');
    });

    test('getDepartment returns null for an unknown id', () async {
      final dept = await datasource.getDepartment('nonexistent');
      expect(dept, isNull);
    });

    test('LocalizedString.localized returns Turkish name for "tr"', () async {
      final dept = await datasource.getDepartment('dept-1');
      expect(dept!.name.localized('tr'), 'Bilgisayar Mühendisliği');
    });

    test('LocalizedString.localized returns English name for "en"', () async {
      final dept = await datasource.getDepartment('dept-1');
      expect(dept!.name.localized('en'), 'Computer Engineering');
    });

    test('LocalizedString.localized falls back to TR for unknown locale codes',
        () async {
      final dept = await datasource.getDepartment('dept-1');
      // localized(x) where x != 'en' returns the Turkish string
      expect(dept!.name.localized('fr'), 'Bilgisayar Mühendisliği');
    });

    test('appointment.departmentId resolves to the correct department',
        () async {
      await _seedDepartment(fake,
          id: 'dept-2',
          nameTr: 'Elektrik Mühendisliği',
          nameEn: 'Electrical Engineering');

      final appt = _pendingAppt(departmentId: 'dept-2');
      final dept = await datasource.getDepartment(appt.departmentId);

      expect(dept, isNotNull);
      expect(dept!.name.localized('tr'), 'Elektrik Mühendisliği');
      expect(dept.name.localized('en'), 'Electrical Engineering');
    });
  });
}
