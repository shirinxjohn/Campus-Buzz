import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../models/event_model.dart';
import '../models/registration_model.dart';
import 'qr_service.dart';

class FirestoreService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  /// =========================
  /// 📅 EVENTS
  /// =========================

  Stream<QuerySnapshot> getEvents() {
    return _db.collection('events').snapshots();
  }

  Future<void> createEvent(Map<String, dynamic> data) async {
    await _db.collection('events').add(data);
  }

  Future<void> updateEvent(String eventId, Map<String, dynamic> data) async {
    await _db.collection('events').doc(eventId).update(data);
  }

  /// =========================
  /// 🎫 REGISTRATION (FIXED)
  /// =========================

  Future<void> registerEvent(String userId, String eventId) async {
    final eventRef = _db.collection('events').doc(eventId);

    await _db.runTransaction((transaction) async {
      final eventDoc = await transaction.get(eventRef);

      if (!eventDoc.exists) {
        throw Exception("Event does not exist");
      }

      final data = eventDoc.data() as Map<String, dynamic>;

      List participants = data['participants'] ?? [];
      int max = data['maxParticipants'] ?? 0;

      /// ❌ LIMIT CHECK
      if (participants.length >= max) {
        throw Exception("Event is full");
      }

      /// ❌ DUPLICATE CHECK
      if (participants.contains(userId)) {
        throw Exception("Already registered");
      }

      /// 🔒 DOUBLE CHECK IN REGISTRATIONS COLLECTION
      final existing = await _db
          .collection('registrations')
          .where('userId', isEqualTo: userId)
          .where('eventId', isEqualTo: eventId)
          .get();

      if (existing.docs.isNotEmpty) {
        throw Exception("Already registered");
      }

      final qrToken = generateQR(userId, eventId);

      /// ✅ ADD PARTICIPANT
      transaction.update(eventRef, {
        'participants': FieldValue.arrayUnion([userId]),
      });

      /// ✅ CREATE REGISTRATION
      final regRef = _db.collection('registrations').doc();

      transaction.set(regRef, {
        'userId': userId,
        'eventId': eventId,
        'qrToken': qrToken,
        'attended': false,
        'timestamp': Timestamp.now(),
      });
    });
  }

  /// =========================
  /// 🔍 FETCH REGISTRATION
  /// =========================

  Future<RegistrationModel?> getRegistration(
      String userId, String eventId) async {
    final query = await _db
        .collection('registrations')
        .where('userId', isEqualTo: userId)
        .where('eventId', isEqualTo: eventId)
        .get();

    if (query.docs.isEmpty) return null;

    return RegistrationModel.fromDoc(query.docs.first);
  }

  /// =========================
  /// 📷 QR VERIFICATION
  /// =========================

  Future<bool> verifyQR(String token) async {
    final query = await _db
        .collection('registrations')
        .where('qrToken', isEqualTo: token)
        .get();

    if (query.docs.isEmpty) return false;

    final doc = query.docs.first;

    if (doc['attended'] == true) return false;

    /// ✅ Mark attendance
    await doc.reference.update({
      'attended': true,
    });

    /// 🧾 Log attendance
    await _db.collection('attendance_logs').add({
      'userId': doc['userId'],
      'eventId': doc['eventId'],
      'time': Timestamp.now(),
      'scannedBy': FirebaseAuth.instance.currentUser?.uid,
    });

    return true;
  }

  /// =========================
  /// 📚 STUDENT DATA
  /// =========================

  Stream<QuerySnapshot> getUserRegistrations(String userId) {
    return _db
        .collection('registrations')
        .where('userId', isEqualTo: userId)
        .snapshots();
  }

  Stream<QuerySnapshot> getOrganizerEvents(String organizerId) {
    return _db
        .collection('events')
        .where('organizerId', isEqualTo: organizerId)
        .snapshots();
  }
}