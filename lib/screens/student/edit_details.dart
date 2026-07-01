import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class EditDetailsScreen extends StatefulWidget {
  const EditDetailsScreen({super.key});

  @override
  State<EditDetailsScreen> createState() => _EditDetailsScreenState();
}

class _EditDetailsScreenState extends State<EditDetailsScreen> {
  String selectedSem = "1";
  String selectedBranch = "ISE";
  String selectedSection = "A";
  final rollController = TextEditingController();

  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    loadUserData(); // ✅ LOAD EXISTING DATA
  }

  Future<void> loadUserData() async {
    final user = FirebaseAuth.instance.currentUser;

    final doc = await FirebaseFirestore.instance
        .collection('users')
        .doc(user!.uid)
        .get();

    final data = doc.data();

    if (data != null) {
      setState(() {
        selectedSem = data['semester'] ?? "1";
        selectedBranch = data['branch'] ?? "ISE";
        selectedSection = data['section'] ?? "A";
        rollController.text = data['roll'] ?? "";
        isLoading = false;
      });
    } else {
      setState(() => isLoading = false);
    }
  }

  Future<void> saveDetails() async {
    final user = FirebaseAuth.instance.currentUser;

    if (rollController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Enter roll number")),
      );
      return;
    }

    setState(() => isLoading = true);

    try {
      await FirebaseFirestore.instance
          .collection('users')
          .doc(user!.uid)
          .update({
        'semester': selectedSem,
        'branch': selectedBranch,
        'section': selectedSection,
        'roll': rollController.text.trim(),
      });

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Details updated successfully"),
          backgroundColor: Colors.green,
        ),
      );

      Navigator.pop(context);
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Error: $e")),
      );
    }

    setState(() => isLoading = false);
  }

  @override
  void dispose() {
    rollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (isLoading) {
      return const Scaffold(
        backgroundColor: Color(0xFF0E3B43),
        body: Center(child: CircularProgressIndicator()),
      );
    }

    return Scaffold(
      backgroundColor: const Color(0xFF0E3B43),
      appBar: AppBar(
        title: const Text("Edit Details"),
        backgroundColor: Colors.transparent,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [

            /// 🔽 SEMESTER
            DropdownButtonFormField<String>(
              value: selectedSem,
              dropdownColor: const Color(0xFF0E3B43),
              items: List.generate(8, (i) => (i + 1).toString())
                  .map((sem) => DropdownMenuItem(
                value: sem,
                child: Text("Sem $sem",
                    style: const TextStyle(color: Colors.white)),
              ))
                  .toList(),
              onChanged: (val) => setState(() => selectedSem = val!),
              decoration: const InputDecoration(
                labelText: "Semester",
                labelStyle: TextStyle(color: Colors.white70),
              ),
            ),

            const SizedBox(height: 12),

            /// 🔽 BRANCH
            DropdownButtonFormField<String>(
              value: selectedBranch,
              dropdownColor: const Color(0xFF0E3B43),
              items: ["CSE", "ISE", "ECE", "EEE", "MECH", "CIVIL"]
                  .map((b) => DropdownMenuItem(
                value: b,
                child: Text(b,
                    style: const TextStyle(color: Colors.white)),
              ))
                  .toList(),
              onChanged: (val) => setState(() => selectedBranch = val!),
              decoration: const InputDecoration(
                labelText: "Branch",
                labelStyle: TextStyle(color: Colors.white70),
              ),
            ),

            const SizedBox(height: 12),

            /// 🔽 SECTION
            DropdownButtonFormField<String>(
              value: selectedSection,
              dropdownColor: const Color(0xFF0E3B43),
              items: List.generate(26, (i) => String.fromCharCode(65 + i))
                  .map((sec) => DropdownMenuItem(
                value: sec,
                child: Text(sec,
                    style: const TextStyle(color: Colors.white)),
              ))
                  .toList(),
              onChanged: (val) => setState(() => selectedSection = val!),
              decoration: const InputDecoration(
                labelText: "Section",
                labelStyle: TextStyle(color: Colors.white70),
              ),
            ),

            const SizedBox(height: 12),

            /// 🔢 ROLL
            TextField(
              controller: rollController,
              style: const TextStyle(color: Colors.white),
              decoration: const InputDecoration(
                labelText: "Roll Number",
                labelStyle: TextStyle(color: Colors.white70),
              ),
            ),

            const SizedBox(height: 20),

            /// SAVE
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: isLoading ? null : saveDetails,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.orange,
                ),
                child: const Text(
                  "SAVE",
                  style: TextStyle(color: Colors.black),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}