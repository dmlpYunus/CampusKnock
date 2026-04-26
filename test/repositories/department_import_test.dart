import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:campusknock/core/utils/department_csv_parser.dart';
import 'package:campusknock/data/datasources/department_datasource.dart';
import 'package:campusknock/data/models/department_model.dart';
import 'package:campusknock/data/repositories/department_repository.dart';

// ---------------------------------------------------------------------------
// Helpers
// ---------------------------------------------------------------------------

DepartmentRepository _makeRepo() {
  final firestore = FakeFirebaseFirestore();
  final ds = DepartmentDatasource(firestore);
  return DepartmentRepository(ds);
}

DepartmentModel _dept(String id, {String tr = 'Türkçe', String en = 'English'}) =>
    DepartmentModel(
      id: id,
      name: LocalizedString(tr: tr, en: en),
      createdBy: 'test',
      createdAt: DateTime(2026),
    );

// ---------------------------------------------------------------------------
// CSV Parser Tests
// ---------------------------------------------------------------------------

void main() {
  group('DepartmentCsvParser', () {
    test('skips header row when first cell is "id"', () {
      final rows = [
        ['id', 'name_tr', 'name_en'],
        ['dept_math', 'Matematik', 'Mathematics'],
      ];
      final result = DepartmentCsvParser.parse(rows);
      expect(result.length, 1);
      expect(result.first.id, 'dept_math');
    });

    test('parses row without header', () {
      final rows = [
        ['dept_physics', 'Fizik', 'Physics'],
      ];
      final result = DepartmentCsvParser.parse(rows);
      expect(result.length, 1);
      expect(result.first.nameTr, 'Fizik');
      expect(result.first.nameEn, 'Physics');
      expect(result.first.isValid, isTrue);
    });

    test('returns error for incomplete row (< 3 columns)', () {
      final rows = [
        ['dept_math', 'Matematik'],
      ];
      final result = DepartmentCsvParser.parse(rows);
      expect(result.first.isValid, isFalse);
      expect(result.first.error, contains('incomplete'));
    });

    test('returns error for empty id', () {
      final rows = [
        ['', 'Matematik', 'Mathematics'],
      ];
      final result = DepartmentCsvParser.parse(rows);
      expect(result.first.isValid, isFalse);
      expect(result.first.error, contains('id is empty'));
    });

    test('returns error for invalid id format — uppercase', () {
      final rows = [
        ['Dept_Math', 'Matematik', 'Mathematics'],
      ];
      final result = DepartmentCsvParser.parse(rows);
      expect(result.first.isValid, isFalse);
      expect(result.first.error, contains('invalid id'));
    });

    test('returns error for invalid id format — spaces', () {
      final rows = [
        ['dept math', 'Matematik', 'Mathematics'],
      ];
      final result = DepartmentCsvParser.parse(rows);
      expect(result.first.isValid, isFalse);
      expect(result.first.error, contains('invalid id'));
    });

    test('returns error for empty name_tr', () {
      final rows = [
        ['dept_math', '', 'Mathematics'],
      ];
      final result = DepartmentCsvParser.parse(rows);
      expect(result.first.isValid, isFalse);
      expect(result.first.error, contains('name_tr is empty'));
    });

    test('returns error for empty name_en', () {
      final rows = [
        ['dept_math', 'Matematik', ''],
      ];
      final result = DepartmentCsvParser.parse(rows);
      expect(result.first.isValid, isFalse);
      expect(result.first.error, contains('name_en is empty'));
    });

    test('flags isOverwrite when id already exists', () {
      final rows = [
        ['dept_math', 'Matematik', 'Mathematics'],
      ];
      final result = DepartmentCsvParser.parse(
        rows,
        existingIds: {'dept_math'},
      );
      expect(result.first.isValid, isTrue);
      expect(result.first.isOverwrite, isTrue);
    });

    test('does not flag isOverwrite when id is new', () {
      final rows = [
        ['dept_math', 'Matematik', 'Mathematics'],
      ];
      final result = DepartmentCsvParser.parse(rows, existingIds: {});
      expect(result.first.isOverwrite, isFalse);
    });

    test('valid id formats — digits and underscores allowed', () {
      final rows = [
        ['dept_cs2', 'CS', 'CS'],
        ['dept_electrical_engineering', 'EE', 'EE'],
      ];
      final result = DepartmentCsvParser.parse(rows);
      expect(result.every((r) => r.isValid), isTrue);
    });

    test('parses multiple rows correctly', () {
      final rows = [
        ['id', 'name_tr', 'name_en'],
        ['dept_math', 'Matematik', 'Mathematics'],
        ['dept_physics', 'Fizik', 'Physics'],
        ['INVALID', 'Bad', 'Bad'],
      ];
      final result = DepartmentCsvParser.parse(rows);
      expect(result.length, 3);
      expect(result[0].isValid, isTrue);
      expect(result[1].isValid, isTrue);
      expect(result[2].isValid, isFalse);
    });

    test('returns empty list for empty input', () {
      final result = DepartmentCsvParser.parse([]);
      expect(result, isEmpty);
    });

    test('trims whitespace from id and names', () {
      final rows = [
        ['  dept_math  ', '  Matematik  ', '  Mathematics  '],
      ];
      final result = DepartmentCsvParser.parse(rows);
      expect(result.first.id, 'dept_math');
      expect(result.first.nameTr, 'Matematik');
      expect(result.first.nameEn, 'Mathematics');
    });
  });

  // -------------------------------------------------------------------------
  // Repository + Datasource Tests (fake_cloud_firestore)
  // -------------------------------------------------------------------------

  group('DepartmentRepository.createDepartmentWithId', () {
    test('creates department with explicit document ID', () async {
      final repo = _makeRepo();
      await repo.createDepartmentWithId(
        _dept('dept_computer_engineering', tr: 'Bilgisayar Mühendisliği', en: 'Computer Engineering'),
      );

      final fetched = await repo.getDepartment('dept_computer_engineering');
      expect(fetched, isNotNull);
      expect(fetched!.id, 'dept_computer_engineering');
      expect(fetched.name.tr, 'Bilgisayar Mühendisliği');
      expect(fetched.name.en, 'Computer Engineering');
    });

    test('overwrites existing department with same ID', () async {
      final repo = _makeRepo();

      await repo.createDepartmentWithId(
        _dept('dept_math', tr: 'Eski Ad', en: 'Old Name'),
      );
      await repo.createDepartmentWithId(
        _dept('dept_math', tr: 'Matematik', en: 'Mathematics'),
      );

      final fetched = await repo.getDepartment('dept_math');
      expect(fetched!.name.tr, 'Matematik');
      expect(fetched.name.en, 'Mathematics');
    });

    test('does not affect other departments when overwriting', () async {
      final repo = _makeRepo();

      await repo.createDepartmentWithId(_dept('dept_math', tr: 'Matematik', en: 'Mathematics'));
      await repo.createDepartmentWithId(_dept('dept_physics', tr: 'Fizik', en: 'Physics'));

      // Overwrite only math
      await repo.createDepartmentWithId(_dept('dept_math', tr: 'Yeni Matematik', en: 'New Math'));

      final physics = await repo.getDepartment('dept_physics');
      expect(physics!.name.tr, 'Fizik');

      final math = await repo.getDepartment('dept_math');
      expect(math!.name.tr, 'Yeni Matematik');
    });

    test('imports multiple departments in sequence', () async {
      final repo = _makeRepo();

      final depts = [
        _dept('dept_math', tr: 'Matematik', en: 'Mathematics'),
        _dept('dept_physics', tr: 'Fizik', en: 'Physics'),
        _dept('dept_cs', tr: 'Bilgisayar', en: 'Computer Science'),
      ];

      for (final d in depts) {
        await repo.createDepartmentWithId(d);
      }

      final all = await repo.getDepartments();
      expect(all.length, 3);
      final ids = all.map((d) => d.id).toSet();
      expect(ids, containsAll(['dept_math', 'dept_physics', 'dept_cs']));
    });

    test('imported department is returned by getDepartments', () async {
      final repo = _makeRepo();
      await repo.createDepartmentWithId(
        _dept('dept_engineering', tr: 'Mühendislik', en: 'Engineering'),
      );

      final all = await repo.getDepartments();
      expect(all.any((d) => d.id == 'dept_engineering'), isTrue);
    });

    test('imported department appears in watchDepartments stream', () async {
      final repo = _makeRepo();
      await repo.createDepartmentWithId(
        _dept('dept_law', tr: 'Hukuk', en: 'Law'),
      );

      final stream = repo.watchDepartments();
      final first = await stream.first;
      expect(first.any((d) => d.id == 'dept_law'), isTrue);
    });
  });

  // -------------------------------------------------------------------------
  // Integration: parser + repository
  // -------------------------------------------------------------------------

  group('Department CSV import — end to end', () {
    test('valid CSV rows are all imported to Firestore', () async {
      final repo = _makeRepo();

      final csvRows = [
        ['id', 'name_tr', 'name_en'],
        ['dept_math', 'Matematik', 'Mathematics'],
        ['dept_physics', 'Fizik', 'Physics'],
        ['dept_cs', 'Bilgisayar Mühendisliği', 'Computer Engineering'],
      ];

      final parsed = DepartmentCsvParser.parse(csvRows);
      final validRows = parsed.where((r) => r.isValid).toList();

      for (final row in validRows) {
        await repo.createDepartmentWithId(DepartmentModel(
          id: row.id,
          name: LocalizedString(tr: row.nameTr, en: row.nameEn),
          createdBy: 'csv_import',
          createdAt: DateTime(2026),
        ));
      }

      final all = await repo.getDepartments();
      expect(all.length, 3);
    });

    test('invalid CSV rows are skipped and not imported', () async {
      final repo = _makeRepo();

      final csvRows = [
        ['id', 'name_tr', 'name_en'],
        ['dept_math', 'Matematik', 'Mathematics'],   // valid
        ['INVALID_ID', 'Bad', 'Bad'],                // invalid — uppercase
        ['dept_physics', '', 'Physics'],             // invalid — empty name_tr
      ];

      final parsed = DepartmentCsvParser.parse(csvRows);
      final validRows = parsed.where((r) => r.isValid).toList();

      for (final row in validRows) {
        await repo.createDepartmentWithId(DepartmentModel(
          id: row.id,
          name: LocalizedString(tr: row.nameTr, en: row.nameEn),
          createdBy: 'csv_import',
          createdAt: DateTime(2026),
        ));
      }

      final all = await repo.getDepartments();
      expect(all.length, 1);
      expect(all.first.id, 'dept_math');
    });

    test('re-importing same CSV is idempotent', () async {
      final repo = _makeRepo();

      final csvRows = [
        ['dept_math', 'Matematik', 'Mathematics'],
      ];
      final parsed = DepartmentCsvParser.parse(csvRows);

      // Import twice
      for (var i = 0; i < 2; i++) {
        for (final row in parsed.where((r) => r.isValid)) {
          await repo.createDepartmentWithId(DepartmentModel(
            id: row.id,
            name: LocalizedString(tr: row.nameTr, en: row.nameEn),
            createdBy: 'csv_import',
            createdAt: DateTime(2026),
          ));
        }
      }

      final all = await repo.getDepartments();
      expect(all.length, 1); // no duplicates
    });
  });
}
