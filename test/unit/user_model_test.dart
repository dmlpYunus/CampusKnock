import 'package:flutter_test/flutter_test.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:campusknock/data/models/user_model.dart';

void main() {
  group('UserModel', () {
    test('fullName concatenates firstName and lastName', () {
      const user = UserModel(
        uid: 'user-1',
        firstName: 'Ahmet',
        lastName: 'Demir',
        email: 'ahmet@example.com',
        role: UserRole.student,
      );
      expect(user.fullName, 'Ahmet Demir');
    });

    test('toFirestore does not include uid key', () {
      const user = UserModel(
        uid: 'user-1',
        firstName: 'Ahmet',
        lastName: 'Demir',
        email: 'ahmet@example.com',
        role: UserRole.admin,
      );
      final map = user.toFirestore();
      expect(map.containsKey('uid'), isFalse);
      expect(map['firstName'], 'Ahmet');
      expect(map['role'], 'admin'); // Freezed serializes enums by name
    });
  });

  group('TimestampConverter', () {
    const converter = TimestampConverter();

    test('fromJson returns null when input is null', () {
      expect(converter.fromJson(null), isNull);
    });

    test('fromJson parses Timestamp successfully', () {
      final date = DateTime(2024, 1, 1);
      final timestamp = Timestamp.fromDate(date);
      expect(converter.fromJson(timestamp), date);
    });

    test('fromJson parses String successfully', () {
      const dateStr = '2024-01-01T12:00:00Z';
      final parsed = converter.fromJson(dateStr);
      expect(parsed, DateTime.tryParse(dateStr));
    });

    test('fromJson returns null for unknown type', () {
      expect(converter.fromJson(12345), isNull);
    });

    test('toJson returns null for null DateTime', () {
      expect(converter.toJson(null), isNull);
    });

    test('toJson returns Timestamp for valid DateTime', () {
      final date = DateTime(2024, 1, 1);
      final result = converter.toJson(date);
      expect(result, isA<Timestamp>());
      expect((result as Timestamp).toDate(), date);
    });
  });
}
