import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'loginPeople.dart';
import 'editProfile.dart';
import 'morePage.dart';
import 'loadScreen.dart';

class ProfileScreen extends StatefulWidget {
  @override
  _ProfileScreenState createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  User? _user;
  Map<String, dynamic>? _userData;

  @override
  void initState() {
    super.initState();
    _fetchUserData();
  }

  Future<void> _fetchUserData() async {
    _user = _auth.currentUser;
    if (_user != null) {
      try {
        DocumentSnapshot userDoc =
        await _firestore.collection('users').doc(_user!.uid).get();

        if (userDoc.exists) {
          setState(() {
            _userData = userDoc.data() as Map<String, dynamic>;
          });
        }
      } catch (e) {
        print("Error fetching user data: $e");
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Color(0xFFFDF6E4),
      appBar: PreferredSize(
        preferredSize: Size.fromHeight(200),
        child: AppBar(
          backgroundColor: Color(0xFF578E7E),
          automaticallyImplyLeading: false,
          flexibleSpace: Stack(
            clipBehavior: Clip.none,
            children: [
              Padding(
                padding: const EdgeInsets.only(left: 16.0, right: 16.0, top: 50.0),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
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
              ),
              Align(
                alignment: Alignment.center,
                child: Padding(
                  padding: const EdgeInsets.only(top: 40.0),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Padding(
                        padding: const EdgeInsets.only(left: 20.0),
                        child: Row(
                          children: [
                            IconButton(
                              icon: Icon(Icons.arrow_back, color: Color(0xFFFDF6E4)),
                              onPressed: () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(builder: (context) => MorePage()),
                                );
                              },
                            ),
                            SizedBox(width: 8),
                            Text(
                              "My Profile",
                              style: TextStyle(
                                color: Color(0xFFFDF6E4),
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.only(right: 20.0),
                        child: IconButton(
                          icon: Icon(Icons.logout_outlined, color: Color(0xFFFDF6E4)),
                          onPressed: () {
                            _showLogoutDialog(context);
                          },
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              Positioned(
                bottom: -140,
                left: 0,
                right: 0,
                child: Center(
                  child: _buildProfileTile(context),
                ),
              ),
            ],
          ),
        ),
      ),
      body: SingleChildScrollView(
        padding: EdgeInsets.only(top: 70),
        child: Column(
          children: [
            SizedBox(height: 80),
            _buildInfoTile(Icons.location_on, "Address", _userData?["address"] ?? "Not provided"),
            _buildInfoTile(Icons.phone, "Mobile", _userData?["phone"] ?? "Not provided"),
            _buildInfoTile(Icons.email, "Email", _user?.email ?? "Not provided"),
          ],
        ),
      ),
    );
  }

  void _showLogoutDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          backgroundColor: Color(0xFFFDF6E4),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
            side: BorderSide(color: Color(0xFF578E7E)),
          ),
          title: Text(
            "Confirm Logout",
            style: TextStyle(fontWeight: FontWeight.bold, color: Colors.black),
          ),
          content: Text("Are you sure you want to logout?"),
          actions: <Widget>[
            TextButton(
              onPressed: () {
                Navigator.of(context).pop();
              },
              style: TextButton.styleFrom(
                foregroundColor: Color(0xFF578E7E),
                side: BorderSide(color: Color(0xFF578E7E)),
              ),
              child: Text("Cancel"),
            ),
            ElevatedButton(
              onPressed: () {
                Navigator.pushAndRemoveUntil(
                  context,
                  MaterialPageRoute(builder: (context) => SplashScreen()),
                      (Route<dynamic> route) => false,
                );
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: Color(0xFF578E7E),
                foregroundColor: Colors.white,
              ),
              child: Text("OK"),
            ),
          ],
        );
      },
    );
  }
  Widget _buildInfoTile(IconData icon, String title, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
      child: Container(
        padding: EdgeInsets.all(15),
        decoration: BoxDecoration(
          color: Color(0xFFFDF6E4),
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: Color(0xFFF1E5CA), width: 2.5),
        ),
        child: ListTile(
          leading: Icon(icon, color: Color(0xFF578E7E)),
          title: Text(
            title,
            style: TextStyle(color: Colors.grey),
          ),
          subtitle: Text(
            value,
            style: TextStyle(fontWeight: FontWeight.bold),
          ),
        ),
      ),
    );
  }
  /// Builds the profile tile with user details and an editable profile image.
  Widget _buildProfileTile(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      child: Container(
        padding: EdgeInsets.all(15),
        width: MediaQuery.of(context).size.width * 0.9,
        decoration: BoxDecoration(
          color: Color(0xFFFDF6E4),
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: Color(0xFFF1E5CA), width: 2.5),
        ),
        child: Column(
          children: [
            Stack(
              children: [
                /// *Circle Avatar (Tappable)*
                GestureDetector(
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (context) => EditProfileScreen()),
                    );
                  },
                  child: CircleAvatar(
                    radius: 50,
                    backgroundColor: Colors.grey.shade300,
                    child: Icon(Icons.person, size: 60, color: Colors.grey),
                  ),
                ),

                /// *Edit IconButton at Bottom-Right*
                Positioned(
                  bottom: 0,
                  right: 0,
                  child: CircleAvatar(
                    radius: 16,
                    backgroundColor: Color(0xFF578E7E),
                    child: IconButton(
                      icon: Icon(Icons.edit, color: Colors.white, size: 16),
                      padding: EdgeInsets.zero, // Removes extra padding
                      constraints: BoxConstraints(), // Ensures proper fit
                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(builder: (context) => EditProfileScreen()),
                        );
                      },
                    ),
                  ),
                ),
              ],
            ),
            SizedBox(height: 15),
            Text(
              _userData?["username"] ?? "User Name",
              style: TextStyle(
                color: Colors.black,
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),
            Text(
              _userData?["role"] ?? "Role",
              style: TextStyle(color: Colors.grey),
            ),
          ],
        ),
      ),
    );
  }
}
