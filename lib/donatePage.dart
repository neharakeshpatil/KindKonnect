import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:kindkonnect/ngoInfo.dart';
import 'bottom_nav_bar.dart';

class KindFundScreen extends StatelessWidget {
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
              'KindFund',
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
        stream: FirebaseFirestore.instance.collection("NGOs").snapshots(),
        builder: (context, AsyncSnapshot<QuerySnapshot> snapshot) {
          if (snapshot.hasError) {
            return Center(
              child: Padding(
                padding: EdgeInsets.all(24),
                child: Text(
                  "Could not load NGOs. Please check your connection and try again.",
                  textAlign: TextAlign.center,
                ),
              ),
            );
          }
          if (!snapshot.hasData) {
            return Center(child: CircularProgressIndicator());
          }

          // Only NGOs that finished registration (they have a login account).
          // Half-finished registrations must not appear, because a donation
          // sent to them would never reach any NGO.
          var data = snapshot.data!.docs.where((doc) {
            final m = doc.data() as Map<String, dynamic>;
            return m['uid'] is String && m['ngoDetails'] is Map;
          }).toList();

          if (data.isEmpty) {
            return Center(child: Text("No NGOs available yet."));
          }

          return ListView.builder(
            padding: EdgeInsets.all(16),
            itemCount: data.length,
            itemBuilder: (context, index) {
              var ngo = data[index];
              var details = (ngo.data() as Map<String, dynamic>)['ngoDetails'] as Map;

              return NGOCard(
                imageUrl: (details['imageUrl'] ?? '').toString(), // Dynamic image URL from Firestore
                title: (details['organizationName'] ?? 'Unknown').toString(),
                description: (details['description'] ?? '').toString(),
                donationType: (details['donationType'] ?? 'Not specified').toString(),
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => ngoInfoScreen(
                        ngoId: ngo.id,
                      ),
                    ),
                  );
                },
              );
            },
          );
        },
      ),
      bottomNavigationBar: BottomNavBar(selectedIndex: 1),
    );
  }
}

class NGOCard extends StatelessWidget {
  final String imageUrl, title, description, donationType;
  final VoidCallback onTap;

  NGOCard({
    required this.imageUrl,
    required this.title,
    required this.description,
    required this.donationType,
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
            borderRadius: BorderRadius.only(
              topLeft: Radius.circular(10),
              topRight: Radius.circular(10),
            ),
            child: imageUrl.isNotEmpty
                ? Image.network(
              imageUrl,
              fit: BoxFit.cover,
              height: 200,
              width: double.infinity,
              errorBuilder: (context, error, stackTrace) => Container(
                height: 200,
                width: double.infinity,
                color: Colors.grey[300],
                child: Icon(Icons.broken_image, size: 60, color: Colors.grey[700]),
              ),
            )
                : Container(
              height: 200,
              width: double.infinity,
              color: Colors.grey[300],
              child: Icon(Icons.image_not_supported, size: 60, color: Colors.grey[700]),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text("From $title", style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                SizedBox(height: 4),
                Text(description, style: TextStyle(fontSize: 14, color: Colors.black87)),
                SizedBox(height: 8),
                Text(
                  "Donation Type: $donationType",
                  style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: Colors.black),
                ),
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
                child: Text("Donate now"),
              ),
            ),
          ),
        ],
      ),
    );
  }
}