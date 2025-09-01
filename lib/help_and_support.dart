import 'package:flutter/material.dart';

class HelpAndSupportPage extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: PreferredSize(
        preferredSize: Size.fromHeight(kToolbarHeight),
        child: AppBar(
          title: Text("Help & Support"),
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
                "At KindKonnect, we are committed to providing a smooth and hassle-free experience for all our users whether you are an NGO, an organization, or an individual looking to contribute. If you have any questions, concerns, or need assistance, we are here to help!",
                style: TextStyle(fontSize: 16, color: Colors.black),
              ),
              SizedBox(height: 16),
              Text(
                "How Can We Assist You?",
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Colors.black,
                ),
              ),
              SizedBox(height: 8),
              Text(
                "🔹 For NGOs & Organizations",
                style: TextStyle(fontSize: 16, color: Colors.black),
              ),
              _buildHelpItem("• Need help registering your NGO or organization?"),
              _buildHelpItem("• Facing issues creating or managing events and donation drives?"),
              _buildHelpItem("• Have questions about volunteer recruitment or donations?"),
              SizedBox(height: 16),
              Text(
                "🔹 For Volunteers & Donors",
                style: TextStyle(fontSize: 16, color: Colors.black),
              ),
              _buildHelpItem("• Want to learn how to find and participate in volunteering opportunities?"),
              _buildHelpItem("• Need guidance on how to donate securely through the app?"),
              _buildHelpItem("• Looking for updates on past contributions and impact tracking?"),
              SizedBox(height: 16),
              Text(
                "🔹 For General App Support",
                style: TextStyle(fontSize: 16, color: Colors.black),
              ),
              _buildHelpItem("• Experiencing login or account-related issues?"),
              _buildHelpItem("• Encountering technical glitches or app functionality problems?"),
              _buildHelpItem("• Have feedback or suggestions for improvement?"),
              SizedBox(height: 16),
              Text(
                "Ways to Reach Us",
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Colors.black,
                ),
              ),
              SizedBox(height: 8),
              Text(
                "📧 Email Support: chudasamadishita28@gmail.com",
                style: TextStyle(fontSize: 16, color: Colors.black),
              ),
              Text(
                "📞 Helpline: 8451010322",
                style: TextStyle(fontSize: 16, color: Colors.black),
              ),
              Text(
                "📍 FAQs & Help Center: Browse through our comprehensive FAQ section to find answers to common queries",
                style: TextStyle(fontSize: 16, color: Colors.black),
              ),
              SizedBox(height: 16),
              Text(
                "Your feedback and suggestions help us improve KindKonnect and enhance our impact. Feel free to reach out—we’d love to hear from you!😊",
                style: TextStyle(fontSize: 16, color: Colors.black),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHelpItem(String text) {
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
