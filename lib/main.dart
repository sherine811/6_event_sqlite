import 'package:flutter/material.dart';
import 'database/database_helper.dart';
import 'models/event.dart';

void main() {
  runApp(EventInvitationApp());
}

class EventInvitationApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: '📅 Event Invitation & RSVP',
      theme: ThemeData(primarySwatch: Colors.blue),
      home: EventPage(),
      debugShowCheckedModeBanner: false,
    );
  }
}

class EventPage extends StatefulWidget {
  @override
  _EventPageState createState() => _EventPageState();
}

class _EventPageState extends State<EventPage> {
  final _titleController = TextEditingController();
  final _dateController = TextEditingController();
  final _locationController = TextEditingController();
  final dbHelper = DatabaseHelper.instance;
  List<Event> _events = [];

  @override
  void initState() {
    super.initState();
    _refreshEvents();
  }

  void _refreshEvents() async {
    final data = await dbHelper.getEvents();
    setState(() => _events = data);
  }

  void _addEvent() async {
    if (_titleController.text.isEmpty || _dateController.text.isEmpty || _locationController.text.isEmpty) return;
    await dbHelper.insertEvent(Event(
      title: _titleController.text,
      date: _dateController.text,
      location: _locationController.text,
    ));
    _titleController.clear();
    _dateController.clear();
    _locationController.clear();
    _refreshEvents();
  }

  void _updateEvent(Event event) async {
    String newRsvp = event.rsvp == 'pending' ? 'accepted' : event.rsvp == 'accepted' ? 'declined' : 'pending';
    await dbHelper.updateEvent(Event(
      id: event.id,
      title: event.title,
      date: event.date,
      location: event.location,
      rsvp: newRsvp,
    ));
    _refreshEvents();
  }

  void _deleteEvent(int id) async {
    await dbHelper.deleteEvent(id);
    _refreshEvents();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('📅 Event Invitations')),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              children: [
                TextField(
                  controller: _titleController,
                  decoration: InputDecoration(labelText: 'Event Title'),
                ),
                TextField(
                  controller: _dateController,
                  decoration: InputDecoration(labelText: 'Date (e.g., 2023-10-01)'),
                ),
                TextField(
                  controller: _locationController,
                  decoration: InputDecoration(labelText: 'Location'),
                ),
                SizedBox(height: 10),
                ElevatedButton.icon(
                  onPressed: _addEvent,
                  icon: Icon(Icons.add),
                  label: Text('Add Event'),
                ),
              ],
            ),
          ),
          Expanded(
            child: ListView.builder(
              itemCount: _events.length,
              itemBuilder: (context, index) {
                final event = _events[index];
                return Card(
                  margin: EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                  child: ListTile(
                    leading: Icon(Icons.event, color: Colors.blue),
                    title: Text('${event.title}'),
                    subtitle: Text('Date: ${event.date}\nLocation: ${event.location}\nRSVP: ${event.rsvp}'),
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        IconButton(
                            icon: Icon(Icons.check_circle, color: Colors.green),
                            onPressed: () => _updateEvent(event)),
                        IconButton(
                            icon: Icon(Icons.delete, color: Colors.red),
                            onPressed: () => _deleteEvent(event.id!)),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
