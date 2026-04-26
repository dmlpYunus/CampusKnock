import 'package:flutter_test/flutter_test.dart';

import 'package:campusknock/data/models/department_model.dart';
import 'package:campusknock/data/models/rejection_reason_model.dart';

/// Round-trips a model through toFirestore() (the path actually used in
/// production) and back through fromJson() with the document id re-attached.
RejectionReasonModel _roundTrip(RejectionReasonModel original) {
  final fire = original.toFirestore();
  return RejectionReasonModel.fromJson({...fire, 'id': original.id});
}

void main() {
  group('RejectionReasonModel', () {
    test('toFirestore + fromJson round-trip preserves all fields', () {
      const original = RejectionReasonModel(
        id: 'r1',
        label: LocalizedString(tr: 'Müsait değilim', en: 'Unavailable'),
        type: RejectionReasonType.rejection,
        createdBy: 'admin',
      );
      expect(_roundTrip(original), original);
    });

    test('cancellation type round-trips correctly', () {
      const original = RejectionReasonModel(
        id: 'r2',
        label: LocalizedString(tr: 'Vazgeçtim', en: 'Changed mind'),
        type: RejectionReasonType.cancellation,
        createdBy: 'admin',
      );
      final restored = _roundTrip(original);
      expect(restored.type, RejectionReasonType.cancellation);
      expect(restored, original);
    });

    test('toFirestore strips id and serializes label as a map', () {
      const model = RejectionReasonModel(
        id: 'r1',
        label: LocalizedString(tr: 'Müsait değilim', en: 'Unavailable'),
        type: RejectionReasonType.rejection,
        createdBy: 'admin',
      );
      final map = model.toFirestore();

      expect(map.containsKey('id'), isFalse);
      expect(map['type'], 'rejection');
      expect(map['createdBy'], 'admin');
      final labelMap = map['label'] as Map<String, dynamic>;
      expect(labelMap['tr'], 'Müsait değilim');
      expect(labelMap['en'], 'Unavailable');
    });
  });
}
