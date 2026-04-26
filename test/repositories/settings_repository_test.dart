import 'package:flutter_test/flutter_test.dart';

import 'package:campusknock/data/datasources/settings_datasource.dart';
import 'package:campusknock/data/models/department_model.dart';
import 'package:campusknock/data/models/rejection_reason_model.dart';
import 'package:campusknock/data/models/settings_model.dart';
import 'package:campusknock/data/repositories/settings_repository.dart';

class _FakeSettingsDatasource implements SettingsDatasource {
  GlobalSettings settingsToReturn = const GlobalSettings();
  List<RejectionReasonModel> reasonsToReturn = const [];
  Stream<GlobalSettings>? settingsStream;
  Stream<List<RejectionReasonModel>>? reasonsStream;

  Map<String, dynamic>? lastUpdatePayload;
  RejectionReasonModel? lastAddedReason;
  String? lastDeletedReasonId;

  @override
  Stream<GlobalSettings> watchGlobalSettings() =>
      settingsStream ?? Stream.value(settingsToReturn);

  @override
  Future<GlobalSettings> getGlobalSettings() async => settingsToReturn;

  @override
  Future<void> updateGlobalSettings(Map<String, dynamic> data) async {
    lastUpdatePayload = data;
  }

  @override
  Stream<List<RejectionReasonModel>> watchRejectionReasons() =>
      reasonsStream ?? Stream.value(reasonsToReturn);

  @override
  Future<void> addRejectionReason(RejectionReasonModel reason) async {
    lastAddedReason = reason;
  }

  @override
  Future<void> deleteRejectionReason(String id) async {
    lastDeletedReasonId = id;
  }
}

void main() {
  late _FakeSettingsDatasource fake;
  late SettingsRepository repository;

  setUp(() {
    fake = _FakeSettingsDatasource();
    repository = SettingsRepository(fake);
  });

  group('SettingsRepository — global settings', () {
    test('watchGlobalSettings forwards the datasource stream', () async {
      const expected = GlobalSettings(responseDeadlineHours: 12);
      fake.settingsStream = Stream.value(expected);

      final value = await repository.watchGlobalSettings().first;
      expect(value, expected);
    });

    test('getGlobalSettings returns datasource value', () async {
      fake.settingsToReturn = const GlobalSettings(
        maxActiveAppointmentsPerInstructor: 5,
        responseDeadlineHours: 48,
      );

      final value = await repository.getGlobalSettings();
      expect(value.maxActiveAppointmentsPerInstructor, 5);
      expect(value.responseDeadlineHours, 48);
    });

    test('updateGlobalSettings serializes the model to JSON before sending',
        () async {
      const settings = GlobalSettings(
        maxActiveAppointmentsPerInstructor: 3,
        deadlineEnabled: false,
        deadlineNearMinutes: 10,
        deadlineMidMinutes: 45,
        responseDeadlineHours: 36,
      );

      await repository.updateGlobalSettings(settings);

      expect(fake.lastUpdatePayload, isNotNull);
      expect(fake.lastUpdatePayload!['maxActiveAppointmentsPerInstructor'], 3);
      expect(fake.lastUpdatePayload!['deadlineEnabled'], false);
      expect(fake.lastUpdatePayload!['deadlineNearMinutes'], 10);
      expect(fake.lastUpdatePayload!['deadlineMidMinutes'], 45);
      expect(fake.lastUpdatePayload!['responseDeadlineHours'], 36);
    });
  });

  group('SettingsRepository — rejection reasons', () {
    test('watchRejectionReasons forwards the datasource stream', () async {
      const reason = RejectionReasonModel(
        id: 'r1',
        label: LocalizedString(tr: 'Müsait değilim', en: 'Unavailable'),
        type: RejectionReasonType.rejection,
        createdBy: 'admin',
      );
      fake.reasonsStream = Stream.value([reason]);

      final list = await repository.watchRejectionReasons().first;
      expect(list, [reason]);
    });

    test('addRejectionReason forwards the model unchanged', () async {
      const reason = RejectionReasonModel(
        id: 'r1',
        label: LocalizedString(tr: 'Vazgeçtim', en: 'Changed mind'),
        type: RejectionReasonType.cancellation,
        createdBy: 'admin',
      );

      await repository.addRejectionReason(reason);
      expect(fake.lastAddedReason, reason);
    });

    test('deleteRejectionReason forwards the id', () async {
      await repository.deleteRejectionReason('r1');
      expect(fake.lastDeletedReasonId, 'r1');
    });
  });
}
