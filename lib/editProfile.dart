import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'profileScreen.dart';
import 'validators.dart';

class EditProfileScreen extends StatefulWidget {
  @override
  _EditProfileScreenState createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends State<EditProfileScreen> {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  User? _user;

  final TextEditingController _usernameController = TextEditingController();
  final TextEditingController _roleController = TextEditingController();
  final TextEditingController _addressController = TextEditingController();
  final TextEditingController _phoneController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();

  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _fetchUserData();
  }

  @override
  void dispose() {
    _usernameController.dispose();
    _roleController.dispose();
    _addressController.dispose();
    _phoneController.dispose();
    _emailController.dispose();
    super.dispose();
  }

  bool _isSaving = false;

  void _snack(String text) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));
  }

  Future<void> _fetchUserData() async {
    _user = _auth.currentUser;
    if (_user == null) {
      if (mounted) setState(() => _isLoading = false);
      return;
    }
    try {
      DocumentSnapshot userDoc =
      await _firestore.collection('users').doc(_user!.uid).get();
      if (!mounted) return;
      final userData = (userDoc.data() as Map<String, dynamic>?) ?? {};
      setState(() {
        _usernameController.text = (userData['username'] ?? '').toString();
        _roleController.text = (userData['role'] ?? '').toString();
        _addressController.text = (userData['address'] ?? '').toString();
        _phoneController.text = (userData['phone'] ?? '').toString();
        _emailController.text = _user!.email ?? '';
        _isLoading = false;
      });
      if (!userDoc.exists) {
        _snack("Your profile details were not found. Fill them in and save.");
      }
    } catch (e) {
      if (!mounted) return;
      setState(() => _isLoading = false);
      _snack("Could not load your profile. Please try again.");
    }
  }

  Future<void> _saveChanges() async {
    if (_user == null || _isSaving) return;

    final name = _usernameController.text.trim();
    final address = _addressController.text.trim();
    final phone = normalizePhone(_phoneController.text.trim());

    if (name.isEmpty) {
      _snack("Please enter your name");
      return;
    }
    if (phone == null) {
      _snack("Please enter a valid 10-digit phone number");
      return;
    }
    if (address.isEmpty) {
      _snack("Please enter your address");
      return;
    }

    setState(() => _isSaving = true);
    try {
      // set + merge so it also works if the profile document is missing
      await _firestore.collection('users').doc(_user!.uid).set({
        'username': name,
        'role': _roleController.text.trim(),
        'address': address,
        'phone': phone,
      }, SetOptions(merge: true));

      _snack("Profile updated successfully!");
      if (!mounted) return;
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (context) => ProfileScreen()),
      );
    } catch (e) {
      _snack("Could not update your profile. Please check your connection and try again.");
      if (mounted) setState(() => _isSaving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Color(0xFFFDF6E4),
      appBar: AppBar(
        backgroundColor: Color(0xFF578E7E),
        title: Text("Edit Profile", style: TextStyle(color: Color(0xFFFDF6E4))),
        leading: IconButton(
          icon: Icon(Icons.arrow_back, color: Color(0xFFFDF6E4)),
          onPressed: () {
            Navigator.pop(context);
          },
        ),
      ),
      body: _isLoading
          ? Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
        padding: EdgeInsets.symmetric(horizontal: 20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            SizedBox(height: 30),
            _buildProfilePicture(),
            SizedBox(height: 20),
            buildTextField("Full Name", _usernameController),
            SizedBox(height: 15),
            buildTextField("Role", _roleController),
            SizedBox(height: 15),
            buildTextField("Address", _addressController),
            SizedBox(height: 15),
            buildTextField("Phone", _phoneController), // Updated label
            SizedBox(height: 15),
            buildTextField("Email", _emailController, enabled: false),
            SizedBox(height: 30),
            SizedBox(
              width: double.infinity,
              height: 50,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: Color(0xFF578E7E),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
                onPressed: _isSaving ? null : _saveChanges,
                child: Text("Save Changes",
                    style: TextStyle(fontSize: 16, color: Colors.white)),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildProfilePicture() {
    return Stack(
      children: [
        CircleAvatar(
          radius: 50,
          backgroundColor: Colors.grey.shade300,
          child: Icon(Icons.person, size: 60, color: Colors.grey),
        ),
        Positioned(
          bottom: 0,
          right: 0,
          child: CircleAvatar(
            radius: 16,
            backgroundColor: Color(0xFF578E7E),
            child: IconButton(
              icon: Icon(Icons.edit, color: Colors.white, size: 16),
              padding: EdgeInsets.zero,
              constraints: BoxConstraints(),
              onPressed: () {
                // Implement image upload functionality
              },
            ),
          ),
        ),
      ],
    );
  }

  Widget buildTextField(String label, TextEditingController controller,
      {bool enabled = true}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
        ),
        TextField(
          controller: controller,
          enabled: enabled,
          decoration: InputDecoration(
            hintText: label,
            hintStyle: TextStyle(color: Colors.black),
            enabledBorder: UnderlineInputBorder(
              borderSide: BorderSide(color: Colors.black),
            ),
            focusedBorder: UnderlineInputBorder(
              borderSide: BorderSide(color: Colors.black, width: 1.5),
            ),
          ),
        ),
      ],
    );
  }
}