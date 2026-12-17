import 'package:flutter/material.dart';
import 'package:kindkonnect/notificationPeople.dart';
import 'myDonations.dart';
import 'bottom_nav_bar.dart';
import 'loginPeople.dart'; // Import your login screen
import 'privacyPolicy.dart'; // Import your Privacy Policy page
import 'aboutApp.dart';
import 'help_and_support.dart';
import 'profileScreen.dart';
import 'loadScreen.dart';
import 'package:firebase_auth/firebase_auth.dart';

class MorePage extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Color(0xFFFDF6E4),
      appBar: AppBar(
        backgroundColor: Color(0xFFFDF6E4),
        elevation: 0,
        automaticallyImplyLeading: false,
        title: Row(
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
      ),
      body: Center(
        child: Container(
          width: MediaQuery.of(context).size.width * 0.9,
          padding: EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Color(0xFFEADFC6),
            borderRadius: BorderRadius.circular(16),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              _buildOption(context, "My Profile", () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => ProfileScreen()),
                );
              }),
              _buildOption(context, "Notification", () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => UserNotificationsScreen()),
                );
              }),
              _buildOption(context, "My Donations", () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => MyDonationsScreen()),
                );
              }),
              _buildOption(context, "Privacy Policy", () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => PrivacyPolicyPage()),
                );
              }),
              _buildOption(context, "Help & Support", () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => HelpAndSupportPage()),
                );
              }),
              _buildOption(context, "About App", () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => AboutAppPage()),
                );
              }),
              SizedBox(height: 20),
              _buildLogoutButton(context), // ✅ Corrected this line
            ],
          ),
        ),
      ),
      bottomNavigationBar: BottomNavBar(selectedIndex: 4),
    );
  }

  Widget _buildOption(BuildContext context, String title, VoidCallback onTap) {
    return Container(
      margin: EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: Color(0xFFFDF6E4),
        borderRadius: BorderRadius.circular(12),
      ),
      child: ListTile(
        title: Text(
          title,
          style: TextStyle(
            color: Colors.black,
            fontSize: 18,
            fontWeight: FontWeight.w500,
          ),
        ),
        trailing: Icon(Icons.arrow_forward_ios, color: Colors.black, size: 20),
        onTap: onTap,
      ),
    );
  }

  Widget _buildLogoutButton(BuildContext context) {
    return Container(
      margin: EdgeInsets.only(top: 12),
      decoration: BoxDecoration(
        color: Color(0xFFFDF6E4),
        borderRadius: BorderRadius.circular(12),
      ),
      child: ListTile(
        title: Text(
          "Logout",
          style: TextStyle(
            color: Colors.black,
            fontSize: 18,
            fontWeight: FontWeight.w500,
          ),
        ),
        trailing: Icon(Icons.logout, color: Colors.black, size: 20),
        onTap: () {
          _showLogoutConfirmation(context);
        },
      ),
    );
  }

  void _showLogoutConfirmation(BuildContext context) {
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
              onPressed: () async {
                // Sign out from Firebase
                await FirebaseAuth.instance.signOut();

                // Navigate to LoginScreen and remove previous routes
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
}