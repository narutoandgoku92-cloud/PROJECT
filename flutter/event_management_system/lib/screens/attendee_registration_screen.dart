import 'package:flutter/material.dart';
import 'package:uuid/uuid.dart';
import '../models/event_model.dart';
import '../models/attendee_model.dart';
import '../services/storage_service.dart';

class AttendeeRegistrationScreen extends StatefulWidget {
  final Event event;
  const AttendeeRegistrationScreen({super.key, required this.event});

  @override
  State<AttendeeRegistrationScreen> createState() => _AttendeeRegistrationScreenState();
}

class _AttendeeRegistrationScreenState extends State<AttendeeRegistrationScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _contactController = TextEditingController();

  void _register() async {
    if (_formKey.currentState!.validate()) {
      final attendee = Attendee(
        id: const Uuid().v4(),
        eventId: widget.event.id,
        name: _nameController.text,
        emailOrPhone: _contactController.text,
        ticketId: 'TKT-${DateTime.now().millisecondsSinceEpoch}',
      );
      await StorageService.saveAttendee(attendee);
      if (mounted) {
        Navigator.pop(context);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final eventColor = Color(widget.event.colorValue);
    
    return Scaffold(
      appBar: AppBar(
        title: const Text('New Registration', style: TextStyle(fontWeight: FontWeight.bold)),
        backgroundColor: eventColor,
        foregroundColor: Colors.white,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24.0),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                'Event Access',
                style: TextStyle(color: eventColor, fontWeight: FontWeight.bold, letterSpacing: 1.2),
              ),
              const SizedBox(height: 8),
              Text(
                widget.event.name,
                style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w900),
              ),
              const SizedBox(height: 32),
              TextFormField(
                controller: _nameController,
                decoration: _inputDecoration('Attendee Full Name', Icons.person_outline, eventColor),
                validator: (value) => value!.isEmpty ? 'Name required' : null,
              ),
              const SizedBox(height: 20),
              TextFormField(
                controller: _contactController,
                decoration: _inputDecoration('Contact info', Icons.alternate_email, eventColor),
                validator: (value) => value!.isEmpty ? 'Contact required' : null,
              ),
              const SizedBox(height: 48),
              SizedBox(
                height: 60,
                child: ElevatedButton(
                  onPressed: _register,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: eventColor,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                    elevation: 4,
                  ),
                  child: const Text('Confirm Registration', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  InputDecoration _inputDecoration(String label, IconData icon, Color color) {
    return InputDecoration(
      labelText: label,
      prefixIcon: Icon(icon, color: color),
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(16)),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: BorderSide(color: color, width: 2),
      ),
    );
  }
}
