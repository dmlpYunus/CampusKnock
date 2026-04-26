import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'department_model.dart';
import 'user_model.dart';

part 'notification_model.freezed.dart';
part 'notification_model.g.dart';

@freezed
abstract class NotificationModel with _$NotificationModel {
  const factory NotificationModel({
    required String id,
    required String userId,
    required String type,
    required LocalizedString title,
    required LocalizedString body,
    String? appointmentId,
    @Default(false) bool read,
    @TimestampConverter() DateTime? createdAt,
  }) = _NotificationModel;

  factory NotificationModel.fromJson(Map<String, dynamic> json) =>
      _$NotificationModelFromJson(json);

  factory NotificationModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data()! as Map<String, dynamic>;
    return NotificationModel.fromJson({...data, 'id': doc.id});
  }

  const NotificationModel._();

  Map<String, dynamic> toFirestore() {
    final json = toJson();
    json.remove('id');
    json['title'] = title.toJson();
    json['body'] = body.toJson();
    return json;
  }
}
