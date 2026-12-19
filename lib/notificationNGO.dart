import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'ngo_helper.dart';

const Color _green = Color(0xFF578E7E);

// ---------------------------------------------------------------------------
// Helpers shared by both tabs
// ---------------------------------------------------------------------------

/// Live list of one collection (donations / responses) for the logged-in NGO.
Stream<QuerySnapshot<Map<String, dynamic>>> _ngoCollectionStream(
    String collection) async* {
  final ngoId = await getCurrentNgoId();
  if (ngoId == null) return;
  yield* FirebaseFirestore.instance
      .collection(collection)
      .where('ngoId', isEqualTo: ngoId)
      .snapshots();
}

String _statusOf(Map<String, dynamic> data) =>
    (data['status'] ?? 'pending').toString();

String _capitalize(String s) =>
    s.isEmpty ? s : '${s[0].toUpperCase()}${s.substring(1)}';

/// Newest first; items the NGO removed from its list are left out.
List<QueryDocumentSnapshot<Map<String, dynamic>>> _visibleSorted(
    QuerySnapshot<Map<String, dynamic>> snap) {
  final docs = snap.docs.where((d) => d.data()['hiddenByNgo'] != true).toList()
    ..sort((a, b) {
      final ta = a.data()['timestamp'];
      final tb = b.data()['timestamp'];
      if (ta is! Timestamp || tb is! Timestamp) return 0;
      return tb.compareTo(ta);
    });
  return docs;
}

String _two(int n) => n.toString().padLeft(2, '0');

String _formatDate(DateTime d) => '${d.day}/${d.month}/${d.year}';

String _formatClock(int h, int m) {
  final suffix = h >= 12 ? 'pm' : 'am';
  final h12 = h % 12 == 0 ? 12 : h % 12;
  return '$h12:${_two(m)} $suffix';
}

String _formatPickupDate(dynamic iso) {
  final d = DateTime.tryParse((iso ?? '').toString());
  return d == null ? 'N/A' : _formatDate(d);
}

// Saved as "H:MM" (24 hour)
String _formatPickupTime(dynamic value) {
  final parts = (value ?? '').toString().split(':');
  if (parts.length != 2) return 'N/A';
  final h = int.tryParse(parts[0]);
  final m = int.tryParse(parts[1]);
  if (h == null || m == null) return 'N/A';
  return _formatClock(h, m);
}

String _formatTimestamp(dynamic ts) {
  if (ts is! Timestamp) return 'Just now';
  final d = ts.toDate();
  return '${_formatDate(d)}, ${_formatClock(d.hour, d.minute)}';
}

/// Hide an item from the NGO's list without deleting the donor's/volunteer's record.
Future<void> _hideItem(String collection, String docId) async {
  await FirebaseFirestore.instance
      .collection(collection)
      .doc(docId)
      .update({'hiddenByNgo': true});
}

