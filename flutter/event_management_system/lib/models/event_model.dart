class Event {
  final String id;
  final String name;
  final String date;
  final String location;
  final String type;
  final int colorValue; // Store color as ARGB integer

  Event({
    required this.id,
    required this.name,
    required this.date,
    required this.location,
    required this.type,
    required this.colorValue,
  });

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'date': date,
      'location': location,
      'type': type,
      'colorValue': colorValue,
    };
  }

  factory Event.fromJson(Map<String, dynamic> json) {
    return Event(
      id: json['id'],
      name: json['name'],
      date: json['date'],
      location: json['location'],
      type: json['type'],
      colorValue: json['colorValue'] ?? 0xFF673AB7, // Default to deepPurple if missing
    );
  }
}
