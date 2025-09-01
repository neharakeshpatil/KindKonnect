import 'package:flutter/material.dart';

class AboutAppPage extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: PreferredSize(
        preferredSize: Size.fromHeight(kToolbarHeight),
        child: AppBar(
          title: Text("About KindKonnect"),
          backgroundColor: Color(0xFFFDF6E4),
          elevation: 0,
        ),
      ),
      body: Container(
        color: Color(0xFFFDF6E4), // Set the background color for the entire body
        padding: EdgeInsets.all(16.0),
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                "KindKonnect is a mobile app designed to bridge the gap between NGOs, event organizers, and individuals passionate about social impact. It enables NGOs to register, create events, and manage donation drives while helping volunteers and donors find meaningful ways to contribute.",
                style: TextStyle(fontSize: 16, color: Colors.black),
              ),
              SizedBox(height: 16),
              Text(
                "Key Features",
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Colors.black,
                ),
              ),
              SizedBox(height: 8),
              _buildFeatureItem("✅ NGO & Organization Registration – Register, showcase work, and manage events."),
              _buildFeatureItem("✅ Volunteer & Donor Participation – Easily find volunteering opportunities or donate."),
              _buildFeatureItem("✅ Event & Drive Management – Create, edit, and manage social initiatives."),
              _buildFeatureItem("✅ Real-Time Updates – Get notified about events and urgent donation needs."),
              _buildFeatureItem("✅ Image & Video Highlights – Share photos/videos to inspire engagement."),
              _buildFeatureItem("✅ Secure Donations – Safe payment gateway for verified NGOs."),
              _buildFeatureItem("✅ Community Engagement – Interact, ask questions, and share experiences."),
              _buildFeatureItem("✅ Impact Tracking – See how contributions make a difference."),
              _buildFeatureItem("✅ User-Friendly Interface – Simple design for effortless navigation."),
              SizedBox(height: 16),
              Text(
                "Security & Trust",
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Colors.black,
                ),
              ),
              SizedBox(height: 8),
              _buildFeatureItem("🔹 Verified NGOs to prevent fraud."),
              _buildFeatureItem("🔹 Secure donation system with transparency."),
              _buildFeatureItem("🔹 End-to-end encryption for data protection."),
              SizedBox(height: 16),
              Text(
                "Why Use KindKonnect?",
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Colors.black,
                ),
              ),
              SizedBox(height: 8),
              _buildFeatureItem("🔹 Easy volunteering & donations"),
              _buildFeatureItem("🔹 Verified NGOs ensure impact"),
              _buildFeatureItem("🔹 Empower change at your fingertips"),
              _buildFeatureItem("🔹 Track your contributions & stay inspired"),
              _buildFeatureItem("🔹 Join a network of changemakers"),
              SizedBox(height: 16),
              Text(
                "Be a Part of the Change!",
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Colors.black,
                ),
              ),
              SizedBox(height: 8),
              Text(
                "Join KindKonnect to support social causes, connect with NGOs, and make a real impact. 💙✨",
                style: TextStyle(fontSize: 16, color: Colors.black),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildFeatureItem(String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8.0),
      child: Row(
        children: [
          SizedBox(width: 8),
          Expanded(
            child: Text(
              text,
              style: TextStyle(fontSize: 16, color: Colors.black),
            ),
          ),
        ],
      ),
    );
  }
}


