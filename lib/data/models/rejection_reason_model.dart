import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'department_model.dart';

part 'rejection_reason_model.freezed.dart';
part 'rejection_reason_model.g.dart';

enum RejectionReasonType { rejection, cancellation }

@freezed
abstract class RejectionReasonModel with _$RejectionReasonModel {
  const factory RejectionReasonModel({
    required String id,
    required LocalizedString label,
    required RejectionReasonType type,
    required String createdBy,
  }) = _RejectionReasonModel;

  factory RejectionReasonModel.fromJson(Map<String, dynamic> json) =>
      _$RejectionReasonModelFromJson(json);

  factory RejectionReasonModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data()! as Map<String, dynamic>;
    return RejectionReasonModel.fromJson({...data, 'id': doc.id});
  }

  const RejectionReasonModel._();

  Map<String, dynamic> toFirestore() {
    final json = toJson();
    json.remove('id');
    json['label'] = label.toJson();
    return json;
  }
}
