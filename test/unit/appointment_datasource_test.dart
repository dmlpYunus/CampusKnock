import 'package:flutter_test/flutter_test.dart';
import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:campusknock/data/datasources/appointment_datasource.dart';
import 'package:campusknock/data/models/appointment_model.dart';

void main() {
  late FakeFirebaseFirestore fakeFirestore;
  late AppointmentDatasource datasource;

  setUp(() {
    fakeFirestore = FakeFirebaseFirestore();
    datasource = AppointmentDatasource(fakeFirestore);
  });

  group('AppointmentDatasource (Fake Firestore)', () {
    test('createAppointment creates document and assigns id', () async {
      final now = DateTime.now();
      final app = AppointmentModel(
        id: '',
        studentId: 'student-1',
        instructorId: 'inst-1',
        departmentId: 'dept-1',
        slotDate: '10.05.2025',
        startTime: '10:00',
        endTime: '10:30',
        status: AppointmentStatus.pending,
        createdAt: now,
        updatedAt: now,
      );

      final result = await datasource.createAppointment(app);
      
      expect(result.id, isNotNull);
      expect(result.id, isNotEmpty);
      expect(result.studentId, 'student-1');
      
      // Verify in FakeFirestore
      final doc = await fakeFirestore.collection('appointments').doc(result.id).get();
      expect(doc.exists, isTrue);
      expect(doc.data()!['studentId'], 'student-1');
    });

    Future<DocumentReference<Map<String, dynamic>>> addTestApp(
      Map<String, dynamic> overrides,
    ) {
      final base = {
        'studentId': 's1',
        'instructorId': 'i1',
        'departmentId': 'd1',
        'slotDate': '12.12.2025',
        'startTime': '09:00',
        'endTime': '09:30',
        'status': 'pending',
        'createdAt': DateTime(2025, 1, 1),
      };
      return fakeFirestore.collection('appointments').add({...base, ...overrides});
    }

    test('getAppointment retrieves correctly', () async {
      final appRef = await addTestApp({'status': 'approved'});
      final result = await datasource.getAppointment(appRef.id);
      expect(result, isNotNull);
      expect(result!.id, appRef.id);
      expect(result.status, AppointmentStatus.approved);
    });

    test('getAppointment returns null if not exists', () async {
      final result = await datasource.getAppointment('does-not-exist');
      expect(result, isNull);
    });

    test('watchStudentAppointments yields correctly filtered and ordered data', () async {
      await addTestApp({'studentId': 's1', 'slotDate': '01.01.2025', 'createdAt': DateTime(2025, 1, 1)});
      await addTestApp({'studentId': 's2', 'slotDate': '02.01.2025', 'createdAt': DateTime(2025, 1, 2)});
      await addTestApp({'studentId': 's1', 'slotDate': '03.01.2025', 'createdAt': DateTime(2025, 1, 3)});

      final stream = datasource.watchStudentAppointments('s1');
      final firstEmission = await stream.first;

      expect(firstEmission.length, 2);
      expect(firstEmission[0].slotDate, '03.01.2025');
      expect(firstEmission[1].slotDate, '01.01.2025');
    });

    test('getInstructorActiveAppointments filters out wrong statuses and past dates', () async {
      await addTestApp({'studentId': 's1', 'instructorId': 'i1', 'status': 'approved', 'slotDate': '31.12.2099', 'startTime': '10:00'});
      await addTestApp({'studentId': 's2', 'instructorId': 'i1', 'status': 'approved', 'slotDate': '31.12.2099', 'startTime': '11:00'});
      await addTestApp({'studentId': 's1', 'instructorId': 'i1', 'status': 'rejected', 'slotDate': '31.12.2099', 'startTime': '12:00'});
      await addTestApp({'studentId': 's1', 'instructorId': 'i1', 'status': 'pending', 'slotDate': '31.12.2099', 'startTime': '09:00'});
      await addTestApp({'studentId': 's1', 'instructorId': 'i1', 'status': 'approved', 'slotDate': '01.01.1990', 'startTime': '10:00'});

      final activeArgs = await datasource.getInstructorActiveAppointments('i1', 's1');
      expect(activeArgs.length, 2);
      final dates = activeArgs.map((e) => e.startTime).toList();
      expect(dates, containsAll(['10:00', '09:00']));
    });

    test('updateStatus updates the document successfully', () async {
      final docRef = await addTestApp({'status': 'pending'});
      await datasource.updateStatus(docRef.id, AppointmentStatus.approved, extra: {'zoomLink': 'http://zoom.us'});

      final updatedDoc = await fakeFirestore.collection('appointments').doc(docRef.id).get();
      expect(updatedDoc.data()!['status'], 'approved');
      expect(updatedDoc.data()!['zoomLink'], 'http://zoom.us');
      expect(updatedDoc.data()!.containsKey('updatedAt'), isTrue);
    });

    test('getAllAppointments applies optional filters', () async {
      await addTestApp({'status': 'pending', 'instructorId': 'i1', 'studentId': 's1'});
      await addTestApp({'status': 'approved', 'instructorId': 'i1', 'studentId': 's2'});
      await addTestApp({'status': 'pending', 'instructorId': 'i2', 'studentId': 's1'});

      final byStatus = await datasource.getAllAppointments(status: 'pending');
      expect(byStatus.length, 2);

      final byInstructor = await datasource.getAllAppointments(instructorId: 'i2');
      expect(byInstructor.length, 1);
      expect(byInstructor.first.instructorId, 'i2');

      final byDual = await datasource.getAllAppointments(status: 'approved', studentId: 's2');
      expect(byDual.length, 1);
      expect(byDual.first.status, AppointmentStatus.approved);
    });
  });
}
