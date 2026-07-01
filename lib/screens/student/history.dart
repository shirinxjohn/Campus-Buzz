import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import '../../models/registration_model.dart';
import '../../models/event_model.dart';

class HistoryScreen extends StatelessWidget {
  const HistoryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;

    return Scaffold(
      backgroundColor: const Color(0xFF0E3B43),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        title: const Text("History"),
      ),
      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance
            .collection('registrations')
            .where('userId', isEqualTo: user!.uid)
            .snapshots(),
        builder: (context, regSnapshot) {
          if (regSnapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (!regSnapshot.hasData || regSnapshot.data!.docs.isEmpty) {
            return const Center(
              child: Text(
                "No history yet",
                style: TextStyle(color: Colors.white),
              ),
            );
          }

          final registrations = regSnapshot.data!.docs
              .map((doc) => RegistrationModel.fromDoc(doc))
              .toList();

          return FutureBuilder<List<EventModel>>(
            future: fetchEvents(registrations),
            builder: (context, eventSnapshot) {
              if (!eventSnapshot.hasData) {
                return const Center(child: CircularProgressIndicator());
              }

              final events = eventSnapshot.data!;

              if (events.isEmpty) {
                return const Center(
                  child: Text(
                    "No completed events",
                    style: TextStyle(color: Colors.white),
                  ),
                );
              }

              return ListView.builder(
                padding: const EdgeInsets.all(12),
                itemCount: events.length,
                itemBuilder: (context, index) {
                  final event = events[index];
                  final reg = registrations.firstWhere(
                          (r) => r.eventId == event.id);

                  return Container(
                    margin: const EdgeInsets.only(bottom: 12),
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      border: Border.all(color: Colors.orange),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        /// 📌 TITLE
                        Text(
                          event.title,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),

                        const SizedBox(height: 5),

                        /// 📝 DESCRIPTION
                        Text(
                          event.description,
                          style: const TextStyle(color: Colors.white70),
                        ),

                        const SizedBox(height: 10),

                        /// 📊 INFO
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              "${event.date.day}/${event.date.month}/${event.date.year}",
                              style: const TextStyle(color: Colors.white54),
                            ),
                            Text(
                              reg.attended
                                  ? "Attended ✅"
                                  : "Missed ❌",
                              style: TextStyle(
                                color: reg.attended
                                    ? Colors.green
                                    : Colors.red,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  );
                },
              );
            },
          );
        },
      ),
    );
  }

  /// 🔗 Fetch events linked to registrations
  Future<List<EventModel>> fetchEvents(
      List<RegistrationModel> regs) async {
    final db = FirebaseFirestore.instance;

    List<EventModel> events = [];

    for (var reg in regs) {
      final doc =
      await db.collection('events').doc(reg.eventId).get();

      if (doc.exists) {
        final event = EventModel.fromDoc(doc);

        /// 🔍 Only past events
        if (event.date.isBefore(DateTime.now())) {
          events.add(event);
        }
      }
    }

    return events;
  }
}