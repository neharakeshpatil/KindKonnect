  import 'package:flutter/material.dart';
  import 'package:cloud_firestore/cloud_firestore.dart';
  import 'package:firebase_auth/firebase_auth.dart';
  import 'profileScreen.dart';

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

    Future<void> _fetchUserData() async {
      _user = _auth.currentUser;
      if (_user != null) {
        try {
          DocumentSnapshot userDoc =
          await _firestore.collection('users').doc(_user!.uid).get();
          if (userDoc.exists) {
            Map<String, dynamic> userData =
            userDoc.data() as Map<String, dynamic>;
            setState(() {
              _usernameController.text = userData['username'] ?? '';
              _roleController.text = userData['role'] ?? '';
              _addressController.text = userData['address'] ?? '';
              _phoneController.text = userData['phone'] ?? '';
              _emailController.text = _user!.email ?? '';
              _isLoading = false;
            });
          }
        } catch (e) {
          print("Error fetching user data: $e");
        }
      }
    }

    Future<void> _saveChanges() async {
      if (_user != null) {
        try {
          await _firestore.collection('users').doc(_user!.uid).update({
            'username': _usernameController.text,
            'role': _roleController.text,
            'address': _addressController.text,
            'phone': _phoneController.text, // Updated field name
          });

          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text("Profile updated successfully!")),
          );

          Navigator.pushReplacement(
            context,
            MaterialPageRoute(builder: (context) => ProfileScreen()),
          );
        } catch (e) {
          print("Error updating profile: $e");
        }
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
                  onPressed: _saveChanges,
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
