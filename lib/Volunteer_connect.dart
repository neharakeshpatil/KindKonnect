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
      body: StreamBuilder(
        stream: FirebaseFirestore.instance.collection("Event").snapshots(),
        builder: (context, AsyncSnapshot<QuerySnapshot> snapshot) {
          if (!snapshot.hasData) {
            return Center(child: CircularProgressIndicator());
          }

          var data = snapshot.data!.docs;

          return ListView.builder(
            padding: EdgeInsets.all(16),
            itemCount: data.length,
            itemBuilder: (context, index) {
              var event = data[index];
              var details = event['eventinfo'];

              return VolunteerCard(
                imageUrl: details['imageUrl'] ?? "https://www.spjimr.org/wp-content/uploads/2023/03/beach-4-min-jpg.webp", // Placeholder image if null
                title: details['eventName'] ?? "No Title",
                description: details['description'] ?? "No Description Available",
                location: details['location'] ?? "No Location",
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => EventDetailsPage(eventId: event.id), // Pass event ID
                    ),
                  );// Handle event click (Navigate to event details)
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

  VolunteerCard({
    required this.imageUrl,
    required this.title,
    required this.description,
    required this.location,
    required this.onTap,
  });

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
            child: Image.network(imageUrl, fit: BoxFit.cover, height: 200, width: double.infinity),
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
                child: Text("Join Event"),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
