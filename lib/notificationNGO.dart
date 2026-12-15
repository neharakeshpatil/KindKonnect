import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'ngo_helper.dart';

class NotificationNGO extends StatelessWidget {
  const NotificationNGO({Key? key}) : super(key: key);

  Stream<QuerySnapshot> getDonationNotifications() async* {
    final ngoId = await getCurrentNgoId();
    if (ngoId == null) return;
    yield* FirebaseFirestore.instance
        .collection('donations')
        .where('ngoId', isEqualTo: ngoId)
        .snapshots();
  }

  Stream<QuerySnapshot> getApplicationNotifications() async* {
    final ngoId = await getCurrentNgoId();
    if (ngoId == null) return;
    yield* FirebaseFirestore.instance
        .collection('responses')
        .where('ngoId', isEqualTo: ngoId)
        .snapshots();
  }

  // Update donation status and send notification to donor
  Future<void> updateDonationStatus(
      String docId, String status, String userId, String donorName) async {
    await FirebaseFirestore.instance
        .collection('donations')
        .doc(docId)
        .update({'status': status});

    await FirebaseFirestore.instance.collection('user_notifications').add({
      'userId': userId,
      'title': 'Donation $status',
      'message':
      'Hi $donorName, your donation has been ${status == 'accepted' ? 'accepted 🎉' : 'rejected ❌'} by the NGO.',
      'timestamp': FieldValue.serverTimestamp(),
      'status': 'unread',
      'type': 'donation_status',
      'donationId': docId,
    });
  }

  // Update application status and send notification to applicant
  Future<void> updateApplicationStatus(
      String docId, String status, String userId, String name) async {
    await FirebaseFirestore.instance
        .collection('responses')
        .doc(docId)
        .update({'status': status});

    await FirebaseFirestore.instance.collection('user_notifications').add({
      'userId': userId,
      'title': 'Application $status',
      'message':
      'Hi $name, your application has been ${status == 'accepted' ? 'accepted 🎉' : 'rejected ❌'} by the NGO.',
      'timestamp': FieldValue.serverTimestamp(),
      'status': 'unread',
      'type': 'application_status',
      'responseId': docId,
    });
  }

  // Delete a notification from a collection
  Future<void> deleteNotification(String collectionName, String docId) async {
    await FirebaseFirestore.instance
        .collection(collectionName)
        .doc(docId)
        .delete();
  }

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        backgroundColor: const Color(0xFFFDF6E4),
        appBar: AppBar(
          title: const Text("Notifications"),
          backgroundColor: const Color(0xFF578E7E),
          bottom: const TabBar(
            tabs: [
              Tab(text: "Donations"),
              Tab(text: "Applications"),
            ],
          ),
        ),
        body: const TabBarView(
          children: [
            DonationNotificationTab(),
            ApplicationNotificationTab(),
          ],
        ),
      ),
    );
  }
}

