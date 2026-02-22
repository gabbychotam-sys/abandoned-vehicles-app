import 'package:cloud_firestore/cloud_firestore.dart';

class VehicleCase {
  final String id;
  final String plateNumber;
  final String type;
  final String stage;
  final double latitude;
  final double longitude;
  final String address;
  final String neighborhood;
  final String ownerName;
  final List<String> photoUrls;
  final String inspectorId;
  final String inspectorName;
  final DateTime createdAt;
  final DateTime? stageChangedAt;
  final DateTime? deadline;
  final DateTime? yellowStickerDate;
  final DateTime? redStickerDate;
  final DateTime? registeredMailDate;
  final String registeredMailNumber;
  final List<CaseEvent> events;
  final String notes;
  final String ownerContacted;

  VehicleCase({required this.id, required this.plateNumber, required this.type, required this.stage, required this.latitude, required this.longitude, required this.address, this.neighborhood = '', this.ownerName = '', required this.photoUrls, required this.inspectorId, required this.inspectorName, required this.createdAt, this.stageChangedAt, this.deadline, this.yellowStickerDate, this.redStickerDate, this.registeredMailDate, this.registeredMailNumber = '', required this.events, required this.notes, required this.ownerContacted});

  factory VehicleCase.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return VehicleCase(
      id: doc.id, plateNumber: data['plateNumber'] ?? '', type: data['type'] ?? 'abandoned',
      stage: data['stage'] ?? 'new', latitude: (data['latitude'] ?? 0.0).toDouble(),
      longitude: (data['longitude'] ?? 0.0).toDouble(), address: data['address'] ?? '',
      neighborhood: data['kibbutz'] ?? '', ownerName: data['ownerName'] ?? '',
      photoUrls: List<String>.from(data['photoUrls'] ?? []),
      inspectorId: data['inspectorId'] ?? '', inspectorName: data['inspectorName'] ?? '',
      createdAt: (data['createdAt'] as Timestamp).toDate(),
      stageChangedAt: data['stageChangedAt'] != null ? (data['stageChangedAt'] as Timestamp).toDate() : null,
      deadline: data['deadline'] != null ? (data['deadline'] as Timestamp).toDate() : null,
      yellowStickerDate: data['yellowStickerDate'] != null ? (data['yellowStickerDate'] as Timestamp).toDate() : null,
      redStickerDate: data['redStickerDate'] != null ? (data['redStickerDate'] as Timestamp).toDate() : null,
      registeredMailDate: data['registeredMailDate'] != null ? (data['registeredMailDate'] as Timestamp).toDate() : null,
      registeredMailNumber: data['registeredMailNumber'] ?? '',
      events: (data['events'] as List<dynamic>? ?? []).map((e) => CaseEvent.fromMap(e)).toList(),
      notes: data['notes'] ?? '', ownerContacted: data['ownerContacted'] ?? 'unknown',
    );
  }

  Map<String, dynamic> toFirestore() => {
    'plateNumber': plateNumber, 'type': type, 'stage': stage,
    'latitude': latitude, 'longitude': longitude, 'address': address,
    'kibbutz': neighborhood, 'ownerName': ownerName,
    'photoUrls': photoUrls, 'inspectorId': inspectorId, 'inspectorName': inspectorName,
    'createdAt': Timestamp.fromDate(createdAt),
    'stageChangedAt': stageChangedAt != null ? Timestamp.fromDate(stageChangedAt!) : null,
    'deadline': deadline != null ? Timestamp.fromDate(deadline!) : null,
    'yellowStickerDate': yellowStickerDate != null ? Timestamp.fromDate(yellowStickerDate!) : null,
    'redStickerDate': redStickerDate != null ? Timestamp.fromDate(redStickerDate!) : null,
    'registeredMailDate': registeredMailDate != null ? Timestamp.fromDate(registeredMailDate!) : null,
    'registeredMailNumber': registeredMailNumber,
    'events': events.map((e) => e.toMap()).toList(),
    'notes': notes, 'ownerContacted': ownerContacted,
  };

  int? get daysRemaining => deadline?.difference(DateTime.now()).inDays;
  bool get isUrgent { final d = daysRemaining; return d != null && d <= 3; }
}

class CaseEvent {
  final String action;
  final String inspectorName;
  final DateTime timestamp;
  final String notes;

  CaseEvent({required this.action, required this.inspectorName, required this.timestamp, required this.notes});

  factory CaseEvent.fromMap(Map<String, dynamic> map) => CaseEvent(
    action: map['action'] ?? '', inspectorName: map['inspectorName'] ?? '',
    timestamp: (map['timestamp'] as Timestamp).toDate(), notes: map['notes'] ?? '',
  );

  Map<String, dynamic> toMap() => {
    'action': action, 'inspectorName': inspectorName,
    'timestamp': Timestamp.fromDate(timestamp), 'notes': notes,
  };
}
