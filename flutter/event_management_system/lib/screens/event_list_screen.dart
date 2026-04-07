import 'package:flutter/material.dart';
import '../models/event_model.dart';
import '../services/storage_service.dart';
import 'event_creation_screen.dart';
import 'attendee_list_screen.dart';

class EventListScreen extends StatefulWidget {
  const EventListScreen({super.key});

  @override
  State<EventListScreen> createState() => _EventListScreenState();
}

class _EventListScreenState extends State<EventListScreen> {
  List<Event> events = [];

  @override
  void initState() {
    super.initState();
    _loadEvents();
  }

  void _loadEvents() {
    setState(() {
      events = StorageService.getAllEvents();
    });
  }

  void _deleteEvent(String id) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Remove Event?'),
        content: const Text('This will delete the event and all its attendees permanently.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Cancel')),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Remove', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      await StorageService.deleteEvent(id);
      _loadEvents();
    }
  }

  IconData _getIconForType(String type) {
    switch (type.toLowerCase()) {
      case 'concert': return Icons.music_note_rounded;
      case 'party': return Icons.celebration_rounded;
      case 'seminar': return Icons.school_rounded;
      case 'workshop': return Icons.architecture_rounded;
      default: return Icons.event_available_rounded;
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      backgroundColor: Colors.grey[50],
      body: CustomScrollView(
        slivers: [
          SliverAppBar.large(
            floating: true,
            pinned: true,
            stretch: true,
            backgroundColor: theme.colorScheme.surface,
            title: const Text('My Events', style: TextStyle(fontWeight: FontWeight.w900, fontSize: 28)),
            actions: [
              IconButton(onPressed: _loadEvents, icon: const Icon(Icons.refresh_rounded)),
            ],
          ),
          events.isEmpty
              ? SliverFillRemaining(
                  child: Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.calendar_today_outlined, size: 80, color: Colors.grey[300]),
                        const SizedBox(height: 16),
                        Text('No events yet', style: TextStyle(color: Colors.grey[400], fontSize: 18)),
                      ],
                    ),
                  ),
                )
              : SliverPadding(
                  padding: const EdgeInsets.fromLTRB(20, 10, 20, 100),
                  sliver: SliverList(
                    delegate: SliverChildBuilderDelegate(
                      (context, index) {
                        final event = events[index];
                        final eventColor = Color(event.colorValue);
                        return Hero(
                          tag: 'event-${event.id}',
                          child: Container(
                            margin: const EdgeInsets.only(bottom: 20),
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(24),
                              boxShadow: [
                                BoxShadow(
                                  color: eventColor.withValues(alpha: 0.15),
                                  blurRadius: 20,
                                  offset: const Offset(0, 10),
                                )
                              ],
                            ),
                            child: Material(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(24),
                              clipBehavior: Clip.antiAlias,
                              child: InkWell(
                                onTap: () async {
                                  await Navigator.push(
                                    context,
                                    MaterialPageRoute(builder: (context) => AttendeeListScreen(event: event)),
                                  );
                                  _loadEvents();
                                },
                                child: Column(
                                  children: [
                                    // Event Header with Color
                                    Container(
                                      height: 10,
                                      color: eventColor,
                                    ),
                                    Padding(
                                      padding: const EdgeInsets.all(20.0),
                                      child: Row(
                                        children: [
                                          Container(
                                            padding: const EdgeInsets.all(12),
                                            decoration: BoxDecoration(
                                              color: eventColor.withValues(alpha: 0.1),
                                              borderRadius: BorderRadius.circular(16),
                                            ),
                                            child: Icon(_getIconForType(event.type), color: eventColor, size: 30),
                                          ),
                                          const SizedBox(width: 20),
                                          Expanded(
                                            child: Column(
                                              crossAxisAlignment: CrossAxisAlignment.start,
                                              children: [
                                                Text(
                                                  event.name,
                                                  style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                                                ),
                                                const SizedBox(height: 4),
                                                Text(
                                                  '${event.type} • ${event.date}',
                                                  style: TextStyle(color: Colors.grey[600], fontWeight: FontWeight.w500),
                                                ),
                                                const SizedBox(height: 4),
                                                Row(
                                                  children: [
                                                    Icon(Icons.location_on_rounded, size: 14, color: eventColor),
                                                    const SizedBox(width: 4),
                                                    Text(event.location, style: const TextStyle(color: Colors.grey, fontSize: 13)),
                                                  ],
                                                ),
                                              ],
                                            ),
                                          ),
                                          IconButton(
                                            icon: Icon(Icons.delete_sweep_outlined, color: Colors.red[300]),
                                            onPressed: () => _deleteEvent(event.id),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        );
                      },
                      childCount: events.length,
                    ),
                  ),
                ),
        ],
      ),
      floatingActionButton: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
              color: theme.colorScheme.primary.withValues(alpha: 0.3),
              blurRadius: 15,
              offset: const Offset(0, 5),
            )
          ],
        ),
        child: FloatingActionButton.extended(
          onPressed: () async {
            await Navigator.push(context, MaterialPageRoute(builder: (context) => const EventCreationScreen()));
            _loadEvents();
          },
          label: const Text('Add Event', style: TextStyle(fontWeight: FontWeight.bold, letterSpacing: 1)),
          icon: const Icon(Icons.add_rounded, size: 28),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        ),
      ),
    );
  }
}
