class Attendee {
  final String id;
  final String eventId;
  final String name;
  final String emailOrPhone;
  final String ticketId;

  Attendee({
    required this.id,
    required this.eventId,
    required this.name,
    required this.emailOrPhone,
    required this.ticketId,
  });

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'eventId': eventId,
      'name': name,
      'emailOrPhone': emailOrPhone,
      'ticketId': ticketId,
    };
  }

  factory Attendee.fromJson(Map<String, dynamic> json) {
    return Attendee(
      id: json['id'],
      eventId: json['eventId'],
      name: json['name'],
      emailOrPhone: json['emailOrPhone'],
      ticketId: json['ticketId'],
    );
  }
}
