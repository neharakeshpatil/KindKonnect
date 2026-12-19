import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'ngoAccountDetails.dart';
import 'ngoDetails.dart';
import 'validators.dart';

class ContactDetailsScreen extends StatefulWidget {
  final String ngoId;
  final String? selectedRole;

  ContactDetailsScreen({Key? key, required this.ngoId, this.selectedRole}) : super(key: key);

  @override
  _ContactDetailsScreen createState() => _ContactDetailsScreen();
}

class _ContactDetailsScreen extends State<ContactDetailsScreen> {
  final TextEditingController emailController = TextEditingController();
  final TextEditingController phoneController = TextEditingController();
  final TextEditingController pincodeController = TextEditingController();
  final TextEditingController addressController = TextEditingController();

  void _msg(String text) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));
  }

  bool _isSaving = false;

  Future<void> _saveContactDetails() async {
    if (_isSaving) return; // ignore double taps
    setState(() => _isSaving = true);
    try {
      await _saveContactDetailsInner();
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  Future<void> _saveContactDetailsInner() async {
    final String email = emailController.text.trim();
    final String phoneInput = phoneController.text.trim();
    final String pincode = pincodeController.text.trim();
    final String address = addressController.text.trim();

    if (email.isEmpty || phoneInput.isEmpty || pincode.isEmpty || address.isEmpty) {
      _msg("Please fill all fields");
      return;
    }
    if (!isValidEmail(email)) {
      _msg("Please enter a valid email address");
      return;
    }
    final String? phone = normalizePhone(phoneInput);
    if (phone == null) {
      _msg("Please enter a valid 10-digit phone number");
      return;
    }
    if (!isValidPincode(pincode)) {
      _msg("Please enter a valid 6-digit pincode");
      return;
    }

    Map<String, dynamic> contactData = {
      'contactDetails': {
        'phone': phone,
        'email': email,
        'address': address,
        'pincode': pincode,
      }
    };

    const String collectionName = 'NGOs';

    try {
      await FirebaseFirestore.instance.collection(collectionName).doc(widget.ngoId).set(contactData, SetOptions(merge: true));
      if (!mounted) return;
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => AccountDetailsScreen(ngoId: widget.ngoId, selectedRole: widget.selectedRole),
        ),
      );
    } catch (e) {
      _msg("Could not save contact details. Please check your connection and try again.");
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Color(0xFFFDF6E4),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 32),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(height: 40),
              _buildLogoWithText(),
              SizedBox(height: 32),
              _buildNavigationTabs(),
              SizedBox(height: 40),
              _buildTextField("Email", "Enter your email", emailController),
              SizedBox(height: 16),
              _buildTextField("Phone No", "Enter your phone number", phoneController),
              SizedBox(height: 16),
              _buildTextField("Pincode", "Enter your area pincode", pincodeController),
              SizedBox(height: 16),
              _buildTextField("Address", "Enter your address", addressController, maxLines: 3),
              SizedBox(height: 40),
              _buildNavigationButtons(),
              SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTextField(String label, String hint, TextEditingController controller, {int maxLines = 1}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: TextStyle(fontSize: 16, fontWeight: FontWeight.w500)),
        SizedBox(height: 8),
        TextField(
          controller: controller,
          maxLines: maxLines,
          decoration: InputDecoration(
            hintText: hint,
            filled: true,
            fillColor: Color(0xFFF1E5CA),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
              borderSide: BorderSide.none,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildLogoWithText() {
    return Align(
      alignment: Alignment.topLeft,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        mainAxisSize: MainAxisSize.min,
        children: [
          Image.asset('assets/logo1.png'),
          const SizedBox(width: 8),
          const Text(
            "KindKonnect",
            style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
          ),
        ],
      ),
    );
  }

  Widget _buildNavigationTabs() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        _buildNavTab("Details", false),
        SizedBox(width: 24),
        _buildNavTab("Contact", true),
        SizedBox(width: 24),
        _buildNavTab("Account", false),
      ],
    );
  }

  Widget _buildNavTab(String text, bool isActive) {
    return Row(
      children: [
        Icon(
          text == "Details" ? Icons.description_outlined :
          text == "Contact" ? Icons.contact_page_outlined :
          Icons.person_outline,
          color: isActive ? Color(0xFF578E7E) : Colors.grey,
          size: 20,
        ),
        SizedBox(width: 4),
        Text(
          text,
          style: TextStyle(
            color: isActive ? Color(0xFF578E7E) : Colors.grey,
            fontSize: 14,
            fontWeight: FontWeight.bold,
          ),
        ),
      ],
    );
  }

  Widget _buildNavigationButtons() {
    return Row(
      children: [
        Expanded(
          child: OutlinedButton(
            onPressed: () {
              Navigator.pop(context);
            },
            child: Text("Back", style: TextStyle(color: Color(0xFF578E7E), fontSize: 16)),
          ),
        ),
        SizedBox(width: 16),
        Expanded(
          child: ElevatedButton(
            onPressed: _isSaving ? null : _saveContactDetails,
            style: ElevatedButton.styleFrom(backgroundColor: Color(0xFF578E7E)),
            child: Text("Next", style: TextStyle(color: Colors.white, fontSize: 16)),
          ),
        ),
      ],
    );
  }
}