class DonationNotificationTab extends StatelessWidget {
  const DonationNotificationTab({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final parent = context.findAncestorWidgetOfExactType<NotificationNGO>();

    return StreamBuilder<QuerySnapshot>(
      stream: parent!.getDonationNotifications(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }
        if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
          return const Center(child: Text("No donation notifications available."));
        }

        final docs = [...snapshot.data!.docs]
          ..sort((a, b) {
            final ta = (a.data() as Map<String, dynamic>)['timestamp'];
            final tb = (b.data() as Map<String, dynamic>)['timestamp'];
            if (ta is! Timestamp || tb is! Timestamp) return 0;
            return tb.compareTo(ta);
          });
        return ListView.builder(
          padding: const EdgeInsets.all(16),
          itemCount: docs.length,
          itemBuilder: (context, index) {
            final doc = docs[index];
            final data = doc.data() as Map<String, dynamic>;
            final docId = doc.id;

            final name = data['name'] ?? data['donorName'] ?? data['fullName'] ?? 'Unknown';
            final items = (data['donationItems'] as List<dynamic>?)?.join(", ") ?? 'N/A';
            final method = data['donationMethod'] ?? 'N/A';
            final location = data['pickupLocation'] ?? '';
            final date = data['pickupDate'] ?? 'N/A';
            final time = data['pickupTime'] ?? 'N/A';
            final status = data['status'] ?? 'pending';
            final userId = data['userId'] ?? '';

            return Dismissible(
              key: Key(docId),
              direction: DismissDirection.endToStart,
              onDismissed: (_) async {
                await parent.deleteNotification('donations', docId);
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Donation notification deleted')),
                );
              },
              background: Container(
                color: Colors.red,
                alignment: Alignment.centerRight,
                padding: const EdgeInsets.only(right: 20),
                child: const Icon(Icons.delete, color: Colors.white),
              ),
              child: Card(
                margin: const EdgeInsets.symmetric(vertical: 8),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(12.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      ListTile(
                        contentPadding: EdgeInsets.zero,
                        leading: const Icon(Icons.notifications_active),
                        title: Text("Donation from $name"),
                        subtitle: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text("Items: $items"),
                            Text("Method: $method"),
                            if (method == 'Pickup') Text("Location: $location"),
                            Text("Date: $date"),
                            Text("Time: $time"),
                            Text("Status: ${status[0].toUpperCase()}${status.substring(1)}"),
                          ],
                        ),
                      ),
                      const SizedBox(height: 8),
                      if (status == 'pending')
                        Row(
                          mainAxisAlignment: MainAxisAlignment.end,
                          children: [
                            TextButton.icon(
                              onPressed: () async {
                                await parent.updateDonationStatus(docId, 'accepted', userId, name);
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(content: Text('Donation accepted')),
                                );
                              },
                              icon: const Icon(Icons.check, color: Colors.green),
                              label: const Text('Accept'),
                            ),
                            TextButton.icon(
                              onPressed: () async {
                                await parent.updateDonationStatus(docId, 'rejected', userId, name);
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(content: Text('Donation rejected')),
                                );
                              },
                              icon: const Icon(Icons.close, color: Colors.red),
                              label: const Text('Reject'),
                            ),
                          ],
                        )
                      else
                        Align(
                          alignment: Alignment.centerRight,
                          child: Text(
                            'Already $status',
                            style: TextStyle(
                              color: status == 'accepted' ? Colors.green : Colors.red,
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }
}

class ApplicationNotificationTab extends StatelessWidget {
  const ApplicationNotificationTab({Key? key}) : super(key: key);

  Future<String> getEventName(String eventId) async {
    if (eventId.isEmpty) return 'Unknown Event';
    final eventDoc =
    await FirebaseFirestore.instance.collection('Event').doc(eventId).get();
    if (eventDoc.exists) {
      final data = eventDoc.data();
      return data?['eventinfo']?['eventName'] ?? 'Unknown Event';
    }
    return 'Unknown Event';
  }

  @override
  Widget build(BuildContext context) {
    final parent = context.findAncestorWidgetOfExactType<NotificationNGO>();

    return StreamBuilder<QuerySnapshot>(
      stream: parent!.getApplicationNotifications(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }
        if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
          return const Center(child: Text("No application notifications available."));
        }

        final docs = [...snapshot.data!.docs]
          ..sort((a, b) {
            final ta = (a.data() as Map<String, dynamic>)['timestamp'];
            final tb = (b.data() as Map<String, dynamic>)['timestamp'];
            if (ta is! Timestamp || tb is! Timestamp) return 0;
            return tb.compareTo(ta);
          });
        return ListView.builder(
          padding: const EdgeInsets.all(16),
          itemCount: docs.length,
          itemBuilder: (context, index) {
            final doc = docs[index];
            final data = doc.data() as Map<String, dynamic>;
            final docId = doc.id;

            final formData = data['formData'] as Map<String, dynamic>?;
            final name = formData?['field_0'] ?? data['name'] ?? 'Unknown';
            final eventId = data['eventId'] ?? '';
            final userId = data['userId'] ?? '';
            final timestamp = data['timestamp'] != null
                ? (data['timestamp'] as Timestamp).toDate().toString()
                : 'No Timestamp';
            final status = data['status'] ?? 'pending';

            // Display all submitted fields
            List<Widget> submittedFields = [];
            if (formData != null) {
              formData.forEach((key, value) {
                submittedFields.add(Text('${key.replaceAll('_', ' ').capitalize()}: $value'));
              });
            }

            return FutureBuilder<String>(
              future: getEventName(eventId),
              builder: (context, eventSnapshot) {
                final eventName = eventSnapshot.data ?? 'Loading event...';
                return Dismissible(
                  key: Key(docId),
                  direction: DismissDirection.endToStart,
                  onDismissed: (_) async {
                    await parent.deleteNotification('responses', docId);
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Application notification deleted')),
                    );
                  },
                  background: Container(
                    color: Colors.red,
                    alignment: Alignment.centerRight,
                    padding: const EdgeInsets.only(right: 20),
                    child: const Icon(Icons.delete, color: Colors.white),
                  ),
                  child: Card(
                    margin: const EdgeInsets.symmetric(vertical: 8),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(12.0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          ListTile(
                            contentPadding: EdgeInsets.zero,
                            leading: const Icon(Icons.notifications_active),
                            title: Text("Application from $name"),
                            subtitle: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                ...submittedFields,
                                Text("Time: $timestamp"),
                                Text("Status: ${status[0].toUpperCase()}${status.substring(1)}"),
                              ],
                            ),
                          ),
                          const SizedBox(height: 8),
                          if (status == 'pending')
                            Row(
                              mainAxisAlignment: MainAxisAlignment.end,
                              children: [
                                TextButton.icon(
                                  onPressed: () async {
                                    await parent.updateApplicationStatus(
                                        docId, 'accepted', userId, name);
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      const SnackBar(content: Text('Application accepted')),
                                    );
                                  },
                                  icon: const Icon(Icons.check, color: Colors.green),
                                  label: const Text('Accept'),
                                ),
                                TextButton.icon(
                                  onPressed: () async {
                                    await parent.updateApplicationStatus(
                                        docId, 'rejected', userId, name);
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      const SnackBar(content: Text('Application rejected')),
                                    );
                                  },
                                  icon: const Icon(Icons.close, color: Colors.red),
                                  label: const Text('Reject'),
                                ),
                              ],
                            )
                          else
                            Align(
                              alignment: Alignment.centerRight,
                              child: Text(
                                'Already $status',
                                style: TextStyle(
                                  color: status == 'accepted' ? Colors.green : Colors.red,
                                ),
                              ),
                            ),
                        ],
                      ),
                    ),
                  ),
                );
              },
            );
          },
        );
      },
    );
  }
}

// Helper extension for capitalizing field names
extension StringCasingExtension on String {
  String capitalize() {
    if (isEmpty) return this;
    return '${this[0].toUpperCase()}${substring(1)}';
  }
}