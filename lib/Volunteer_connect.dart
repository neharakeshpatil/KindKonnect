import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'bottom_nav_bar.dart';
import 'EventInfo.dart';

class VolunteerConnectScreen extends StatefulWidget {
  @override
  _VolunteerConnectScreenState createState() => _VolunteerConnectScreenState();
}

class _VolunteerConnectScreenState extends State<VolunteerConnectScreen> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Color(0xFFFDF6E4),
      appBar: AppBar(
        backgroundColor: Color(0xFFFDF6E4),
        elevation: 0,
        automaticallyImplyLeading: false,
        title: Column(
          children: [
            Row(
              children: [
                Image.asset(
                  'assets/logo1.png',
                  height: 40,
                ),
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
            SizedBox(height: 3),
            Text(
              'Volunteer Connect',
              style: TextStyle(
                color: Colors.black,
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
        centerTitle: true,
      ),
      body: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
        stream: FirebaseFirestore.instance.collection("Event").snapshots(),
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return Center(
              child: Padding(
                padding: EdgeInsets.all(24),
                child: Text(
                  "Could not load events. Please check your connection and try again.",
                  textAlign: TextAlign.center,
                ),
              ),
            );
          }
          if (!snapshot.hasData) {
            return Center(child: CircularProgressIndicator());
          }

          final now = DateTime.now();
          final startOfToday = DateTime(now.year, now.month, now.day);

          // Only complete, upcoming events that can accept applications
          final data = snapshot.data!.docs.where((doc) {
            final d = doc.data();
            final info = d['eventinfo'];
            if (info is! Map) return false;
            if ((d['ngoId'] ?? '').toString().isEmpty) return false;
            final date = DateTime.tryParse((info['date'] ?? '').toString());
            if (date != null && date.isBefore(startOfToday)) return false;
            return true;
          }).toList()
            ..sort((a, b) {
              final ta = a.data()['createdAt'];
              final tb = b.data()['createdAt'];
              if (ta is! Timestamp || tb is! Timestamp) return 0;
              return tb.compareTo(ta); // newest first
            });

          if (data.isEmpty) {
            return Center(
              child: Text("No upcoming events available",
                  style: TextStyle(fontSize: 16, color: Colors.black54)),
            );
          }

          return ListView.builder(
            padding: EdgeInsets.all(16),
            itemCount: data.length,
            itemBuilder: (context, index) {
              var event = data[index];
              final eventData = event.data();
              final details = Map<String, dynamic>.from(eventData['eventinfo'] as Map);

              final required =
              int.tryParse((details['volunteersRequired'] ?? '').toString());
              final accepted = ((eventData['acceptedCount'] as num?) ?? 0).toInt();
              final isFull = required != null && accepted >= required;

              return VolunteerCard(
                imageUrl: (details['imageUrl'] ?? '').toString(),
                title: (details['eventName'] ?? "No Title").toString(),
                description: (details['description'] ?? "No Description Available").toString(),
                location: (details['location'] ?? "No Location").toString(),
                isFull: isFull,
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => EventDetailsPage(eventId: event.id), // Pass event ID
                    ),
                  );
                },
              );
            },
          );
        },
      ),
      bottomNavigationBar: BottomNavBar(selectedIndex: 3),
    );
  }
}

class VolunteerCard extends StatelessWidget {
  final String imageUrl, title, description, location;
  final VoidCallback onTap;
  final bool isFull;

  VolunteerCard({
    this.isFull = false,
    required this.imageUrl,
    required this.title,
    required this.description,
    required this.location,
    required this.onTap,
  });

  Widget _placeholder() {
    return Container(
      height: 200,
      width: double.infinity,
      color: Colors.grey[300],
      child: Icon(Icons.volunteer_activism, size: 60, color: Colors.grey[600]),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      color: Color(0xFFFDF6E4),
      elevation: 2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(10),
        side: BorderSide(color: Color(0xFF578E7E), width: 2),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ClipRRect(
            borderRadius: BorderRadius.only(topLeft: Radius.circular(10), topRight: Radius.circular(10)),
            child: imageUrl.isEmpty
                ? _placeholder()
                : Image.network(
              imageUrl,
              fit: BoxFit.cover,
              height: 200,
              width: double.infinity,
              errorBuilder: (context, error, stackTrace) => _placeholder(),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                SizedBox(height: 4),
                Text(description, style: TextStyle(fontSize: 14, color: Colors.black87)),
                SizedBox(height: 8),
                Text("Location: $location",
                    style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: Colors.black)),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            child: SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: Color(0xFF578E7E),
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                ),
                onPressed: onTap,
                child: Text(isFull ? "Event Full" : "Join Event"),
              ),
            ),
          ),
        ],
      ),
    );
  }
}