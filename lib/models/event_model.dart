import 'package:cloud_firestore/cloud_firestore.dart';

class EventModel {
  final String id;
  final String title;
  final String description;
  final String organizerId;
  final DateTime date;
  final int maxParticipants;
  final List<String> participants;

  EventModel({
    required this.id,
    required this.title,
    required this.description,
    required this.organizerId,
    required this.date,
    required this.maxParticipants,
    required this.participants,
  });

  factory EventModel.fromDoc(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;

    return EventModel(
      id: doc.id,
      title: data['title'] ?? '',
      description: data['description'] ?? '',
      organizerId: data['organizerId'] ?? '',
      date: (data['date'] as Timestamp?)?.toDate() ?? DateTime.now(),
      maxParticipants: data['maxParticipants'] ?? 0,
      participants: List<String>.from(data['participants'] ?? []),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'title': title,
      'description': description,
      'organizerId': organizerId,
      'date': Timestamp.fromDate(date),
      'maxParticipants': maxParticipants,
      'participants': participants,
    };
  }

  bool get isFull => participants.length >= maxParticipants;

  bool isUserRegistered(String userId) {
    return participants.contains(userId);
  }
}