import 'package:flutter/material.dart';
import '../../models/event_model.dart';
import '../../services/firestore_service.dart';

class EditEventScreen extends StatefulWidget {
  final EventModel event;

  const EditEventScreen({super.key, required this.event});

  @override
  State<EditEventScreen> createState() => _EditEventScreenState();
}

class _EditEventScreenState extends State<EditEventScreen> {
  late TextEditingController titleController;
  late TextEditingController descController;
  late TextEditingController maxController;

  DateTime? selectedDate;
  bool isLoading = false;

  final firestore = FirestoreService();

  @override
  void initState() {
    super.initState();

    titleController = TextEditingController(text: widget.event.title);
    descController = TextEditingController(text: widget.event.description);
    maxController =
        TextEditingController(text: widget.event.maxParticipants.toString());

    selectedDate = widget.event.date;
  }

  Future<void> pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: selectedDate!,
      firstDate: DateTime.now(),
      lastDate: DateTime(2100),
    );

    if (picked != null) {
      setState(() => selectedDate = picked);
    }
  }

  Future<void> updateEvent() async {
    final title = titleController.text.trim();
    final desc = descController.text.trim();
    final max = int.tryParse(maxController.text.trim());

    if (title.isEmpty || desc.isEmpty || selectedDate == null || max == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Fill all fields")),
      );
      return;
    }

    setState(() => isLoading = true);

    try {
      await firestore.updateEvent(widget.event.id, {
        'title': title,
        'description': desc,
        'date': selectedDate,
        'maxParticipants': max,
      });

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Event updated successfully"),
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
    titleController.dispose();
    descController.dispose();
    maxController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0E3B43),
      appBar: AppBar(
        title: const Text("Edit Event"),
        backgroundColor: Colors.transparent,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            inputField(titleController, "Title"),
            const SizedBox(height: 10),

            inputField(descController, "Description"),
            const SizedBox(height: 10),

            inputField(maxController, "Max Participants", isNumber: true),
            const SizedBox(height: 10),

            GestureDetector(
              onTap: pickDate,
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  border: Border.all(color: Colors.orange),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  "${selectedDate!.day}/${selectedDate!.month}/${selectedDate!.year}",
                  style: const TextStyle(color: Colors.white),
                ),
              ),
            ),

            const SizedBox(height: 20),

            ElevatedButton(
              onPressed: isLoading ? null : updateEvent,
              child: isLoading
                  ? const CircularProgressIndicator()
                  : const Text("UPDATE EVENT"),
            )
          ],
        ),
      ),
    );
  }

  Widget inputField(TextEditingController controller, String hint,
      {bool isNumber = false}) {
    return TextField(
      controller: controller,
      keyboardType:
      isNumber ? TextInputType.number : TextInputType.text,
      style: const TextStyle(color: Colors.white),
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: const TextStyle(color: Colors.white54),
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
    );
  }
}