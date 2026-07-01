import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import '../../models/event_model.dart';
import '../../services/auth_service.dart';
import '../../services/firestore_service.dart';

import 'my_events.dart';
import 'history.dart';
import 'edit_details.dart';
import '../common/event_detail.dart';
import '../auth/login_screen.dart';

class StudentHome extends StatefulWidget {
  const StudentHome({super.key});

  @override
  State<StudentHome> createState() => _StudentHomeState();
}

class _StudentHomeState extends State<StudentHome> {
  int currentIndex = 0;

  final firestore = FirestoreService();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0E3B43),

      /// 🔻 Bottom Navigation
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: currentIndex,
        onTap: (i) => setState(() => currentIndex = i),
        selectedItemColor: Colors.orange,
        unselectedItemColor: Colors.white70,
        backgroundColor: const Color(0xFF0E3B43),
        type: BottomNavigationBarType.fixed,
        items: const [
          BottomNavigationBarItem(
              icon: Icon(Icons.event), label: "Events"),
          BottomNavigationBarItem(
              icon: Icon(Icons.check_circle), label: "My Events"),
          BottomNavigationBarItem(
              icon: Icon(Icons.history), label: "History"),
          BottomNavigationBarItem(
              icon: Icon(Icons.settings), label: "Settings"),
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
        return const MyEventsScreen();
      case 2:
        return const HistoryScreen();
      case 3:
        return settingsScreen();
      default:
        return eventsScreen();
    }
  }

  /// 📅 EVENTS LIST (ONLY UPCOMING + TODAY)
  Widget eventsScreen() {
    return SafeArea(
      child: StreamBuilder<QuerySnapshot>(
        stream: firestore.getEvents(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
            return const Center(
              child: Text(
                "No events available",
                style: TextStyle(color: Colors.white),
              ),
            );
          }

          /// ✅ DATE FILTER LOGIC
          final now = DateTime.now();
          final today = DateTime(now.year, now.month, now.day);

          final events = snapshot.data!.docs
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
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => EventDetailScreen(event: e),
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

                      /// 📊 INFO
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
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [

          /// ✏️ EDIT DETAILS
          ElevatedButton(
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => const EditDetailsScreen(),
                ),
              );
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.orange,
            ),
            child: const Text(
              "EDIT DETAILS",
              style: TextStyle(color: Colors.black),
            ),
          ),

          const SizedBox(height: 20),

          /// 🚪 LOGOUT
          ElevatedButton(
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
        ],
      ),
    );
  }
}