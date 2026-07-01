import 'package:cloud_firestore/cloud_firestore.dart';

class RegistrationModel {
  final String id;
  final String userId;
  final String eventId;
  final String qrToken;
  final bool attended;
  final DateTime timestamp;

  RegistrationModel({
    required this.id,
    required this.userId,
    required this.eventId,
    required this.qrToken,
    required this.attended,
    required this.timestamp,
  });

  /// 🔄 Firestore → Dart
  factory RegistrationModel.fromDoc(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;

    return RegistrationModel(
      id: doc.id,
      userId: data['userId'] ?? '',
      eventId: data['eventId'] ?? '',
      qrToken: data['qrToken'] ?? '',
      attended: data['attended'] ?? false,
      timestamp:
      (data['timestamp'] as Timestamp?)?.toDate() ?? DateTime.now(),
    );
  }

  /// 🔄 Dart → Firestore
  Map<String, dynamic> toMap() {
    return {
      'userId': userId,
      'eventId': eventId,
      'qrToken': qrToken,
      'attended': attended,
      'timestamp': Timestamp.fromDate(timestamp),
    };
  }

  /// 🧠 Helper: check if attendance is marked
  bool get isAttended => attended;

  /// 🧠 Helper: basic validation
  bool get isValid => qrToken.isNotEmpty && userId.isNotEmpty && eventId.isNotEmpty;
}