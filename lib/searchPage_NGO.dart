import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'bottom_nav_bar_NGO.dart';
import 'ngoInfo.dart';
import 'ngo_helper.dart';
import 'EventInfo.dart';
import 'EventInfoScreen.dart';

class SearchPageNGO extends StatefulWidget {
  @override
  _SearchPageState createState() => _SearchPageState();
}

class _SearchPageState extends State<SearchPageNGO> {
  TextEditingController _searchController = TextEditingController();
  List<String> _searchHistory = [];

  // Results currently shown
  List<DocumentSnapshot> _searchResults = [];
  List<DocumentSnapshot> _eventResults = [];

  // Everything loaded once from Firestore, searched locally
  List<QueryDocumentSnapshot<Map<String, dynamic>>> _allNgos = [];
  List<QueryDocumentSnapshot<Map<String, dynamic>>> _allEvents = [];

  bool _isSearching = false;
  bool _hasSearched = false;
  String? _myNgoId;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  // Safely read a lowercase text field from a nested map (may be missing)
  String _text(dynamic map, String key) {
    if (map is Map && map[key] != null) return map[key].toString().toLowerCase();
    return '';
  }

  Future<void> _loadData() async {
    try {
      final db = FirebaseFirestore.instance;
      final results = await Future.wait([
        db.collection('NGOs').get(),
        db.collection('Event').get(),
      ]);
      _myNgoId = await getCurrentNgoId();

      // Keep only finished registrations, and one entry per NGO unique ID
      final seen = <String>{};
      final ngos = <QueryDocumentSnapshot<Map<String, dynamic>>>[];
      for (final doc in results[0].docs) {
        final data = doc.data();
        if (data['uid'] is! String) continue; // registration not finished
        final key = _text(data['ngoDetails'], 'uniqueID');
        if (key.isNotEmpty && !seen.add(key)) continue; // duplicate entry
        ngos.add(doc);
      }

      if (!mounted) return;
      setState(() {
        _allNgos = ngos;
        _allEvents = results[1].docs;
      });
      _runSearch(_searchController.text);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
            content: Text("Could not load search data. Please check your connection.")),
      );
    }
  }

  void _runSearch(String query) {
    final keywords = query
        .toLowerCase()
        .split(',')
        .map((e) => e.trim())
        .where((e) => e.isNotEmpty)
        .toList();

    if (keywords.isEmpty) {
      setState(() {
        _searchResults = [];
        _eventResults = [];
        _hasSearched = false;
      });
      return;
    }

    final ngos = _allNgos.where((doc) {
      final data = doc.data();
      final details = data['ngoDetails'];
      final contact = data['contactDetails'];
      final fields = [
        _text(details, 'organizationName'),
        _text(contact, 'address'),
        _text(details, 'donationType'),
        _text(details, 'description'),
      ];
      return keywords.any((k) => fields.any((f) => f.contains(k)));
    }).toList();

    final events = _allEvents.where((doc) {
      final data = doc.data();
      final info = data['eventinfo'];
      final fields = [
        _text(info, 'eventName'),
        _text(info, 'organizer'),
        _text(info, 'location'),
        _text(info, 'description'),
        _text(info, 'date'),
      ];
      return keywords.any((k) => fields.any((f) => f.contains(k)));
    }).toList();

    setState(() {
      _searchResults = ngos;
      _eventResults = events;
      _hasSearched = true;
    });
  }

  void _onSearchSubmitted(String query) {
    query = query.trim();
    if (query.isNotEmpty && !_searchHistory.contains(query)) {
      setState(() {
        _searchHistory.insert(0, query);
        if (_searchHistory.length > 10) {
          _searchHistory.removeLast();
        }
      });
    }
    _runSearch(query);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Color(0xFFFDF6E4),
      bottomNavigationBar: BottomNavBarNGO(selectedIndex: 2),
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
              child: Column(
                children: [
                  Row(
                    children: [
                      Image.asset('assets/logo1.png', height: 40),
                      SizedBox(width: 10),
                      Text(
                        "KindKonnect",
                        style: TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.bold,
                          color: Colors.black,
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: 8),
                  Text(
                    "Connect",
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  SizedBox(height: 12),
                  Container(
                    decoration: BoxDecoration(
                      color: Color(0xFFFDF6E4),
                      borderRadius: BorderRadius.circular(25),
                      border: Border.all(color: Color(0xFF578E7E), width: 2.5),
                    ),
                    child: FocusScope(
                      child: Focus(
                        onFocusChange: (hasFocus) {
                          setState(() {
                            _isSearching = hasFocus;
                          });
                        },
                        child: TextField(
                          controller: _searchController,
                          decoration: InputDecoration(
                            hintText: "Search...",
                            prefixIcon:
                            Icon(Icons.search, color: Color(0xFF578E7E)),
                            border: InputBorder.none,
                            contentPadding: EdgeInsets.symmetric(vertical: 12),
                          ),
                          onChanged: (value) {
                            setState(() {});
                            _runSearch(value);
                          },
                          onSubmitted: _onSearchSubmitted,
                        ),
                      ),
                    ),
                  ),
                  SizedBox(height: 10),
                  if (_isSearching && _searchController.text.isEmpty)
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          "Recent Searches:",
                          style: TextStyle(
                              fontSize: 14, fontWeight: FontWeight.bold),
                        ),
                        ..._searchHistory.map((query) => Row(
                          children: [
                            Expanded(
                              child: ListTile(
                                leading:
                                Icon(Icons.history, color: Colors.grey),
                                title: Text(query),
                                onTap: () {
                                  _searchController.text = query;
                                  _onSearchSubmitted(query);
                                },
                                contentPadding: EdgeInsets.zero,
                              ),
                            ),
                            IconButton(
                              icon: Icon(Icons.close, color: Colors.grey),
                              onPressed: () {
                                setState(() {
                                  _searchHistory.remove(query);
                                });
                              },
                            ),
                          ],
                        )),
                      ],
                    ),
                ],
              ),
            ),
            SizedBox(height: 10),
            Expanded(
              child: (!_hasSearched &&
                  !_isSearching &&
                  _searchController.text.isEmpty)
                  ? _buildCategoryGrid()
                  : (_searchResults.isNotEmpty || _eventResults.isNotEmpty)
                  ? _buildSearchResults()
                  : _hasSearched
                  ? const Center(
                  child: Text("No results found",
                      style: TextStyle(fontSize: 16)))
                  : Container(),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSearchResults() {
    final ngoCount = _searchResults.length;
    return ListView.builder(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      itemCount: ngoCount + _eventResults.length,
      itemBuilder: (context, index) {
        final isEvent = index >= ngoCount;
        final doc =
        isEvent ? _eventResults[index - ngoCount] : _searchResults[index];
        final data = doc.data() as Map<String, dynamic>;

        late final String title;
        late final String body;
        late final String footer;
        late final VoidCallback onTap;

        if (isEvent) {
          final info = (data['eventinfo'] ?? {}) as Map;
          title = "Event: ${info['eventName'] ?? 'Unnamed event'}";
          body = (info['description'] ?? 'No description').toString();
          footer = "${info['date'] ?? ''}  ${info['location'] ?? ''}".trim();
          final isMine = _myNgoId != null && data['ngoId'] == _myNgoId;
          onTap = () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => isMine
                    ? EventDetailPage(eventId: doc.id)
                    : EventDetailsPage(eventId: doc.id),
              ),
            );
          };
        } else {
          final details = (data['ngoDetails'] ?? {}) as Map;
          title = "From ${details['organizationName'] ?? 'Unknown'}";
          body = (details['description'] ?? 'No description').toString();
          footer = "Donation Type: ${details['donationType'] ?? 'Unknown'}";
          onTap = () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => ngoInfoScreen(ngoId: doc.id),
              ),
            );
          };
        }

        return Card(
          color: Color(0xFFFDF6E4),
          shape: RoundedRectangleBorder(
            side: BorderSide(color: Color(0xFF578E7E), width: 2),
            borderRadius: BorderRadius.circular(8),
          ),
          child: ListTile(
            title: Text(
              title,
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            subtitle: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(height: 4),
                Text(
                  body,
                  style: TextStyle(fontSize: 14, color: Colors.black87),
                ),
                SizedBox(height: 8),
                Text(
                  footer,
                  style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                      color: Colors.black),
                ),
              ],
            ),
            onTap: onTap,
          ),
        );
      },
    );
  }

  Widget _buildCategoryGrid() {
    final List<Map<String, dynamic>> categories = [
      {'icon': Icons.currency_rupee, 'label': "Financial\nDonations", 'query': "financial,money,funds"},
      {'icon': Icons.card_giftcard, 'label': "In-Kind\nDonations", 'query': "in-kind,cloth,food,equipment"},
      {'icon': Icons.access_time, 'label': "Time &\nskills", 'query': "time,education"},
      {'icon': Icons.location_on, 'label': "Land & Property\nDonations", 'query': "land"},
      {'icon': Icons.water_drop, 'label': "Blood & Organ\nDonations", 'query': "blood"},
      {'icon': Icons.pets, 'label': "Animal Welfare\nDonation", 'query': "animal"},
      {'icon': Icons.elderly, 'label': "Old Age &\nDisability", 'query': "old age,elderly,senior citizen"},
      {'icon': Icons.female, 'label': "Women\nEmpowerment", 'query': "women"},
      {'icon': Icons.health_and_safety, 'label': "Health &\nMedical", 'query': "health"},
    ];

    return GridView.builder(
      padding: EdgeInsets.symmetric(horizontal: 20),
      itemCount: categories.length,
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 3,
        crossAxisSpacing: 8,
        mainAxisSpacing: 8,
        childAspectRatio: 0.85,
      ),
      itemBuilder: (context, index) {
        return _buildIconCategory(
          icon: categories[index]['icon'],
          label: categories[index]['label'],
          query: categories[index]['query'],
        );
      },
    );
  }

  Widget _buildIconCategory({
    required IconData icon,
    required String label,
    required String query,
  }) {
    return GestureDetector(
      onTap: () {
        _searchController.text = query;
        _onSearchSubmitted(query);
      },
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          CircleAvatar(
            radius: 28,
            backgroundColor: Color(0xFFFDF6E4),
            child: Icon(icon, size: 50, color: Color(0xFF578E7E)),
          ),
          SizedBox(height: 6),
          Text(
            label,
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 14, color: Colors.black),
          ),
        ],
      ),
    );
  }
}