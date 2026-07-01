import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:qr_flutter/qr_flutter.dart';

import '../../models/event_model.dart';
import '../../models/registration_model.dart';
import '../../services/firestore_service.dart';

class EventDetailScreen extends StatefulWidget {
  final EventModel event;

  const EventDetailScreen({super.key, required this.event});

  @override
  State<EventDetailScreen> createState() => _EventDetailScreenState();
}

class _EventDetailScreenState extends State<EventDetailScreen> {
  final firestore = FirestoreService();
  final user = FirebaseAuth.instance.currentUser;

  bool isLoading = false;
  RegistrationModel? registration;

  @override
  void initState() {
    super.initState();
    loadRegistration();
  }

  /// 🔍 Check if user already registered
  Future<void> loadRegistration() async {
    if (user == null) return;

    final query = await FirebaseFirestore.instance
        .collection('registrations')
        .where('userId', isEqualTo: user!.uid)
        .where('eventId', isEqualTo: widget.event.id)
        .get();

    if (query.docs.isNotEmpty) {
      setState(() {
        registration = RegistrationModel.fromDoc(query.docs.first);
      });
    }
  }

  /// ✅ REGISTER
  Future<void> joinEvent() async {
    if (user == null) return;

    setState(() => isLoading = true);

    try {
      await firestore.registerEvent(user!.uid, widget.event.id);

      await loadRegistration();

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Registered successfully"),
          backgroundColor: Colors.green,
        ),
      );

    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(e.toString().replaceAll("Exception: ", "")),
          backgroundColor: Colors.red,
        ),
      );
    }

    setState(() => isLoading = false);
  }

  @override
  Widget build(BuildContext context) {
    final event = widget.event;

    /// ✅ DATE LOGIC FOR QR
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);

    final eventDate = DateTime(
      event.date.year,
      event.date.month,
      event.date.day,
    );

    final isEventToday = eventDate == today;

    return Scaffold(
      backgroundColor: const Color(0xFF0E3B43),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        title: const Text("Event Details"),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [

            /// 📌 TITLE
            Text(
              event.title,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 22,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 10),

            /// 📝 DESCRIPTION
            Text(
              event.description,
              style: const TextStyle(color: Colors.white70),
            ),

            const SizedBox(height: 20),

            /// 📊 INFO
            Row(
              children: [
                infoBox(
                  "Participants",
                  "${event.participants.length}/${event.maxParticipants}",
                ),
                const SizedBox(width: 10),
                infoBox(
                  "Date",
                  "${event.date.day}/${event.date.month}/${event.date.year}",
                ),
              ],
            ),

            const SizedBox(height: 30),

            /// 🔘 JOIN BUTTON
            if (registration == null)
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: (isLoading ||
                      event.participants.length >=
                          event.maxParticipants)
                      ? null
                      : joinEvent,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.orange,
                  ),
                  child: isLoading
                      ? const CircularProgressIndicator(
                      color: Colors.black)
                      : Text(
                    event.participants.length >=
                        event.maxParticipants
                        ? "FULL"
                        : "JOIN EVENT",
                    style:
                    const TextStyle(color: Colors.black),
                  ),
                ),
              ),

            /// ⚠️ MESSAGE WHEN QR NOT AVAILABLE
            if (registration != null && !isEventToday)
              const Padding(
                padding: EdgeInsets.only(top: 10),
                child: Text(
                  "QR will be available on the day of the event.",
                  style: TextStyle(color: Colors.orange),
                ),
              ),

            /// 🔳 QR DISPLAY ONLY ON EVENT DAY
            if (registration != null && isEventToday) ...[
              const SizedBox(height: 20),

              const Text(
                "Your QR Code",
                style: TextStyle(color: Colors.white, fontSize: 18),
              ),

              const SizedBox(height: 10),

              Center(
                child: QrImageView(
                  data: registration!.qrToken,
                  size: 200,
                  backgroundColor: Colors.white,
                ),
              ),

              const SizedBox(height: 10),

              Center(
                child: Text(
                  registration!.attended
                      ? "Attendance Marked ✅"
                      : "Not Attended Yet",
                  style: TextStyle(
                    color: registration!.attended
                        ? Colors.green
                        : Colors.orange,
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  /// 📦 SMALL INFO BOX
  Widget infoBox(String title, String value) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          border: Border.all(color: Colors.orange),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Column(
          children: [
            Text(title,
                style: const TextStyle(color: Colors.white70)),
            const SizedBox(height: 5),
            Text(
              value,
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
      ),
    );
  }
}