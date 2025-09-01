import 'dart:async';
import 'package:flutter/material.dart';
import 'donatePage.dart';
import 'volunteer_connect.dart';
import 'bottom_nav_bar.dart';

void main() {
  runApp(KindConnectApp());
}

class KindConnectApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      home: HomePage(),
    );
  }
}

class HomePage extends StatefulWidget {
  @override
  _HomePageState createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final PageController _pageController = PageController(viewportFraction: 0.9);
  int _currentPage = 0;
  late Timer _timer;

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(Duration(seconds: 5), (Timer timer) {
      if (_currentPage < 2) {
        _currentPage++;
      } else {
        _currentPage = 0;
      }
      _pageController.animateToPage(
        _currentPage,
        duration: Duration(milliseconds: 500),
        curve: Curves.easeInOut,
      );
    });
  }

  @override
  void dispose() {
    _timer.cancel();
    _pageController.dispose();
    super.dispose();
  }

  void _navigateTo(BuildContext context, Widget page) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => page),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Color(0xFFFDF6E4),
      body: SingleChildScrollView(
        child: Column(
          children: [
            SizedBox(height: 50),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Column(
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
                  SizedBox(height: 30),
                  SizedBox(
                    height: 200,
                    child: PageView.builder(
                      controller: _pageController,
                      scrollDirection: Axis.horizontal,
                      itemCount: 3,
                      itemBuilder: (context, index) {
                        return AnimatedBuilder(
                          animation: _pageController,
                          builder: (context, child) {
                            double value = 1.0;
                            if (_pageController.position.haveDimensions) {
                              value = (_pageController.page! - index).abs();
                              value = (1 - (value * 0.3)).clamp(0.0, 1.0);
                            }
                            return Center(
                              child: Transform.scale(
                                scale: Curves.easeOut.transform(value),
                                child: Opacity(
                                  opacity: value,
                                  child: Padding(
                                    padding: EdgeInsets.symmetric(horizontal: 10),
                                    child: _buildGreenRectangle(context, index),
                                  ),
                                ),
                              ),
                            );
                          },
                        );
                      },
                    ),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(12.0),
              child: GridView.count(
                shrinkWrap: true,
                physics: NeverScrollableScrollPhysics(),
                crossAxisCount: 3,
                children: [
                  _buildIconCard(
                    icon: Icons.handshake,
                    label: "Create Positive\nImpact",
                    onTap: () => _navigateTo(context, KindFundScreen()),
                  ),
                  _buildIconCard(
                    icon: Icons.campaign,
                    label: "Raise\nAwareness",
                    onTap: () => _navigateTo(context, KindFundScreen()),
                  ),
                  _buildIconCard(
                    icon: Icons.lightbulb_outline,
                    label: "Support\nInnovations",
                    onTap: () => _navigateTo(context, KindFundScreen()),
                  ),
                  _buildIconCard(
                    icon: Icons.link,
                    label: "Build\nConnection",
                    onTap: () => _navigateTo(context, VolunteerConnectScreen()),
                  ),
                  _buildIconCard(
                    icon: Icons.school,
                    label: "Be a Role\nModel",
                    onTap: () => _navigateTo(context, VolunteerConnectScreen()),
                  ),
                  _buildIconCard(
                    icon: Icons.volunteer_activism,
                    label: "Improve\nWell-being",
                    onTap: () => _navigateTo(context, VolunteerConnectScreen()),
                  ),
                ],
              ),
            ),
            SizedBox(height: 6),
            Padding(
              padding: const EdgeInsets.all(12.0),
              child: Image.asset(
                'assets/ngo.png',
                width: double.infinity,
                fit: BoxFit.cover,
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(12.0),
              child: Text(
                '"Alone we can do so little; together we can do so much."\n - Helen Keller',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 16, fontStyle: FontStyle.italic, color: Colors.black),
              ),
            ),
            SizedBox(height: 20),
            Padding(
              padding: const EdgeInsets.all(12.0),
              child: Image.asset(
                'assets/volunteer.png',
                width: double.infinity,
                fit: BoxFit.cover,
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(12.0),
              child: Text(
                '"We make a living by what we get, but we make a life by what we give"\n - Winston Churchill',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 16, fontStyle: FontStyle.italic, color: Colors.black),
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: BottomNavBar(selectedIndex: 0),
    );
  }

  Widget _buildGreenRectangle(BuildContext context, int index) {
    List<Map<String, String>> data = [
      {
        'imagePath': 'assets/image1.png',
        'title': "In Every Donation, \n There’s a Story of Hope.",
        'subtitle': "Every donation brings\n hope and changes a life."
      },
      {
        'imagePath': 'assets/image2.png',
        'title': "Make a Difference\n Beyond Donations.",
        'subtitle': "Use your time and\n skills to create real change."
      },
      {
        'imagePath': 'assets/image3.png',
        'title': "Building Stronger\n Communities, Shaping\n Brighter Futures.",
        'subtitle': "Empowering communities to\n create a brighter future."
      },
    ];

    double screenWidth = MediaQuery.of(context).size.width;
    return Container(
      width: screenWidth,
      height: 160,
      decoration: BoxDecoration(
        color: Color(0xFF578E7E),
        borderRadius: BorderRadius.circular(20),
      ),
      padding: EdgeInsets.all(15),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                data[index]['title']!,
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                  fontFamily: "Georgia",
                ),
              ),
              SizedBox(height: 5),
              Text(
                data[index]['subtitle']!,
                style: TextStyle(
                  fontSize: 14,
                  color: Colors.white,
                ),
              ),
            ],
          ),
          Container(
            width: screenWidth * 0.15,
            height: screenWidth * 0.25,
            decoration: BoxDecoration(
              image: DecorationImage(
                image: AssetImage(data[index]['imagePath']!),
                fit: BoxFit.contain,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildIconCard({
    required IconData icon,
    required String label,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        width: 100,
        padding: EdgeInsets.symmetric(vertical: 16),
        decoration: BoxDecoration(
          color: Color(0xFFFDF6E4),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(
          children: [
            Icon(icon, size: 40, color: Color(0xFF578E7E)),
            SizedBox(height: 8),
            Text(
              label,
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w500,
                color: Colors.black,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}
