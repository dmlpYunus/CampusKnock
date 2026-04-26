import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'user_model.dart';

part 'department_model.freezed.dart';
part 'department_model.g.dart';

@freezed
abstract class LocalizedString with _$LocalizedString {
  const factory LocalizedString({
    required String tr,
    required String en,
  }) = _LocalizedString;

  factory LocalizedString.fromJson(Map<String, dynamic> json) =>
      _$LocalizedStringFromJson(json);

  const LocalizedString._();

  String localized(String languageCode) =>
      languageCode == 'en' ? en : tr;
}

@freezed
abstract class DepartmentModel with _$DepartmentModel {
  const factory DepartmentModel({
    required String id,
    required LocalizedString name,
    required String createdBy,
    @TimestampConverter() DateTime? createdAt,
  }) = _DepartmentModel;

  factory DepartmentModel.fromJson(Map<String, dynamic> json) =>
      _$DepartmentModelFromJson(json);

  factory DepartmentModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data()! as Map<String, dynamic>;
    return DepartmentModel.fromJson({...data, 'id': doc.id});
  }

  const DepartmentModel._();

  Map<String, dynamic> toFirestore() {
    final json = toJson();
    json.remove('id');
    json['name'] = name.toJson();
    return json;
  }
}
