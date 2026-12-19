import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class EventDetailPage extends StatelessWidget {
  final String eventId;

  const EventDetailPage({Key? key, required this.eventId}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final eventRef = FirebaseFirestore.instance.collection('Event').doc(eventId);

    return Scaffold(
      backgroundColor: const Color(0xFFFDF6E4),
      body: SafeArea(
        child: FutureBuilder<DocumentSnapshot>(
          future: eventRef.get(),
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(child: CircularProgressIndicator());
            }
            if (!snapshot.hasData || !snapshot.data!.exists) {
              return const Center(child: Text('Event not found'));
            }

            var eventData = snapshot.data!.data() as Map<String, dynamic>;
            var eventInfo = eventData['eventinfo'] ?? {};
            final responseStream = FirebaseFirestore.instance
                .collection('responses')
                .where('eventId', isEqualTo: eventId)
                .where('ngoId', isEqualTo: eventData['ngoId'] ?? '')
                .snapshots();

            return SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Top Bar: Logo
                  Row(
                    children: [
                      Image.asset(
                        'assets/logo1.png',
                        height: 40,
                      ),
                      const SizedBox(width: 8),
                      const Text(
                        'KindKonnect',
                        style: TextStyle(
                          color: Colors.black,
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 10),

                  IconButton(
                    icon: const Icon(Icons.arrow_back, size: 26),
                    onPressed: () => Navigator.pop(context),
                  ),

                  // Title
                  Center(
                    child: Text(
                      eventInfo['eventName'] ?? "Event Name",
                      style: const TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                        fontFamily: 'Poppins',
                      ),
                    ),
                  ),

                  const SizedBox(height: 20),

                  // Event Image
                  ClipRRect(
                    borderRadius: BorderRadius.circular(12),
                    child: eventInfo['imageUrl'] != null
                        ? Image.network(
                      eventInfo['imageUrl'],
                      height: 180,
                      width: double.infinity,
                      fit: BoxFit.cover,
                    )
                        : Container(
                      height: 180,
                      width: double.infinity,
                      color: Colors.grey[300],
                      child: const Icon(Icons.image, size: 50, color: Colors.grey),
                    ),
                  ),

                  const SizedBox(height: 20),

                  // Description Card
                  _infoCard(
                    child: Text(
                      eventInfo['description'] ?? 'No Description Available',
                      style: const TextStyle(fontSize: 16),
                    ),
                  ),

                  const SizedBox(height: 15),

                  // Time + Organizer + VolunteersRequired Card
                  _infoCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _detailRow('⏰ Time:', eventInfo['time'] ?? 'N/A'),
                        _detailRow('🏢 Organizer:', eventInfo['organizer'] ?? 'N/A'),
                        _detailRow('🙋 Volunteers Needed:', eventInfo['volunteersRequired'] ?? 'N/A'),
                      ],
                    ),
                  ),

                  const SizedBox(height: 15),

                  // Location Card
                  _infoCard(
                    child: _detailRow('📍 Location:', eventInfo['location'] ?? 'N/A'),
                  ),

                  const SizedBox(height: 25),

                  const Text(
                    "Volunteer List",
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 10),

                  // Volunteer responses from top-level collection
                  StreamBuilder<QuerySnapshot>(
                    stream: responseStream,
                    builder: (context, responseSnapshot) {
                      if (responseSnapshot.connectionState == ConnectionState.waiting) {
                        return const Center(child: CircularProgressIndicator());
                      }

                      if (!responseSnapshot.hasData || responseSnapshot.data!.docs.isEmpty) {
                        return Center(
                          child: Text(
                            'No Volunteers Registered Yet',
                            style: TextStyle(color: Colors.grey[600]),
                          ),
                        );
                      }

                      final responses = responseSnapshot.data!.docs;

                      return Column(
                        children: responses.map((doc) {
                          final data = doc.data() as Map<String, dynamic>;
                          final formData = data['formData'] ?? {};
                          final String savedName =
                          (data['applicantName'] ?? '').toString().trim();
                          final name = savedName.isNotEmpty
                              ? savedName
                              : (formData['field_0'] ?? 'No Name').toString();
                          final status =
                          (data['status'] ?? 'pending').toString();

                          return _volunteerTile(name, status);
                        }).toList(),
                      );
                    },
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }

  // Info Card Wrapper with border
  static Widget _infoCard({required Widget child}) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: const Color(0xFFF1E5CA),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: const Color(0xFF578E7E), // Added green border
          width: 2,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 8,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: child,
    );
  }

  // Detail Row for Time/Organizer/Location
  static Widget _detailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: RichText(
        text: TextSpan(
          text: label,
          style: const TextStyle(
              color: Colors.black87, fontWeight: FontWeight.w600),
          children: [
            TextSpan(
              text: ' $value',
              style: const TextStyle(
                  color: Colors.black54, fontWeight: FontWeight.normal),
            ),
          ],
        ),
      ),
    );
  }

  // Volunteer List Tile with border
  static Widget _volunteerTile(String name, String status) {
    return Container(
      margin: const EdgeInsets.symmetric(vertical: 5),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: const Color(0xFFF1E5CA),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(
          color: const Color(0xFF578E7E), // Added green border
          width: 2,
        ),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            children: [
              const Icon(Icons.person_outline, size: 20),
              const SizedBox(width: 10),
              Text(name),
            ],
          ),
          Text(
            status.isEmpty
                ? status
                : status[0].toUpperCase() + status.substring(1),
            style: TextStyle(
              fontWeight: FontWeight.bold,
              color: status == 'accepted'
                  ? Colors.green
                  : status == 'rejected'
                  ? Colors.red
                  : Colors.orange,
            ),
          ),
        ],
      ),
    );
  }
}