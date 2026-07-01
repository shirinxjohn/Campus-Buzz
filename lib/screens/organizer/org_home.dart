import 'package:flutter/material.dart';
import '../../services/auth_service.dart';
import '../../services/firestore_service.dart';
import '../../models/event_model.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'create_event.dart';
import 'scan_qr.dart';
import 'past_events.dart';
import 'edit_event.dart';
import '../auth/login_screen.dart';

class OrganizerHome extends StatefulWidget {
  const OrganizerHome({super.key});

  @override
  State<OrganizerHome> createState() => _OrganizerHomeState();
}

class _OrganizerHomeState extends State<OrganizerHome> {
  int currentIndex = 0;

  final firestore = FirestoreService();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0E3B43),

      bottomNavigationBar: BottomNavigationBar(
        currentIndex: currentIndex,
        onTap: (i) => setState(() => currentIndex = i),
        selectedItemColor: Colors.orange,
        unselectedItemColor: Colors.white70,
        backgroundColor: const Color(0xFF0E3B43),
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.event), label: "Events"),
          BottomNavigationBarItem(icon: Icon(Icons.add), label: "Create"),
          BottomNavigationBarItem(icon: Icon(Icons.qr_code_scanner), label: "Scan"),
          BottomNavigationBarItem(icon: Icon(Icons.history), label: "Past"),
          BottomNavigationBarItem(icon: Icon(Icons.settings), label: "Settings"),
        ],
      ),

      body: getScreen(),
    );
  }

  Widget getScreen() {
    switch (currentIndex) {
      case 0:
        return eventsScreen();
      case 1:
        return const CreateEventScreen();
      case 2:
        return const ScanQRScreen();
      case 3:
        return const PastEventsScreen();
      case 4:
        return settingsScreen();
      default:
        return eventsScreen();
    }
  }

  /// 📅 EVENTS LIST (FILTERED: ONLY TODAY + FUTURE)
  Widget eventsScreen() {
    return SafeArea(
      child: StreamBuilder(
        stream: firestore.getEvents(),
        builder: (context, snapshot) {
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }

          final docs = snapshot.data!.docs;

          /// ✅ DATE FILTER
          final now = DateTime.now();
          final today = DateTime(now.year, now.month, now.day);

          final events = docs
              .map((doc) => EventModel.fromDoc(doc))
              .where((event) {
            final eventDate = DateTime(
              event.date.year,
              event.date.month,
              event.date.day,
            );
            return eventDate.isAfter(today) || eventDate == today;
          })
              .toList();

          if (events.isEmpty) {
            return const Center(
              child: Text(
                "No upcoming events",
                style: TextStyle(color: Colors.white),
              ),
            );
          }

          return ListView.builder(
            padding: const EdgeInsets.all(12),
            itemCount: events.length,
            itemBuilder: (context, index) {
              final e = events[index];

              return GestureDetector(
                onTap: () {
                  final currentUserId =
                      FirebaseAuth.instance.currentUser!.uid;

                  if (e.organizerId != currentUserId) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content:
                        Text("You can only edit your own events"),
                        backgroundColor: Colors.red,
                      ),
                    );
                    return;
                  }

                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => EditEventScreen(event: e),
                    ),
                  );
                },
                child: Container(
                  margin: const EdgeInsets.only(bottom: 12),
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    border: Border.all(color: Colors.orange),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        e.title,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 5),
                      Text(
                        e.description,
                        style: const TextStyle(color: Colors.white70),
                      ),
                      const SizedBox(height: 10),
                      Row(
                        mainAxisAlignment:
                        MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            "Participants: ${e.participants.length}/${e.maxParticipants}",
                            style: const TextStyle(
                                color: Colors.white54),
                          ),
                          Text(
                            "${e.date.day}/${e.date.month}/${e.date.year}",
                            style: const TextStyle(
                                color: Colors.white54),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }

  /// ⚙️ SETTINGS
  Widget settingsScreen() {
    return Center(
      child: ElevatedButton(
        onPressed: () async {
          await AuthService().logout();

          if (!mounted) return;

          Navigator.pushAndRemoveUntil(
            context,
            MaterialPageRoute(
              builder: (_) => const LoginScreen(),
            ),
                (route) => false,
          );
        },
        style: ElevatedButton.styleFrom(
          backgroundColor: Colors.orange,
        ),
        child: const Text(
          "LOGOUT",
          style: TextStyle(color: Colors.black),
        ),
      ),
    );
  }
}