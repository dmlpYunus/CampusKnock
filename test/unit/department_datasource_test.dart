import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:campusknock/core/constants/app_constants.dart';
import 'package:campusknock/data/datasources/department_datasource.dart';
import 'package:campusknock/data/models/department_model.dart';

DepartmentModel _dept({
  required String id,
  required String nameTr,
  String nameEn = '',
  String createdBy = 'admin-uid',
}) =>
    DepartmentModel(
      id: id,
      name: LocalizedString(tr: nameTr, en: nameEn.isEmpty ? nameTr : nameEn),
      createdBy: createdBy,
      createdAt: DateTime(2025, 1, 1),
    );

void main() {
  late FakeFirebaseFirestore fakeFirestore;
  late DepartmentDatasource datasource;

  setUp(() {
    fakeFirestore = FakeFirebaseFirestore();
    datasource = DepartmentDatasource(fakeFirestore);
  });

  // ── getDepartments ────────────────────────────────────────────────────────

  group('DepartmentDatasource.getDepartments', () {
    test('returns empty list when collection is empty', () async {
      expect(await datasource.getDepartments(), isEmpty);
    });

    test('returns all departments sorted by Turkish name', () async {
      await datasource.createDepartmentWithId(_dept(id: 'b', nameTr: 'Matematik'));
      await datasource.createDepartmentWithId(_dept(id: 'a', nameTr: 'Bilgisayar'));
      await datasource.createDepartmentWithId(_dept(id: 'c', nameTr: 'Fizik'));

      final result = await datasource.getDepartments();

      expect(result.map((d) => d.name.tr).toList(),
          ['Bilgisayar', 'Fizik', 'Matematik']);
    });
  });

  // ── getDepartment ─────────────────────────────────────────────────────────

  group('DepartmentDatasource.getDepartment', () {
    test('returns null when document does not exist', () async {
      expect(await datasource.getDepartment('no-such-id'), isNull);
    });

    test('returns DepartmentModel when document exists', () async {
      await datasource.createDepartmentWithId(
        _dept(id: 'dept-cs', nameTr: 'Bilgisayar Müh.', nameEn: 'Computer Eng.'),
      );

      final result = await datasource.getDepartment('dept-cs');

      expect(result, isNotNull);
      expect(result!.id, 'dept-cs');
      expect(result.name.tr, 'Bilgisayar Müh.');
      expect(result.name.en, 'Computer Eng.');
    });
  });

  // ── createDepartmentWithId ────────────────────────────────────────────────

  group('DepartmentDatasource.createDepartmentWithId', () {
    test('creates document with explicit ID', () async {
      await datasource.createDepartmentWithId(
        _dept(id: 'dept_math', nameTr: 'Matematik'),
      );

      final doc = await fakeFirestore
          .collection(AppConstants.departmentsCollection)
          .doc('dept_math')
          .get();
      expect(doc.exists, isTrue);
      expect((doc['name'] as Map)['tr'], 'Matematik');
    });

    test('overwrites existing document with same ID (idempotent)', () async {
      await datasource.createDepartmentWithId(
        _dept(id: 'dept_math', nameTr: 'Matematik V1'),
      );
      await datasource.createDepartmentWithId(
        _dept(id: 'dept_math', nameTr: 'Matematik V2'),
      );

      final doc = await fakeFirestore
          .collection(AppConstants.departmentsCollection)
          .doc('dept_math')
          .get();
      expect((doc['name'] as Map)['tr'], 'Matematik V2');
    });
  });

  // ── createDepartment (auto-ID) ────────────────────────────────────────────

  group('DepartmentDatasource.createDepartment', () {
    test('creates document and can be retrieved via getDepartments', () async {
      await datasource.createDepartment(
        _dept(id: '', nameTr: 'Psikoloji'),
      );

      final all = await datasource.getDepartments();
      expect(all.length, 1);
      expect(all.first.name.tr, 'Psikoloji');
    });
  });

  // ── updateDepartment ──────────────────────────────────────────────────────

  group('DepartmentDatasource.updateDepartment', () {
    test('updates name fields only', () async {
      await datasource.createDepartmentWithId(
        _dept(id: 'dept-x', nameTr: 'Eski Ad', nameEn: 'Old Name'),
      );

      await datasource.updateDepartment(
        'dept-x',
        const LocalizedString(tr: 'Yeni Ad', en: 'New Name'),
      );

      final result = await datasource.getDepartment('dept-x');
      expect(result!.name.tr, 'Yeni Ad');
      expect(result.name.en, 'New Name');
    });
  });

  // ── deleteDepartment ──────────────────────────────────────────────────────

  group('DepartmentDatasource.deleteDepartment', () {
    test('removes the document', () async {
      await datasource.createDepartmentWithId(_dept(id: 'dept-del', nameTr: 'Silinecek'));

      await datasource.deleteDepartment('dept-del');

      expect(await datasource.getDepartment('dept-del'), isNull);
    });
  });

  // ── watchDepartments ──────────────────────────────────────────────────────

  group('DepartmentDatasource.watchDepartments', () {
    test('emits empty list when collection is empty', () async {
      expect(await datasource.watchDepartments().first, isEmpty);
    });

    test('emits sorted list of departments', () async {
      await datasource.createDepartmentWithId(_dept(id: 'd2', nameTr: 'Tarih'));
      await datasource.createDepartmentWithId(_dept(id: 'd1', nameTr: 'Coğrafya'));

      final result = await datasource.watchDepartments().first;

      expect(result.map((d) => d.name.tr).toList(), ['Coğrafya', 'Tarih']);
    });

    test('emits updated list after document is added', () async {
      await datasource.createDepartmentWithId(_dept(id: 'da', nameTr: 'İlk'));

      // Subscribe BEFORE the mutation so we capture both events.
      final eventsFuture = datasource.watchDepartments().take(2).toList();
      await Future<void>.delayed(Duration.zero); // let initial event through

      await datasource.createDepartmentWithId(_dept(id: 'db', nameTr: 'İkinci'));

      final events = await eventsFuture;
      expect(events.first, hasLength(1));
      expect(events.last, hasLength(2));
    });
  });
}
