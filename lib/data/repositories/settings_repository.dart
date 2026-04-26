import '../datasources/settings_datasource.dart';
import '../models/settings_model.dart';
import '../models/rejection_reason_model.dart';

class SettingsRepository {
  SettingsRepository(this._datasource);

  final SettingsDatasource _datasource;

  Stream<GlobalSettings> watchGlobalSettings() =>
      _datasource.watchGlobalSettings();

  Future<GlobalSettings> getGlobalSettings() =>
      _datasource.getGlobalSettings();

  Future<void> updateGlobalSettings(GlobalSettings settings) =>
      _datasource.updateGlobalSettings(settings.toJson());

  Stream<List<RejectionReasonModel>> watchRejectionReasons() =>
      _datasource.watchRejectionReasons();

  Future<void> addRejectionReason(RejectionReasonModel reason) =>
      _datasource.addRejectionReason(reason);

  Future<void> deleteRejectionReason(String id) =>
      _datasource.deleteRejectionReason(id);
}
