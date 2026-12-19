import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'bottom_nav_bar_NGO.dart';
import 'EventInfoScreen.dart';
import 'ngo_helper.dart';

class ManageEventsPage extends StatefulWidget {
  @override
  _ManageEventsPageState createState() => _ManageEventsPageState();
}

class _ManageEventsPageState extends State<ManageEventsPage> {
  // Only this NGO's own events
  late final Stream<QuerySnapshot<Map<String, dynamic>>> _stream = _myEvents();

  Stream<QuerySnapshot<Map<String, dynamic>>> _myEvents() async* {
    final ngoId = await getCurrentNgoId();
    if (ngoId == null) return;
    yield* FirebaseFirestore.instance
        .collection('Event')
        .where('ngoId', isEqualTo: ngoId)
        .snapshots();
  }

  void _snack(String text) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));
  }

  Future<void> _confirmDelete(String eventId, String eventName) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text("Delete event?"),
        content: Text(
          "\"$eventName\" and all volunteer applications for it will be removed. This cannot be undone.",
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: Text("Cancel"),
          ),
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: Text("Delete", style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
    if (confirmed != true) return;

    try {
      final ngoId = await getCurrentNgoId();
      if (ngoId == null) throw Exception('no-ngo');

      final db = FirebaseFirestore.instance;

      // Remove the applications for this event first (in small batches)
      final responses = await db
          .collection('responses')
          .where('eventId', isEqualTo: eventId)
          .where('ngoId', isEqualTo: ngoId)
          .get();
      for (var i = 0; i < responses.docs.length; i += 400) {
        final batch = db.batch();
        for (final doc in responses.docs.skip(i).take(400)) {
          batch.delete(doc.reference);
        }
        await batch.commit();
      }

      await db.collection('Event').doc(eventId).delete();
      _snack("Event deleted");
    } catch (e) {
      _snack("Could not delete the event. Please try again.");
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Color(0xFFFDF6E4),
      appBar: AppBar(
        backgroundColor: Color(0xFFFDF6E4),
        elevation: 0,
        automaticallyImplyLeading: false, // Removes the back button
        title: Row(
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
        centerTitle: false,
      ),
      body: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Text(
                "Manage Events",
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Colors.black,
                ),
              ),
            ),
            SizedBox(height: 10),
            Expanded(
              child: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
                stream: _stream,
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return Center(child: CircularProgressIndicator());
                  }
                  if (snapshot.hasError) {
                    return Center(
                      child: Text(
                        "Could not load your events. Please check your connection and try again.",
                        textAlign: TextAlign.center,
                        style: TextStyle(fontSize: 16, color: Colors.black54),
                      ),
                    );
                  }
                  if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
                    return Center(
                      child: Text(
                        "No events available",
                        style: TextStyle(fontSize: 16, color: Colors.black54),
                      ),
                    );
                  }

                  // Newest first
                  final docs = snapshot.data!.docs.toList()
                    ..sort((a, b) {
                      final ta = a.data()['createdAt'];
                      final tb = b.data()['createdAt'];
                      if (ta is! Timestamp || tb is! Timestamp) return 0;
                      return tb.compareTo(ta);
                    });

                  return ListView(
                    padding: EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                    children: docs.map((doc) {
                      final event = doc.data();
                      final eventInfo = (event['eventinfo'] is Map)
                          ? Map<String, dynamic>.from(event['eventinfo'] as Map)
                          : <String, dynamic>{};
                      final eventId = doc.id;
                      final accepted =
                      ((event['acceptedCount'] as num?) ?? 0).toInt();

                      return GestureDetector(
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) =>
                                  EventDetailPage(eventId: eventId),
                            ),
                          );
                        },
                        child: _buildEventCard(
                          eventInfo,
                          accepted,
                              () => _confirmDelete(
                            eventId,
                            (eventInfo['eventName'] ?? 'this event').toString(),
                          ),
                        ),
                      );
                    }).toList(),
                  );
                },
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: BottomNavBarNGO(selectedIndex: 3),
    );
  }

  Widget _buildEventCard(
      Map<String, dynamic> event, int accepted, VoidCallback onDelete) {
    final required =
    int.tryParse((event['volunteersRequired'] ?? '').toString());

    return Container(
      margin: EdgeInsets.symmetric(vertical: 10),
      padding: EdgeInsets.all(12),
      decoration: BoxDecoration(
        border: Border.all(color: Color(0xFF6DA083), width: 3), // Green border
        boxShadow: [
          BoxShadow(
            color: Colors.grey.shade300,
            blurRadius: 4,
            offset: Offset(0, 2),
          ),
        ],
        color: Color(0xFFF1E5CA),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        children: [
          Icon(Icons.event, size: 40, color: Colors.black54),
          SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  (event['eventName'] ?? 'No Name').toString(),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                SizedBox(height: 4),
                Text(
                  "Date: ${event['date'] ?? 'N/A'}",
                  style: TextStyle(
                    fontSize: 14,
                    color: Colors.black87,
                  ),
                ),
                if (required != null) ...[
                  SizedBox(height: 2),
                  Text(
                    "Volunteers: $accepted / $required accepted",
                    style: TextStyle(
                      fontSize: 14,
                      color: Colors.black87,
                    ),
                  ),
                ],
              ],
            ),
          ),
          IconButton(
            tooltip: "Delete event",
            icon: Icon(Icons.delete_outline, color: Colors.red),
            onPressed: onDelete,
          ),
        ],
      ),
    );
  }
}