import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/services.dart'; // For clipboard functionality
import 'applicationForm.dart';

class EventDetailsPage extends StatefulWidget {
  final String eventId;

  const EventDetailsPage({super.key, required this.eventId});

  @override
  _EventDetailsPageState createState() => _EventDetailsPageState();
}

class _EventDetailsPageState extends State<EventDetailsPage> {
  String eventName = "Event Name";
  String location = "Location";
  String dateTime = "Date & Time";
  String description = "Event details...";
  String imageUrl = "https://www.spjimr.org/wp-content/uploads/2023/03/beach-4-min-jpg.webp"; // Placeholder image
  TextEditingController emailController = TextEditingController();
  int? volunteersRequired;
  int acceptedCount = 0;

  bool get isFull =>
      volunteersRequired != null && acceptedCount >= volunteersRequired!;

  @override
  void initState() {
    super.initState();
    fetchEventData();
  }

  Future<void> fetchEventData() async {
    try {
      DocumentSnapshot doc = await FirebaseFirestore.instance.collection('Event').doc(widget.eventId).get();
      if (doc.exists) {
        var eventData = doc['eventinfo'];
        if (!mounted) return;
        setState(() {
          eventName = eventData['eventName'] ?? eventName;
          location = eventData['location'] ?? location;
          dateTime = "${eventData['date']} - ${eventData['time']}";
          description = eventData['description'] ?? description;
          final savedImage = (eventData['imageUrl'] ?? '').toString();
          if (savedImage.isNotEmpty) imageUrl = savedImage;
          volunteersRequired =
              int.tryParse((eventData['volunteersRequired'] ?? '').toString());
          acceptedCount =
              ((doc.data() as Map<String, dynamic>)['acceptedCount'] as num?)
                  ?.toInt() ??
                  0;
        });
      }
    } catch (e) {
      print("Error fetching event data: $e");
    }
  }

  // Function to show the Invite Dialog
  void showInviteDialog(BuildContext context) {
    String inviteLink = "https://kindkonnect.com/event/${widget.eventId}"; // Sample event invite link

    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          title: Text("Send Invite", style: TextStyle(fontWeight: FontWeight.bold)),
          backgroundColor: Color(0xFFFDF6E4),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              TextField(
                controller: emailController,
                decoration: InputDecoration(
                  labelText: "Add people with email",
                  border: OutlineInputBorder(),
                ),
              ),
              SizedBox(height: 10),
              Row(
                children: [
                  Expanded(
                    child: TextFormField(
                      readOnly: true,
                      decoration: InputDecoration(
                        border: OutlineInputBorder(),
                        hintText: inviteLink,
                      ),
                    ),
                  ),
                  IconButton(
                    icon: Icon(Icons.copy),
                    onPressed: () {
                      Clipboard.setData(ClipboardData(text: inviteLink));
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text("Invite link copied!")),
                      );
                    },
                  ),
                ],
              ),
            ],
          ),
          actions: [
            ElevatedButton(
              onPressed: () {
                Navigator.pop(context);
              },
              style: ElevatedButton.styleFrom(backgroundColor: Color(0xFF578E7E), foregroundColor: Colors.white),
              child: Text("Done"),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Color(0xFFFDF6E4),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Logo & Title
              Row(
                children: [
                  Image.asset('assets/logo1.png', height: 40),
                  SizedBox(width: 8),
                  Text(
                    'KindKonnect',
                    style: TextStyle(
                      color: Colors.black,
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),

              // Back Button
              SizedBox(height: 10),
              IconButton(
                icon: Icon(Icons.arrow_back, color: Colors.black),
                onPressed: () => Navigator.pop(context),
              ),

              SizedBox(height: 10),

              // Event Image
              ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: Image.network(
                  imageUrl,
                  height: 200,
                  width: double.infinity,
                  fit: BoxFit.cover,
                  errorBuilder: (context, error, stackTrace) => Container(
                    height: 200,
                    width: double.infinity,
                    color: Colors.grey[300],
                    child: Icon(Icons.broken_image, size: 50, color: Colors.grey[700]),
                  ),
                ),
              ),

              SizedBox(height: 10),

              // Event Title & Invite Button
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Text(
                      eventName,
                      style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  ElevatedButton(
                    onPressed: () {
                      showInviteDialog(context); // Show the invite dialog when clicked
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Color(0xFF578E7E),
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                    ),
                    child: Text("Invite"),
                  ),
                ],
              ),

              SizedBox(height: 5),

              // Location & Time
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(Icons.location_on, size: 16, color: Colors.black),
                      SizedBox(width: 4),
                      Expanded(
                        child: Text(location, style: TextStyle(color: Colors.black), overflow: TextOverflow.ellipsis),
                      ),
                    ],
                  ),
                  SizedBox(height: 4), // Spacing between location and time
                  Row(
                    children: [
                      Icon(Icons.access_time, size: 16, color: Colors.black),
                      SizedBox(width: 4),
                      Text(dateTime, style: TextStyle(color: Colors.black)),
                    ],
                  ),
                  if (volunteersRequired != null) ...[
                    SizedBox(height: 4),
                    Row(
                      children: [
                        Icon(Icons.groups, size: 16, color: isFull ? Colors.red : Colors.black),
                        SizedBox(width: 4),
                        Text(
                          isFull
                              ? "Event full - no more volunteers needed"
                              : "$acceptedCount of $volunteersRequired volunteer spots filled",
                          style: TextStyle(color: isFull ? Colors.red : Colors.black),
                        ),
                      ],
                    ),
                  ],
                ],
              ),

              SizedBox(height: 15),

              // About Section
              Text("About", style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
              SizedBox(height: 5),

              Container(
                padding: EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Color(0xFFFDF6E4),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: Color(0xFF6DA083), width: 2), // Green border
                  boxShadow: [
                    BoxShadow(
                      color: Colors.grey.shade300,
                      blurRadius: 4,
                      offset: Offset(0, 2),
                    ),
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(description, style: TextStyle(fontSize: 14)),
                    SizedBox(height: 8),
                    Text("Why Join?", style: TextStyle(fontWeight: FontWeight.bold)),
                    Text("✔ Make an impact on nature"),
                    Text("✔ Earn volunteer hours & certificates"),
                    Text("✔ Meet like-minded change makers"),
                    Text("✔ Have fun while giving back!"),
                  ],
                ),
              ),

              SizedBox(height: 20),

              // Enroll Button (Full Width)
              SizedBox(
                width: double.infinity,
                child: // In your EventDetailsPage build method, update the Enroll Now button:
                ElevatedButton(
                  onPressed: isFull
                      ? null
                      : () async {
                    await Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => ApplicationForm(eventId: widget.eventId),
                      ),
                    );
                    if (mounted) fetchEventData();
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Color(0xFF578E7E),
                    disabledBackgroundColor: Colors.grey,
                    padding: EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                  child: Text(
                    isFull ? "Event Full" : "Enroll Now",
                    style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: Colors.white
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}