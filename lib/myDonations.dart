import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

/// Lets a donor follow every donation they made: pending, accepted or rejected.
class MyDonationsScreen extends StatefulWidget {
  const MyDonationsScreen({Key? key}) : super(key: key);

  @override
  State<MyDonationsScreen> createState() => _MyDonationsScreenState();
}

class _MyDonationsScreenState extends State<MyDonationsScreen> {
  static const Color _green = Color(0xFF578E7E);
  String _filter = 'all'; // all, pending, accepted, rejected

  Stream<QuerySnapshot<Map<String, dynamic>>> _donationsStream() {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid == null) return const Stream.empty();
    return FirebaseFirestore.instance
        .collection('donations')
        .where('userId', isEqualTo: uid)
        .snapshots();
  }

  String _statusOf(Map<String, dynamic> data) =>
      (data['status'] ?? 'pending').toString();

  Color _statusColor(String status) {
    switch (status) {
      case 'accepted':
        return Colors.green;
      case 'rejected':
        return Colors.red;
      default:
        return Colors.orange;
    }
  }

  String _statusLabel(String status) =>
      status.isEmpty ? 'Pending' : status[0].toUpperCase() + status.substring(1);

  String _formatDate(DateTime d) => '${d.day}/${d.month}/${d.year}';

  String _formatSubmitted(dynamic ts) {
    if (ts is Timestamp) return _formatDate(ts.toDate());
    return '';
  }

  String _formatPickupDate(dynamic iso) {
    final d = DateTime.tryParse((iso ?? '').toString());
    return d == null ? '' : _formatDate(d);
  }

  // Saved as "H:MM" (24 hour); show it as 12 hour with am/pm
  String _formatTime(dynamic value) {
    final parts = (value ?? '').toString().split(':');
    if (parts.length != 2) return '';
    final h = int.tryParse(parts[0]);
    final m = int.tryParse(parts[1]);
    if (h == null || m == null) return '';
    final suffix = h >= 12 ? 'pm' : 'am';
    final h12 = h % 12 == 0 ? 12 : h % 12;
    return '$h12:${m.toString().padLeft(2, '0')} $suffix';
  }

  Widget _infoRow(IconData icon, String text) {
    if (text.trim().isEmpty) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.only(top: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 18, color: _green),
          const SizedBox(width: 8),
          Expanded(child: Text(text, style: const TextStyle(fontSize: 14))),
        ],
      ),
    );
  }

  Widget _filterChip(String value, String label, int count) {
    final selected = _filter == value;
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: ChoiceChip(
        label: Text('$label ($count)'),
        selected: selected,
        selectedColor: _green,
        backgroundColor: const Color(0xFFF1E5CA),
        labelStyle: TextStyle(color: selected ? Colors.white : Colors.black87),
        onSelected: (_) => setState(() => _filter = value),
      ),
    );
  }

  Widget _donationCard(Map<String, dynamic> data) {
    final status = _statusOf(data);
    final items = (data['donationItems'] is List)
        ? (data['donationItems'] as List).join(', ')
        : '';
    final method = (data['donationMethod'] ?? '').toString();
    final pickupLocation = (data['pickupLocation'] ?? '').toString();
    final date = _formatPickupDate(data['pickupDate']);
    final time = _formatTime(data['pickupTime']);
    final submitted = _formatSubmitted(data['timestamp']);

    return Card(
      margin: const EdgeInsets.symmetric(vertical: 6),
      color: const Color(0xFFF1E5CA),
      shape: RoundedRectangleBorder(
        side: const BorderSide(color: _green, width: 2),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    (data['ngoName'] ?? 'NGO').toString(),
                    style: const TextStyle(
                        fontSize: 16, fontWeight: FontWeight.bold),
                  ),
                ),
                Container(
                  padding:
                  const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: _statusColor(status).withOpacity(0.15),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: _statusColor(status)),
                  ),
                  child: Text(
                    _statusLabel(status),
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                      color: _statusColor(status),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 4),
            _infoRow(Icons.volunteer_activism, items),
            _infoRow(Icons.local_shipping_outlined, method),
            if (method == 'Pickup')
              _infoRow(Icons.location_on_outlined, pickupLocation),
            _infoRow(Icons.event, [date, time].where((e) => e.isNotEmpty).join(' at ')),
            if (submitted.isNotEmpty)
              Padding(
                padding: const EdgeInsets.only(top: 10),
                child: Text(
                  'Submitted on $submitted',
                  style: const TextStyle(fontSize: 12, color: Colors.black54),
                ),
              ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFDF6E4),
      appBar: AppBar(
        title: const Text("My Donations"),
        backgroundColor: _green,
      ),
      body: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
        stream: _donationsStream(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return const Center(
              child: Padding(
                padding: EdgeInsets.all(24),
                child: Text(
                  "Could not load your donations. Please check your connection and try again.",
                  textAlign: TextAlign.center,
                ),
              ),
            );
          }

          // Newest first (sorted here so no Firestore index is needed)
          final docs = (snapshot.data?.docs ?? []).toList()
            ..sort((a, b) {
              final ta = a.data()['timestamp'];
              final tb = b.data()['timestamp'];
              if (ta is! Timestamp || tb is! Timestamp) return 0;
              return tb.compareTo(ta);
            });

          if (docs.isEmpty) {
            return const Center(
              child: Padding(
                padding: EdgeInsets.all(24),
                child: Text(
                  "You haven't made any donations yet.",
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 16),
                ),
              ),
            );
          }

          int countOf(String s) =>
              docs.where((d) => _statusOf(d.data()) == s).length;

          final filtered = _filter == 'all'
              ? docs
              : docs.where((d) => _statusOf(d.data()) == _filter).toList();

          return Column(
            children: [
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
                child: Row(
                  children: [
                    _filterChip('all', 'All', docs.length),
                    _filterChip('pending', 'Pending', countOf('pending')),
                    _filterChip('accepted', 'Accepted', countOf('accepted')),
                    _filterChip('rejected', 'Rejected', countOf('rejected')),
                  ],
                ),
              ),
              Expanded(
                child: filtered.isEmpty
                    ? Center(
                  child: Text(
                    "No $_filter donations.",
                    style: const TextStyle(fontSize: 16),
                  ),
                )
                    : ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: filtered.length,
                  itemBuilder: (context, index) =>
                      _donationCard(filtered[index].data()),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}