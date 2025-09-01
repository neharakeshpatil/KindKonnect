import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../bottom_nav_bar_NGO.dart';
import 'ngoInfo.dart';

class SearchPageNGO extends StatefulWidget {
  @override
  _SearchPageState createState() => _SearchPageState();
}

class _SearchPageState extends State<SearchPageNGO> {
  TextEditingController _searchController = TextEditingController();
  List<String> _searchHistory = [];
  List<DocumentSnapshot> _searchResults = [];
  bool _isSearching = false;

  void _onSearchSubmitted(String query) async {
    if (query.isNotEmpty && !_searchHistory.contains(query)) {
      setState(() {
        _searchHistory.insert(0, query);
        if (_searchHistory.length > 10) {
          _searchHistory.removeLast();
        }
      });
    }

    List<String> keywords = query.toLowerCase().split(',').map((e) => e.trim()).toList();

    QuerySnapshot snapshot =
    await FirebaseFirestore.instance.collection('NGOs').get();

    List<DocumentSnapshot> filteredResults = snapshot.docs.where((doc) {
      var data = doc.data() as Map<String, dynamic>;
      String organizationName = data['ngoDetails']['organizationName']?.toLowerCase() ?? '';
      String address = data['contactDetails']['address']?.toLowerCase() ?? '';
      String donationType = data['ngoDetails']['donationType']?.toLowerCase() ?? '';
      String description = data['ngoDetails']['description']?.toLowerCase() ?? '';

      return keywords.any((keyword) =>
      organizationName.contains(keyword) ||
          address.contains(keyword) ||
          donationType.contains(keyword) ||
          description.contains(keyword));
    }).toList();

    setState(() {
      _searchResults = filteredResults;
      _isSearching = false;
    });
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
                    style:
                    TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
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
                            contentPadding:
                            EdgeInsets.symmetric(vertical: 12),
                          ),
                          onSubmitted: _onSearchSubmitted,
                        ),
                      ),
                    ),
                  ),
                  SizedBox(height: 10),
                  if (_isSearching)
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
              child: (_searchResults.isEmpty &&
                  !_isSearching &&
                  _searchController.text.isEmpty)
                  ? _buildCategoryGrid()
                  : _searchResults.isNotEmpty
                  ? _buildSearchResults()
                  : Container(),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSearchResults() {
    return ListView.builder(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      itemCount: _searchResults.length,
      itemBuilder: (context, index) {
        var data = _searchResults[index].data() as Map<String, dynamic>;
        return Card(
          color: Color(0xFFFDF6E4),
          shape: RoundedRectangleBorder(
            side: BorderSide(color: Color(0xFF578E7E), width: 2),
            borderRadius: BorderRadius.circular(8),
          ),
          child: ListTile(
            title: Text(
              "From ${data['ngoDetails']['organizationName'] ?? 'Unknown'}",
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            subtitle: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(height: 4),
                Text(
                  data['ngoDetails']['description'] ?? 'No description',
                  style: TextStyle(fontSize: 14, color: Colors.black87),
                ),
                SizedBox(height: 8),
                Text(
                  "Donation Type: ${data['ngoDetails']['donationType'] ?? 'Unknown'}",
                  style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                      color: Colors.black),
                ),
              ],
            ),
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) =>
                      ngoInfoScreen(ngoId: _searchResults[index].id),
                ),
              );
            },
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
