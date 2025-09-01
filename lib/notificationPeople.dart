import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class UserNotificationsScreen extends StatefulWidget {
  const UserNotificationsScreen({Key? key}) : super(key: key);

  @override
  _UserNotificationsScreenState createState() =>
      _UserNotificationsScreenState();
}

class _UserNotificationsScreenState extends State<UserNotificationsScreen> {
  // Get current user's notifications
  Stream<QuerySnapshot> getUserNotifications() {
    final userId = FirebaseAuth.instance.currentUser?.uid ?? '';
    if (userId.isEmpty) {
      print("No user ID found.");
      return const Stream.empty();
    }

    print("Current User ID: $userId");

    return FirebaseFirestore.instance
        .collection('user_notifications')
        .where('userId', isEqualTo: userId)
        .orderBy('timestamp', descending: true)
        .snapshots();
  }

  // Mark notification as read
  Future<void> markAsRead(String docId) async {
    await FirebaseFirestore.instance
        .collection('user_notifications')
        .doc(docId)
        .update({'status': 'read'});
  }

  // Delete notification
  Future<void> deleteNotification(String docId) async {
    await FirebaseFirestore.instance
        .collection('user_notifications')
        .doc(docId)
        .delete();
  }

  String _formatTimestamp(dynamic timestamp) {
    if (timestamp is Timestamp) {
      final date = timestamp.toDate();
      return '${date.day}/${date.month}/${date.year} ${date.hour}:${date.minute.toString().padLeft(2, '0')}';
    }
    return '';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFDF6E4),
      appBar: AppBar(
        title: const Text("Notifications"),
        backgroundColor: const Color(0xFF578E7E),
      ),
      body: StreamBuilder<QuerySnapshot>(
        stream: getUserNotifications(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (snapshot.hasError) {
            print("Firestore Error: ${snapshot.error}");
            return Center(
              child: Text('Error: ${snapshot.error}', textAlign: TextAlign.center),
            );
          }

          if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
            return const Center(child: Text("No notifications available."));
          }

          final docs = snapshot.data!.docs;

          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: docs.length,
            itemBuilder: (context, index) {
              final doc = docs[index];
              final data = doc.data() as Map<String, dynamic>;
              final docId = doc.id;
              final title = data['title'] ?? 'Notification';
              final message = data['message'] ?? '';
              final status = data['status'] ?? 'unread';
              final timestamp = data['timestamp'];
              final isUnread = status != 'read';

              print("Notification fetched: $title");

              return Dismissible(
                key: Key(docId),
                direction: DismissDirection.endToStart,
                onDismissed: (_) async {
                  await deleteNotification(docId);
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Notification deleted')),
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
                  color: isUnread ? Colors.grey[100] : Colors.white,
                  child: Padding(
                    padding: const EdgeInsets.all(12.0),
                    child: ListTile(
                      leading: Icon(
                        Icons.notifications,
                        color: isUnread ? Colors.blue : Colors.grey,
                      ),
                      title: Text(
                        title,
                        style: TextStyle(
                          fontWeight: isUnread ? FontWeight.bold : FontWeight.normal,
                        ),
                      ),
                      subtitle: Text(message),
                      trailing: Text(
                        _formatTimestamp(timestamp),
                        style: const TextStyle(fontSize: 12),
                      ),
                      onTap: () {
                        if (isUnread) {
                          markAsRead(docId);
                        }
                      },
                    ),
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}