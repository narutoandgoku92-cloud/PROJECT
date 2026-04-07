import 'package:flutter/material.dart';
import '../models/event_model.dart';
import '../models/attendee_model.dart';
import '../services/storage_service.dart';
import 'attendee_registration_screen.dart';
import 'attendee_detail_screen.dart';

class AttendeeListScreen extends StatefulWidget {
  final Event event;
  const AttendeeListScreen({super.key, required this.event});

  @override
  State<AttendeeListScreen> createState() => _AttendeeListScreenState();
}

class _AttendeeListScreenState extends State<AttendeeListScreen> {
  List<Attendee> attendees = [];

  @override
  void initState() {
    super.initState();
    _loadAttendees();
  }

  void _loadAttendees() {
    setState(() {
      attendees = StorageService.getAttendeesForEvent(widget.event.id);
    });
  }

  void _deleteAttendee(String id) async {
    await StorageService.deleteAttendee(id);
    _loadAttendees();
  }

  @override
  Widget build(BuildContext context) {
    final eventColor = Color(widget.event.colorValue);
    
    return Scaffold(
      backgroundColor: Colors.grey[50],
      body: CustomScrollView(
        slivers: [
          SliverAppBar.large(
            pinned: true,
            backgroundColor: eventColor,
            foregroundColor: Colors.white,
            title: Text(widget.event.name, style: const TextStyle(fontWeight: FontWeight.bold)),
            actions: [
              IconButton(onPressed: _loadAttendees, icon: const Icon(Icons.refresh_rounded)),
            ],
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(20.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      _buildInfoBadge(Icons.calendar_month, widget.event.date, eventColor),
                      const SizedBox(width: 10),
                      _buildInfoBadge(Icons.location_on, widget.event.location, eventColor),
                    ],
                  ),
                  const SizedBox(height: 24),
                  const Text('Registered Attendees', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                ],
              ),
            ),
          ),
          attendees.isEmpty
              ? const SliverFillRemaining(
                  child: Center(child: Text('No attendees registered yet.', style: TextStyle(color: Colors.grey))),
                )
              : SliverPadding(
                  padding: const EdgeInsets.fromLTRB(20, 0, 20, 100),
                  sliver: SliverList(
                    delegate: SliverChildBuilderDelegate(
                      (context, index) {
                        final attendee = attendees[index];
                        return Card(
                          margin: const EdgeInsets.only(bottom: 12),
                          elevation: 0,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16),
                            side: BorderSide(color: eventColor.withValues(alpha: 0.1)),
                          ),
                          child: ListTile(
                            contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                            leading: CircleAvatar(
                              backgroundColor: eventColor.withValues(alpha: 0.1),
                              child: Text(
                                attendee.name.substring(0, 1).toUpperCase(),
                                style: TextStyle(color: eventColor, fontWeight: FontWeight.bold),
                              ),
                            ),
                            title: Text(attendee.name, style: const TextStyle(fontWeight: FontWeight.bold)),
                            subtitle: Text(attendee.ticketId, style: const TextStyle(fontSize: 12, color: Colors.grey)),
                            trailing: IconButton(
                              icon: const Icon(Icons.delete_outline, color: Colors.redAccent),
                              onPressed: () => _deleteAttendee(attendee.id),
                            ),
                            onTap: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) => AttendeeDetailScreen(
                                    attendee: attendee,
                                    event: widget.event,
                                  ),
                                ),
                              );
                            },
                          ),
                        );
                      },
                      childCount: attendees.length,
                    ),
                  ),
                ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () async {
          await Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => AttendeeRegistrationScreen(event: widget.event),
            ),
          );
          _loadAttendees();
        },
        label: const Text('Register Person'),
        icon: const Icon(Icons.person_add_rounded),
        backgroundColor: eventColor,
        foregroundColor: Colors.white,
      ),
    );
  }

  Widget _buildInfoBadge(IconData icon, String text, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: color),
          const SizedBox(width: 6),
          Text(text, style: TextStyle(color: color, fontWeight: FontWeight.bold, fontSize: 12)),
        ],
      ),
    );
  }
}
