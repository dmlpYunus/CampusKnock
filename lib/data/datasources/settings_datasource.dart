import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/settings_model.dart';
import '../models/rejection_reason_model.dart';
import '../../core/constants/app_constants.dart';

class SettingsDatasource {
  SettingsDatasource(this._firestore);

  final FirebaseFirestore _firestore;

  DocumentReference<Map<String, dynamic>> get _globalDoc => _firestore
      .collection(AppConstants.settingsCollection)
      .doc(AppConstants.globalSettingsDoc);

  CollectionReference<Map<String, dynamic>> get _reasonsCol =>
      _firestore.collection(AppConstants.rejectionReasonsCollection);

  Stream<GlobalSettings> watchGlobalSettings() => _globalDoc
      .snapshots()
      .map((doc) => doc.exists
          ? GlobalSettings.fromJson(doc.data()!)
          : const GlobalSettings());

  Future<GlobalSettings> getGlobalSettings() async {
    final doc = await _globalDoc.get();
    if (!doc.exists) return const GlobalSettings();
    return GlobalSettings.fromJson(doc.data()!);
  }

  Future<void> updateGlobalSettings(Map<String, dynamic> data) =>
      _globalDoc.set(data, SetOptions(merge: true));

  Stream<List<RejectionReasonModel>> watchRejectionReasons() =>
      _reasonsCol.snapshots().map(
            (snap) =>
                snap.docs.map(RejectionReasonModel.fromFirestore).toList(),
          );

  Future<void> addRejectionReason(RejectionReasonModel reason) =>
      _reasonsCol.add(reason.toFirestore());

  Future<void> deleteRejectionReason(String id) =>
      _reasonsCol.doc(id).delete();
}
