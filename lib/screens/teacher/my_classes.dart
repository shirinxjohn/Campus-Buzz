import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class MyClassesScreen extends StatefulWidget {
  const MyClassesScreen({super.key});

  @override
  State<MyClassesScreen> createState() => _MyClassesScreenState();
}

class _MyClassesScreenState extends State<MyClassesScreen> {
  final TextEditingController searchController = TextEditingController();

  DocumentSnapshot? student;
  List<DocumentSnapshot> logs = [];
  bool isLoading = false;

  /// 🔍 SEARCH STUDENT
  Future<void> searchStudent() async {
    final roll = searchController.text.trim();

    if (roll.isEmpty) return;

    setState(() {
      isLoading = true;
      student = null;
      logs = [];
    });

    try {
      /// 🔍 FIND STUDENT
      final userQuery = await FirebaseFirestore.instance
          .collection('users')
          .where('roll', isEqualTo: roll)
          .limit(1)
          .get();

      if (userQuery.docs.isEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Student not found")),
        );
        setState(() => isLoading = false);
        return;
      }

      final userDoc = userQuery.docs.first;

      /// 📜 GET ATTENDANCE LOGS (NO ORDER)
      final attendanceQuery = await FirebaseFirestore.instance
          .collection('attendance_logs')
          .where('userId', isEqualTo: userDoc.id)
          .get();

      setState(() {
        student = userDoc;
        logs = attendanceQuery.docs;
        isLoading = false;
      });

    } catch (e) {
      setState(() => isLoading = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Error: $e")),
      );
    }
  }

  @override
  void dispose() {
    searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0E3B43),
      appBar: AppBar(
        title: const Text("My Class"),
        backgroundColor: Colors.transparent,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [

            /// 🔍 SEARCH BAR
            TextField(
              controller: searchController,
              style: const TextStyle(color: Colors.white),
              decoration: InputDecoration(
                hintText: "Enter Roll Number",
                hintStyle: const TextStyle(color: Colors.white54),
                suffixIcon: IconButton(
                  icon: const Icon(Icons.search, color: Colors.orange),
                  onPressed: searchStudent,
                ),
                enabledBorder: OutlineInputBorder(
                  borderSide: const BorderSide(color: Colors.orange),
                  borderRadius: BorderRadius.circular(8),
                ),
                focusedBorder: OutlineInputBorder(
                  borderSide:
                  const BorderSide(color: Colors.orange, width: 2),
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
            ),

            const SizedBox(height: 20),

            /// 🔄 LOADING
            if (isLoading)
              const CircularProgressIndicator(),

            /// 👤 STUDENT + EVENTS
            if (student != null && !isLoading)
              Expanded(
                child: SingleChildScrollView(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [

                      /// 👤 STUDENT DETAILS
                      Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          border: Border.all(color: Colors.orange),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              student!['name'] ?? "No Name",
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                              ),
                            ),

                            const SizedBox(height: 6),

                            Text(
                              "Roll: ${student!['roll'] ?? "-"}",
                              style: const TextStyle(color: Colors.white70),
                            ),

                            Text(
                              "Branch: ${student!['branch'] ?? "-"}",
                              style: const TextStyle(color: Colors.white70),
                            ),

                            Text(
                              "Sem: ${student!['semester'] ?? "-"}",
                              style: const TextStyle(color: Colors.white70),
                            ),

                            Text(
                              "Section: ${student!['section'] ?? "-"}",
                              style: const TextStyle(color: Colors.white70),
                            ),
                          ],
                        ),
                      ),

                      const SizedBox(height: 16),

                      /// 📜 EVENTS TITLE
                      const Text(
                        "Attended Events",
                        style: TextStyle(
                          color: Colors.orange,
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),

                      const SizedBox(height: 10),

                      /// 📜 EVENTS LIST
                      if (logs.isEmpty)
                        const Text(
                          "No events attended",
                          style: TextStyle(color: Colors.white70),
                        ),

                      ...logs.map((log) {
                        final eventId = log['eventId'];

                        return FutureBuilder<DocumentSnapshot>(
                          future: FirebaseFirestore.instance
                              .collection('events')
                              .doc(eventId)
                              .get(),
                          builder: (context, eventSnap) {
                            if (!eventSnap.hasData) {
                              return const SizedBox();
                            }

                            final event = eventSnap.data!;

                            return Container(
                              margin: const EdgeInsets.only(bottom: 10),
                              padding: const EdgeInsets.all(12),
                              decoration: BoxDecoration(
                                border:
                                Border.all(color: Colors.orange),
                                borderRadius:
                                BorderRadius.circular(8),
                              ),
                              child: Text(
                                event['title'] ?? "Unknown Event",
                                style: const TextStyle(color: Colors.white),
                              ),
                            );
                          },
                        );
                      }).toList(),
                    ],
                  ),
                ),
              ),

            /// DEFAULT TEXT
            if (student == null && !isLoading)
              const Text(
                "Search a student by roll number",
                style: TextStyle(color: Colors.white54),
              ),
          ],
        ),
      ),
    );
  }
}