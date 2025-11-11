class Event {
  final int? id;
  final String title;
  final String date;
  final String location;
  final String rsvp; // 'pending', 'accepted', 'declined'

  Event({this.id, required this.title, required this.date, required this.location, this.rsvp = 'pending'});

  // Convert Event to Map
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'title': title,
      'date': date,
      'location': location,
      'rsvp': rsvp,
    };
  }

  // Convert Map to Event object
  factory Event.fromMap(Map<String, dynamic> map) {
    return Event(
      id: map['id'],
      title: map['title'],
      date: map['date'],
      location: map['location'],
      rsvp: map['rsvp'] ?? 'pending',
    );
  }
}
