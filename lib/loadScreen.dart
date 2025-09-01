import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
//import 'package:shared_preferences/shared_preferences.dart';
import 'loginPeople.dart';
import 'loginNGO.dart';
import 'homePage.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'homePage_NGO.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp();
  runApp(KindKonnectApp());
}

class KindKonnectApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'KindKonnect',
      home: SplashScreen(),
    );
  }
}

class SplashScreen extends StatefulWidget {
  @override
  _SplashScreenState createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _animation;

  @override
  @override
  void initState() {
    super.initState();

    _controller = AnimationController(
      vsync: this,
      duration: Duration(seconds: 2),
    );

    _animation = CurvedAnimation(
      parent: _controller,
      curve: Curves.easeInOut,
    );

    _controller.forward();

    Future.delayed(Duration(seconds: 3), () async {
      await _checkUserLoggedIn();
    });
  }

  Future<void> _checkUserLoggedIn() async {
    User? user = FirebaseAuth.instance.currentUser;

    if (user != null) {
      DocumentSnapshot doc = await FirebaseFirestore.instance
          .collection('NGO_Auth')
          .doc(user.uid)
          .get();

      if (doc.exists) {
        var data = doc.data() as Map<String, dynamic>;
        String role = data['role'];

        if (role == "NGO") {
          Navigator.pushReplacement(
              context, MaterialPageRoute(builder: (_) => DashboardPage()));
        } else {
          Navigator.pushReplacement(
              context, MaterialPageRoute(builder: (_) => HomePage()));
        }
      } else {
        Navigator.pushReplacement(
            context, MaterialPageRoute(builder: (_) => HomePage()));
      }
    } else {
      Navigator.pushReplacement(
          context, MaterialPageRoute(builder: (_) => OnboardingScreen()));
    }

  Future.delayed(Duration(seconds: 3), () {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (context) => OnboardingScreen()),
      );
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Color(0xFFFFFAEC),
      body: Center(
        child: FadeTransition(
          opacity: _animation,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Image.asset(
                'assets/logom.png'
              ),
              SizedBox(height: 20),
              Text(
                'KindKonnect',
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: Color.fromARGB(255, 0, 0, 0),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class OnboardingScreen extends StatefulWidget {
  @override
  _OnboardingScreenState createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final PageController _pageController = PageController();
  int _currentPage = 0;

  final List<Map<String, String>> _onboardingData = [
    {
      "image": "assets/logom.png",
      "title": "Welcome to KindKonnect",
      "description": "Connecting kind hearts with causes that need them.",
    },
    {
      "image": "assets/donate.png",
      "title": "Support Donations",
      "description": "Make meaningful contributions to impactful causes.",
    },
    {
      "image": "assets/view.png",
      "title": "Join as a Volunteer",
      "description": "Lend a hand and bring change to your community.",
    },
  ];

  void _nextPage() {
    if (_currentPage < _onboardingData.length - 1) {
      _pageController.nextPage(
        duration: Duration(milliseconds: 300),
        curve: Curves.ease,
      );
    }
  }

  void _skipToLast() {
    _pageController.animateToPage(
      _onboardingData.length - 1,
      duration: Duration(milliseconds: 300),
      curve: Curves.ease,
    );
  }

  void _navigateToNGO() {
  Navigator.push(
    context,
    MaterialPageRoute(builder: (context) => LoginScreen1()),
  );
}

  void _navigateToPeople() {
  Navigator.push(
    context,
    MaterialPageRoute(builder: (context) => LoginScreen()),
  );
}

  Future<void> checkUserRole(BuildContext context) async {
    User? user = FirebaseAuth.instance.currentUser;

    if (user != null) {
      DocumentSnapshot doc = await FirebaseFirestore.instance
          .collection('NGO_Auth')
          .doc(user.uid)
          .get();

      if (doc.exists) {
        var data = doc.data() as Map<String, dynamic>;
        String role = data['role'];

        if (role == "NGO") {
          // Navigate to NGO Dashboard
          Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => DashboardPage()));
        } else {
          // Navigate to People Home Page
          Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => HomePage()));
        }
      } else {
        // Default to People Home Page if no role found
        Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => HomePage()));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Color(0xFFFFFAEC),
      body: Column(
        children: [
          Expanded(
            child: PageView.builder(
              controller: _pageController,
              onPageChanged: (index) {
                setState(() {
                  _currentPage = index;
                });
              },
              itemCount: _onboardingData.length,
              itemBuilder: (context, index) {
                return Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Image.asset(
                      _onboardingData[index]["image"]!,
                      height: 250,
                      fit: BoxFit.contain,
                    ),
                    SizedBox(height: 30),
                    Text(
                      _onboardingData[index]["title"]!,
                      style: TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF578E7E),
                      ),
                      textAlign: TextAlign.center,
                    ),
                    SizedBox(height: 10),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16.0),
                      child: Text(
                        _onboardingData[index]["description"]!,
                        style: TextStyle(
                          fontSize: 16,
                          color: Colors.grey[800],
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ),
                  ],
                );
              },
            ),
          ),
          Padding(
            padding: const EdgeInsets.only(bottom: 16),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: List.generate(
                _onboardingData.length,
                (index) => AnimatedContainer(
                  duration: Duration(milliseconds: 300),
                  margin: EdgeInsets.symmetric(horizontal: 4),
                  height: 8,
                  width: _currentPage == index ? 20 : 8,
                  decoration: BoxDecoration(
                    color: _currentPage == index ? Color(0xFF578E7E) : Colors.grey,
                    borderRadius: BorderRadius.circular(4),
                  ),
                ),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 16.0),
            child: Row(
              children: [
                if (_currentPage < _onboardingData.length - 1) ...[
                  Expanded(
                    child: ElevatedButton(
                      onPressed: _skipToLast,
                      child: Text(
                        "Skip",
                        style: TextStyle(color: Color(0xFF578E7E)),
                      ),
                      style: ElevatedButton.styleFrom(
                      backgroundColor: Color(0xFFFFFAEC),
                      padding: EdgeInsets.symmetric(vertical: 16),
                      side: BorderSide( // Adding border color
                        color: Color(0xFF578E7E),
                        width: 2, // Adjust the border thickness if needed
                      ),
                    ),

                    ),
                  ),
                  SizedBox(width: 16),
                  Expanded(
                    child: ElevatedButton(
                      onPressed: _nextPage,
                      child: Text(
                        "Next",
                        style: TextStyle(color: Color(0xFFF5ECD5)),
                      ),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Color(0xFF578E7E),
                        padding: EdgeInsets.symmetric(vertical: 16),
                      ),
                    ),
                  ),
                ] else ...[
                  Expanded(
                    child: ElevatedButton(
                      onPressed: _navigateToNGO,
                      child: Text(
                        "NGO",
                        style: TextStyle(color: Color(0xFFF5ECD5)),
                      ),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Color(0xFF578E7E),
                        padding: EdgeInsets.symmetric(vertical: 16),
                      ),
                    ),
                  ),
                  SizedBox(width: 16),
                  Expanded(
                    child: ElevatedButton(
                      onPressed: _navigateToPeople,
                      child: Text(
                        "People",
                        style: TextStyle(color: Color(0xFFF5ECD5)),
                      ),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Color(0xFF578E7E),
                        padding: EdgeInsets.symmetric(vertical: 16),
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}
