import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import '../../models/event_model.dart';
import '../../services/auth_service.dart';
import '../../services/firestore_service.dart';

import 'my_classes.dart';
import '../common/event_detail.dart';
import '../auth/login_screen.dart';

class TeacherHome extends StatefulWidget {
  const TeacherHome({super.key});

  @override
  State<TeacherHome> createState() => _TeacherHomeState();
}

class _TeacherHomeState extends State<TeacherHome> {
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
              icon: Icon(Icons.class_), label: "My Class"),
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
        return const MyClassesScreen();
      case 2:
        return settingsScreen();
      default:
        return eventsScreen();
    }
  }

  /// 📅 EVENTS (ONLY UPCOMING + TODAY)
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

          /// ✅ FILTER LOGIC ADDED HERE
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
                            style:
                            const TextStyle(color: Colors.white54),
                          ),
                          Text(
                            "${e.date.day}/${e.date.month}/${e.date.year}",
                            style:
                            const TextStyle(color: Colors.white54),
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