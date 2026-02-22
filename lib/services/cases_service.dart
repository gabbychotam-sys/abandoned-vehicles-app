import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:uuid/uuid.dart';
import '../models/vehicle_case.dart';
import '../theme/app_theme.dart';

class CasesService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  Stream<List<VehicleCase>> getCasesStream({String? stage}) {
    Query<Map<String, dynamic>> query = _db.collection('cases').orderBy('createdAt', descending: true);
    if (stage != null) query = query.where('stage', isEqualTo: stage);
    return query.snapshots().map((snap) => snap.docs.map((doc) => VehicleCase.fromFirestore(doc)).toList());
  }

  Future<String> createCase(VehicleCase vc) async {
    final ref = await _db.collection('cases').add(vc.toFirestore());
    return ref.id;
  }

  Future<void> advanceStage({required String caseId, required String newStage, required String inspectorName, required String notes}) async {
    final now = DateTime.now();
    final days = AppTheme.stageDays(newStage);
    final deadline = days > 0 ? Timestamp.fromDate(now.add(Duration(days: days))) : null;
    final event = CaseEvent(action: AppTheme.stageLabel(newStage), inspectorName: inspectorName, timestamp: now, notes: notes);
    await _db.collection('cases').doc(caseId).update({
      'stage': newStage, 'stageChangedAt': Timestamp.fromDate(now),
      'deadline': deadline, 'events': FieldValue.arrayUnion([event.toMap()]),
    });
  }

  Future<void> addPhoto(String caseId, String photoUrl) async =>
      _db.collection('cases').doc(caseId).update({'photoUrls': FieldValue.arrayUnion([photoUrl])});

  Future<void> deleteCase(String caseId) async =>
      _db.collection('cases').doc(caseId).delete();

  Future<void> addNote(String caseId, String note, String inspectorName) async {
    final event = CaseEvent(action: 'הערה', inspectorName: inspectorName, timestamp: DateTime.now(), notes: note);
    await _db.collection('cases').doc(caseId).update({'events': FieldValue.arrayUnion([event.toMap()])});
  }
}
