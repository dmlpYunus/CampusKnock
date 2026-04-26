import 'package:freezed_annotation/freezed_annotation.dart';
import '../../core/constants/app_constants.dart';

part 'settings_model.freezed.dart';
part 'settings_model.g.dart';

@freezed
abstract class GlobalSettings with _$GlobalSettings {
  const factory GlobalSettings({
    @Default(AppConstants.defaultMaxActiveAppointments)
    int maxActiveAppointmentsPerInstructor,
    @Default(true) bool deadlineEnabled,
    @Default(30) int deadlineNearMinutes,
    @Default(60) int deadlineMidMinutes,
    @Default(AppConstants.defaultResponseDeadlineHours)
    int responseDeadlineHours,
  }) = _GlobalSettings;

  factory GlobalSettings.fromJson(Map<String, dynamic> json) =>
      _$GlobalSettingsFromJson(json);
}
