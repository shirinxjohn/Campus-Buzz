import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import '../../models/event_model.dart';

class PastEventsScreen extends StatelessWidget {
  const PastEventsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;

    return Scaffold(
      backgroundColor: const Color(0xFF0E3B43),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        title: const Text("Past Events"),
      ),
      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance
            .collection('events')
            .where('organizerId', isEqualTo: user!.uid)
            .snapshots(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
            return const Center(
              child: Text(
                "No past events",
                style: TextStyle(color: Colors.white),
              ),
            );
          }

          final allEvents = snapshot.data!.docs
              .map((doc) => EventModel.fromDoc(doc))
              .toList();

          /// 🔍 Filter past events
          final pastEvents = allEvents
              .where((e) => e.date.isBefore(DateTime.now()))
              .toList();

          if (pastEvents.isEmpty) {
            return const Center(
              child: Text(
                "No past events yet",
                style: TextStyle(color: Colors.white),
              ),
            );
          }

          return ListView.builder(
            padding: const EdgeInsets.all(12),
            itemCount: pastEvents.length,
            itemBuilder: (context, index) {
              final e = pastEvents[index];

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
                      e.title,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),

                    const SizedBox(height: 5),

                    /// 📝 DESCRIPTION
                    Text(
                      e.description,
                      style: const TextStyle(color: Colors.white70),
                    ),

                    const SizedBox(height: 10),

                    /// 📊 INFO ROW
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          "Participants: ${e.participants.length}/${e.maxParticipants}",
                          style: const TextStyle(color: Colors.white54),
                        ),
                        Text(
                          "${e.date.day}/${e.date.month}/${e.date.year}",
                          style: const TextStyle(color: Colors.white54),
                        ),
                      ],
                    ),
                  ],
                ),
              );
            },
          );
        },
      ),
    );
  }
}