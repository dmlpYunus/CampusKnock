import 'package:cloud_firestore/cloud_firestore.dart';
import '../../core/constants/app_constants.dart';

class LogDatasource {
  LogDatasource(this._firestore);

  final FirebaseFirestore _firestore;

  Future<void> log({
    required String userId,
    required String action,
    String? targetId,
    String? targetType,
    Map<String, dynamic>? metadata,
  }) =>
      _firestore.collection(AppConstants.logsCollection).add({
        'userId': userId,
        'action': action,
        'targetId': ?targetId,
        'targetType': ?targetType,
        'metadata': ?metadata,
        'createdAt': FieldValue.serverTimestamp(),
      });
}