Future<void> _updateDonationStatus(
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

/// Accepting checks that the event still has room and counts the volunteer.
Future<void> _updateApplicationStatus(String docId, String status,
    String userId, String name, String eventId) async {
  final db = FirebaseFirestore.instance;
  final responseRef = db.collection('responses').doc(docId);

  if (status == 'accepted' && eventId.isNotEmpty) {
    final eventRef = db.collection('Event').doc(eventId);
    await db.runTransaction((tx) async {
      final eventSnap = await tx.get(eventRef);
      final data = eventSnap.data();
      final required = int.tryParse(
          (data?['eventinfo']?['volunteersRequired'] ?? '').toString());
      final accepted = ((data?['acceptedCount'] as num?) ?? 0).toInt();

      if (required != null && accepted >= required) {
        throw Exception('event-full');
      }
      tx.update(responseRef, {'status': status});
      tx.update(eventRef, {'acceptedCount': FieldValue.increment(1)});
    });
  } else {
    await responseRef.update({'status': status});
  }

  await db.collection('user_notifications').add({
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

class _StatusFilterBar extends StatelessWidget {
  final String selected;
  final int all;
  final int pending;
  final int accepted;
  final int rejected;
  final ValueChanged<String> onChanged;

  const _StatusFilterBar({
    required this.selected,
    required this.all,
    required this.pending,
    required this.accepted,
    required this.rejected,
    required this.onChanged,
  });

  Widget _chip(String value, String label, int count) {
    final isSelected = selected == value;
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: ChoiceChip(
        label: Text('$label ($count)'),
        selected: isSelected,
        selectedColor: _green,
        backgroundColor: const Color(0xFFF1E5CA),
        labelStyle:
        TextStyle(color: isSelected ? Colors.white : Colors.black87),
        onSelected: (_) => onChanged(value),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
      child: Row(
        children: [
          _chip('all', 'All', all),
          _chip('pending', 'Pending', pending),
          _chip('accepted', 'Accepted', accepted),
          _chip('rejected', 'Rejected', rejected),
        ],
      ),
    );
  }
}

Widget _dismissBackground() => Container(
  color: Colors.red,
  alignment: Alignment.centerRight,
  padding: const EdgeInsets.only(right: 20),
  child: const Icon(Icons.delete, color: Colors.white),
);

// ---------------------------------------------------------------------------
// Screen
// ---------------------------------------------------------------------------

class NotificationNGO extends StatelessWidget {
  const NotificationNGO({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        backgroundColor: const Color(0xFFFDF6E4),
        appBar: AppBar(
          title: const Text("Notifications"),
          backgroundColor: _green,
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

// ---------------------------------------------------------------------------
// Donations tab
// ---------------------------------------------------------------------------

class DonationNotificationTab extends StatefulWidget {
  const DonationNotificationTab({Key? key}) : super(key: key);

  @override
  State<DonationNotificationTab> createState() =>
      _DonationNotificationTabState();
}

class _DonationNotificationTabState extends State<DonationNotificationTab> {
  late final Stream<QuerySnapshot<Map<String, dynamic>>> _stream =
  _ngoCollectionStream('donations');
  String _filter = 'all';

  void _snack(String text) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));
  }

  Future<void> _setStatus(
      String docId, String status, String userId, String name) async {
    try {
      await _updateDonationStatus(docId, status, userId, name);
      _snack('Donation $status');
    } catch (e) {
      _snack('Could not update the donation. Please try again.');
    }
  }

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
      stream: _stream,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }
        if (snapshot.hasError) {
          return const Center(
            child: Padding(
              padding: EdgeInsets.all(24),
              child: Text(
                "Could not load donations. Please check your connection and try again.",
                textAlign: TextAlign.center,
              ),
            ),
          );
        }

        final List<QueryDocumentSnapshot<Map<String, dynamic>>> all =
        snapshot.hasData ? _visibleSorted(snapshot.data!) : [];
        if (all.isEmpty) {
          return const Center(child: Text("No donation notifications available."));
        }

        int countOf(String s) =>
            all.where((d) => _statusOf(d.data()) == s).length;
        final docs = _filter == 'all'
            ? all
            : all.where((d) => _statusOf(d.data()) == _filter).toList();

        return Column(
          children: [
            _StatusFilterBar(
              selected: _filter,
              all: all.length,
              pending: countOf('pending'),
              accepted: countOf('accepted'),
              rejected: countOf('rejected'),
              onChanged: (v) => setState(() => _filter = v),
            ),
            Expanded(
              child: docs.isEmpty
                  ? Center(child: Text("No $_filter donations."))
                  : ListView.builder(
                padding: const EdgeInsets.all(16),
                itemCount: docs.length,
                itemBuilder: (context, index) =>
                    _buildCard(docs[index].id, docs[index].data()),
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _buildCard(String docId, Map<String, dynamic> data) {
    final name =
        data['name'] ?? data['donorName'] ?? data['fullName'] ?? 'Unknown';
    final items = (data['donationItems'] as List<dynamic>?)?.join(", ") ?? 'N/A';
    final method = data['donationMethod'] ?? 'N/A';
    final location = data['pickupLocation'] ?? '';
    final date = _formatPickupDate(data['pickupDate']);
    final time = _formatPickupTime(data['pickupTime']);
    final status = _statusOf(data);
    final userId = data['userId'] ?? '';

    return Dismissible(
      key: Key(docId),
      direction: DismissDirection.endToStart,
      confirmDismiss: (_) async {
        try {
          await _hideItem('donations', docId);
          _snack('Removed from your list');
          return true;
        } catch (e) {
          _snack('Could not remove it. Please try again.');
          return false;
        }
      },
      background: _dismissBackground(),
      child: Card(
        margin: const EdgeInsets.symmetric(vertical: 8),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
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
                    Text("Status: ${_capitalize(status)}"),
                  ],
                ),
              ),
              const SizedBox(height: 8),
              if (status == 'pending')
                Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    TextButton.icon(
                      onPressed: () =>
                          _setStatus(docId, 'accepted', userId, name.toString()),
                      icon: const Icon(Icons.check, color: Colors.green),
                      label: const Text('Accept'),
                    ),
                    TextButton.icon(
                      onPressed: () =>
                          _setStatus(docId, 'rejected', userId, name.toString()),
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
  }
}

// ---------------------------------------------------------------------------
// Applications tab
// ---------------------------------------------------------------------------

class ApplicationNotificationTab extends StatefulWidget {
  const ApplicationNotificationTab({Key? key}) : super(key: key);

  @override
  State<ApplicationNotificationTab> createState() =>
      _ApplicationNotificationTabState();
}

class _ApplicationNotificationTabState
    extends State<ApplicationNotificationTab> {
  late final Stream<QuerySnapshot<Map<String, dynamic>>> _stream =
  _ngoCollectionStream('responses');
  String _filter = 'all';

  // Event details (name + question labels) are loaded once per event
  final Map<String, Future<Map<String, dynamic>?>> _eventCache = {};

  Future<Map<String, dynamic>?> _eventData(String eventId) {
    if (eventId.isEmpty) return Future.value(null);
    return _eventCache.putIfAbsent(eventId, () async {
      final doc = await FirebaseFirestore.instance
          .collection('Event')
          .doc(eventId)
          .get();
      return doc.data();
    });
  }

  void _snack(String text) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));
  }

  Future<void> _setStatus(String docId, String status, String userId,
      String name, String eventId) async {
    try {
      await _updateApplicationStatus(docId, status, userId, name, eventId);
      _snack('Application $status');
    } catch (e) {
      _snack(e.toString().contains('event-full')
          ? 'This event already has all the volunteers it needs.'
          : 'Could not update the application. Please try again.');
    }
  }

  // "field_3" -> 3 ; "field_2_Option" -> 2
  static final RegExp _fieldKey = RegExp(r'^field_(\d+)(?:_(.*))?$');

  int _fieldIndex(String key) {
    final m = _fieldKey.firstMatch(key);
    return m == null ? 9999 : int.parse(m.group(1)!);
  }

  String _labelFor(String key, List formFields) {
    final m = _fieldKey.firstMatch(key);
    if (m == null) return _capitalize(key.replaceAll('_', ' '));
    final i = int.parse(m.group(1)!);
    final label = (i < formFields.length && formFields[i] is Map)
        ? (formFields[i]['label'] ?? 'Question ${i + 1}').toString()
        : 'Question ${i + 1}';
    final option = m.group(2);
    return option == null ? label : '$label ($option)';
  }

  String _valueText(dynamic v) {
    if (v == null) return '-';
    if (v is Timestamp) {
      final d = v.toDate();
      final hasTime = d.hour != 0 || d.minute != 0;
      return hasTime
          ? '${_formatDate(d)}, ${_formatClock(d.hour, d.minute)}'
          : _formatDate(d);
    }
    if (v is bool) return v ? 'Yes' : 'No';
    if (v is List) return v.join(', ');
    return v.toString();
  }

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
      stream: _stream,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }
        if (snapshot.hasError) {
          return const Center(
            child: Padding(
              padding: EdgeInsets.all(24),
              child: Text(
                "Could not load applications. Please check your connection and try again.",
                textAlign: TextAlign.center,
              ),
            ),
          );
        }

        final List<QueryDocumentSnapshot<Map<String, dynamic>>> all =
        snapshot.hasData ? _visibleSorted(snapshot.data!) : [];
        if (all.isEmpty) {
          return const Center(
              child: Text("No application notifications available."));
        }

        int countOf(String s) =>
            all.where((d) => _statusOf(d.data()) == s).length;
        final docs = _filter == 'all'
            ? all
            : all.where((d) => _statusOf(d.data()) == _filter).toList();

        return Column(
          children: [
            _StatusFilterBar(
              selected: _filter,
              all: all.length,
              pending: countOf('pending'),
              accepted: countOf('accepted'),
              rejected: countOf('rejected'),
              onChanged: (v) => setState(() => _filter = v),
            ),
            Expanded(
              child: docs.isEmpty
                  ? Center(child: Text("No $_filter applications."))
                  : ListView.builder(
                padding: const EdgeInsets.all(16),
                itemCount: docs.length,
                itemBuilder: (context, index) =>
                    _buildCard(docs[index].id, docs[index].data()),
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _buildCard(String docId, Map<String, dynamic> data) {
    final formData = data['formData'] as Map<String, dynamic>?;
    final String savedName = (data['applicantName'] ?? '').toString().trim();
    final name = savedName.isNotEmpty
        ? savedName
        : (formData?['field_0'] ?? data['name'] ?? 'Unknown').toString();
    final eventId = (data['eventId'] ?? '').toString();
    final userId = (data['userId'] ?? '').toString();
    final status = _statusOf(data);

    return FutureBuilder<Map<String, dynamic>?>(
      future: _eventData(eventId),
      builder: (context, eventSnapshot) {
        final event = eventSnapshot.data;
        final done = eventSnapshot.connectionState == ConnectionState.done;
        final eventName = event?['eventinfo']?['eventName'] ??
            (done ? 'Unknown Event' : 'Loading event...');
        final formFields =
        (event?['formFields'] is List) ? event!['formFields'] as List : [];

        final entries = (formData ?? <String, dynamic>{}).entries.toList()
          ..sort((a, b) => _fieldIndex(a.key).compareTo(_fieldIndex(b.key)));

        final answers = <Widget>[];
        for (final e in entries) {
          if (e.value == false) continue; // unticked checkbox option
          answers.add(Text('${_labelFor(e.key, formFields)}: ${_valueText(e.value)}'));
        }

        return Dismissible(
          key: Key(docId),
          direction: DismissDirection.endToStart,
          confirmDismiss: (_) async {
            try {
              await _hideItem('responses', docId);
              _snack('Removed from your list');
              return true;
            } catch (e) {
              _snack('Could not remove it. Please try again.');
              return false;
            }
          },
          background: _dismissBackground(),
          child: Card(
            margin: const EdgeInsets.symmetric(vertical: 8),
            shape:
            RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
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
                        Text("Event: $eventName"),
                        ...answers,
                        Text("Applied: ${_formatTimestamp(data['timestamp'])}"),
                        Text("Status: ${_capitalize(status)}"),
                      ],
                    ),
                  ),
                  const SizedBox(height: 8),
                  if (status == 'pending')
                    Row(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        TextButton.icon(
                          onPressed: () => _setStatus(
                              docId, 'accepted', userId, name, eventId),
                          icon: const Icon(Icons.check, color: Colors.green),
                          label: const Text('Accept'),
                        ),
                        TextButton.icon(
                          onPressed: () => _setStatus(
                              docId, 'rejected', userId, name, eventId),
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
                          color:
                          status == 'accepted' ? Colors.green : Colors.red,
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
  }
}

// Helper extension for capitalizing field names
extension StringCasingExtension on String {
  String capitalize() {
    if (isEmpty) return this;
    return '${this[0].toUpperCase()}${substring(1)}';
  }
}