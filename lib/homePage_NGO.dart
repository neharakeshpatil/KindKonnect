import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'bottom_nav_bar_NGO.dart'; // Assuming this exists
import 'eventCreationForm.dart';
import 'ngo_helper.dart';

class KindKonnectApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      home: DashboardPage(),
    );
  }
}

class DashboardPage extends StatefulWidget {
  @override
  _DashboardPageState createState() => _DashboardPageState();
}

class _DashboardPageState extends State<DashboardPage> {
  int usersCount = 0;
  int ngosCount = 0;
  int eventsCount = 0;
  int donationsCount = 0;
  int volunteersCount = 0;

  @override
  void initState() {
    super.initState();
    _fetchAllCounts();
  }

  Future<void> _fetchAllCounts() async {
    try {
      final ngoId = await getCurrentNgoId() ?? '__none__';
      final db = FirebaseFirestore.instance;

      final results = await Future.wait([
        db.collection('NGOs').get(),
        db.collection('Event').where('ngoId', isEqualTo: ngoId).get(),
        db.collection('donations').where('ngoId', isEqualTo: ngoId).get(),
        db.collection('responses').where('ngoId', isEqualTo: ngoId).get(),
      ]);

      // Supporters = distinct people who donated to or applied with this NGO
      final supporters = <String>{};
      for (final d in [...results[2].docs, ...results[3].docs]) {
        final uid = d.data()['userId'];
        if (uid is String && uid.isNotEmpty) supporters.add(uid);
      }

      if (!mounted) return;
      setState(() {
        usersCount = supporters.length;
        ngosCount = results[0].size;
        eventsCount = results[1].size;
        donationsCount = results[2].size;
        volunteersCount = results[3].size;
      });
    } catch (e) {
      debugPrint("Error fetching counts: $e");
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Color(0xFFFDF6E4),
      body: SafeArea(
        child: SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Header
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      children: [
                        Image.asset('assets/logo1.png', height: 40),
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
                  ],
                ),
                SizedBox(height: 20),
                Center(
                  child: Text(
                    "Dashboard",
                    style: TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                      color: Colors.black,
                    ),
                  ),
                ),
                SizedBox(height: 20),

                // Dashboard Cards
                GridView.count(
                  crossAxisCount: 2,
                  crossAxisSpacing: 20,
                  mainAxisSpacing: 20,
                  shrinkWrap: true,
                  physics: NeverScrollableScrollPhysics(),
                  childAspectRatio: 1,
                  children: [
                    _buildDashboardCard("Supporters", usersCount, Icons.people),
                    _buildDashboardCard("NGOs", ngosCount, Icons.business),
                    _buildDashboardCard("Events", eventsCount, Icons.event),
                    _buildDashboardCard("Donations", donationsCount, Icons.volunteer_activism),
                  ],
                ),

                SizedBox(height: 20),

                _buildVolunteersCard(volunteersCount),

                SizedBox(height: 30),

                Center(
                  child: ElevatedButton(
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(builder: (context) => EventCreationFormScreen()),
                      );
                      print('Create form clicked');
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Color(0xFF578E7E),
                      padding: EdgeInsets.symmetric(horizontal: 30, vertical: 15),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                    child: Text(
                      "+ Create your own form",
                      style: TextStyle(
                        fontSize: 18,
                        fontStyle: FontStyle.italic,
                        color: Color(0xFFF1E5CA),
                      ),
                    ),
                  ),
                ),
                SizedBox(height: 20),
              ],
            ),
          ),
        ),
      ),
      bottomNavigationBar: BottomNavBarNGO(selectedIndex: 0),
    );
  }

  Widget _buildDashboardCard(String title, int count, IconData icon) {
    return Container(
      decoration: BoxDecoration(
        color: Color(0xFFF1E5CA),
        borderRadius: BorderRadius.circular(15),
        boxShadow: [
          BoxShadow(
            color: Colors.black12,
            blurRadius: 6,
            offset: Offset(2, 2),
          ),
        ],
      ),
      padding: EdgeInsets.all(16),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, size: 40, color: Color(0xFF578E7E)),
          SizedBox(height: 12),
          Text(
            count.toString(),
            style: TextStyle(
              fontSize: 26,
              fontWeight: FontWeight.bold,
              color: Colors.black,
            ),
          ),
          SizedBox(height: 8),
          Text(
            title,
            style: TextStyle(
              fontSize: 16,
              color: Colors.black,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildVolunteersCard(int count) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Color(0xFFF1E5CA),
        borderRadius: BorderRadius.circular(15),
        boxShadow: [
          BoxShadow(
            color: Colors.black12,
            blurRadius: 6,
            offset: Offset(2, 2),
          ),
        ],
      ),
      child: Row(
        children: [
          Icon(Icons.people_alt, size: 40, color: Color(0xFF578E7E)),
          SizedBox(width: 20),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                "Volunteers Registered",
                style: TextStyle(
                  fontSize: 18,
                  color: Colors.black,
                ),
              ),
              SizedBox(height: 5),
              Text(
                count.toString(),
                style: TextStyle(
                  fontSize: 26,
                  fontWeight: FontWeight.bold,
                  color: Colors.black,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
