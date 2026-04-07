import 'package:hive_flutter/hive_flutter.dart';
import '../models/event_model.dart';
import '../models/attendee_model.dart';

class StorageService {
  static const String eventBoxName = 'events';
  static const String attendeeBoxName = 'attendees';

  static Future<void> init() async {
    await Hive.initFlutter();
    await Hive.openBox(eventBoxName);
    await Hive.openBox(attendeeBoxName);
  }

  // Event methods
  static Future<void> saveEvent(Event event) async {
    final box = Hive.box(eventBoxName);
    await box.put(event.id, event.toJson());
  }

  static List<Event> getAllEvents() {
    final box = Hive.box(eventBoxName);
    return box.values.map((e) => Event.fromJson(Map<String, dynamic>.from(e))).toList();
  }

  static Future<void> deleteEvent(String eventId) async {
    final eventBox = Hive.box(eventBoxName);
    final attendeeBox = Hive.box(attendeeBoxName);
    
    // Delete event
    await eventBox.delete(eventId);
    
    // Delete all attendees for this event
    final keysToDelete = attendeeBox.keys.where((key) {
      final attendee = attendeeBox.get(key);
      return attendee['eventId'] == eventId;
    }).toList();
    
    for (var key in keysToDelete) {
      await attendeeBox.delete(key);
    }
  }

  // Attendee methods
  static Future<void> saveAttendee(Attendee attendee) async {
    final box = Hive.box(attendeeBoxName);
    await box.put(attendee.id, attendee.toJson());
  }

  static Future<void> deleteAttendee(String attendeeId) async {
    final box = Hive.box(attendeeBoxName);
    await box.delete(attendeeId);
  }

  static List<Attendee> getAttendeesForEvent(String eventId) {
    final box = Hive.box(attendeeBoxName);
    return box.values
        .where((a) => a['eventId'] == eventId)
        .map((a) => Attendee.fromJson(Map<String, dynamic>.from(a)))
        .toList();
  }
}
