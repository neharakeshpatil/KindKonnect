import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:kindkonnect/loadScreen.dart';
import 'package:kindkonnect/loginNGO.dart';
import 'EditNGOProfile.dart';
import 'loadScreen.dart';

class NGOProfileScreen extends StatefulWidget {
  @override
  _NGOProfileScreenState createState() => _NGOProfileScreenState();
}

class _NGOProfileScreenState extends State<NGOProfileScreen> {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  User? _user;
  Map<String, dynamic>? _userData;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _fetchUserData();
  }

  Future<void> _fetchUserData() async {
    _user = _auth.currentUser;
    if (_user == null) return;

    print("Trying to fetch documents for UID: ${_user!.uid}");

    try {
      // Step 1: Get data from NGO_Auth
      DocumentSnapshot authDoc = await _firestore.collection('NGO_Auth').doc(_user!.uid).get();
      print("NGO_Auth exists: ${authDoc.exists}");

      Map<String, dynamic> combinedData = {};

      if (authDoc.exists) {
        var authData = authDoc.data() as Map<String, dynamic>;
        combinedData.addAll({
          "username": authData['username'] ?? "Not provided",
          "role": authData['role'] ?? "NGO",
          "bankAccountDetails": authData['bankAccountDetails'] as Map<String, dynamic>? ?? {},
        });
      }

      // Step 2: Now, query NGOs collection where uid == _user.uid
      QuerySnapshot ngosQuery = await _firestore
          .collection('NGOs')
          .where('uid', isEqualTo: _user!.uid)
          .get();

      print("NGOs matching UID found: ${ngosQuery.docs.length}");

      if (ngosQuery.docs.isNotEmpty) {
        var profileData = ngosQuery.docs.first.data() as Map<String, dynamic>;
        combinedData.addAll({
          "ngoDetails": profileData['ngoDetails'] as Map<String, dynamic>? ?? {},
          "contactDetails": profileData['contactDetails'] as Map<String, dynamic>? ?? {},
        });
      }

      print("Combined user data: $combinedData");

      // Step 3: Update the state
      setState(() {
        _userData = {
          "username": combinedData["username"] ?? "Not provided",
          "role": combinedData["role"] ?? "NGO",
          "ngoDetails": {
            "organizationName": combinedData["ngoDetails"]?["organizationName"] ?? "Not provided",
            "donationType": combinedData["ngoDetails"]?["donationType"] ?? "Not provided",
            "website": combinedData["ngoDetails"]?["website"] ?? "Not provided",
            "openingTime": combinedData["ngoDetails"]?["openingTime"] ?? "Not provided",
            "closingTime": combinedData["ngoDetails"]?["closingTime"] ?? "Not provided",
            "description": combinedData["ngoDetails"]?["description"] ?? "Not provided",
            "uniqueID": combinedData["ngoDetails"]?["uniqueID"] ?? "Not provided",
          },
          "contactDetails": {
            "phone": combinedData["contactDetails"]?["phone"] ?? "Not provided",
            "email": combinedData["contactDetails"]?["email"] ?? "Not provided",
            "address": combinedData["contactDetails"]?["address"] ?? "Not provided",
            "pincode": combinedData["contactDetails"]?["pincode"] ?? "Not provided",
          },
          "bankAccountDetails": {
            "accountNumber": combinedData["bankAccountDetails"]?["accountNumber"] ?? "Not provided",
            "cardHolderName": combinedData["bankAccountDetails"]?["cardHolderName"] ?? "Not provided",
            "ifscCode": combinedData["bankAccountDetails"]?["ifscCode"] ?? "Not provided",
            "upiid": combinedData["bankAccountDetails"]?["upiid"] ?? "Not provided",
          }
        };
        _isLoading = false;
      });
    } catch (e) {
      print("Error fetching NGO data: $e");
      setState(() {
        _isLoading = false;
      });
    }
  }



  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return Scaffold(
        backgroundColor: Color(0xFFFDF6E4),
        body: Center(
          child: CircularProgressIndicator(color: Color(0xFF578E7E)),
        ),
      );
    }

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
                                Navigator.pop(context);
                              },
                            ),
                            SizedBox(width: 8),
                            Text(
                              "NGO Profile",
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
            _buildInfoTile(Icons.person, "Username", _userData?["username"] ?? "Not provided"),
            _buildInfoTile(Icons.apartment, "Organization", _userData?["ngoDetails"]?["organizationName"] ?? "Not provided"),
            _buildInfoTile(Icons.verified, "Unique ID", _userData?["ngoDetails"]?["uniqueID"] ?? "Not provided"),
            _buildInfoTile(Icons.phone, "Phone", _userData?["contactDetails"]?["phone"] ?? "Not provided"),
            _buildInfoTile(Icons.email, "Email", _userData?["contactDetails"]?["email"] ?? "Not provided"),
            _buildInfoTile(Icons.location_on, "Address", _userData?["contactDetails"]?["address"] ?? "Not provided"),
            _buildInfoTile(Icons.pin_drop, "Pincode", _userData?["contactDetails"]?["pincode"] ?? "Not provided"),
            _buildInfoTile(Icons.work, "Donation Types", _userData?["ngoDetails"]?["donationType"] ?? "Not provided"),
            _buildInfoTile(Icons.link, "Website", _userData?["ngoDetails"]?["website"] ?? "Not provided"),
            _buildInfoTile(Icons.description, "Description", _userData?["ngoDetails"]?["description"] ?? "Not provided"),
            _buildInfoTile(
              Icons.schedule,
              "Opening Hours",
              "${_userData?["ngoDetails"]?["openingTime"] ?? 'Not provided'} - ${_userData?["ngoDetails"]?["closingTime"] ?? 'Not provided'}",
            ),
            _buildSectionTitle("Bank Account Details"),
            _buildInfoTile(Icons.account_balance, "Account Number", _userData?["bankAccountDetails"]?["accountNumber"] ?? "Not provided"),
            _buildInfoTile(Icons.person, "Account Holder", _userData?["bankAccountDetails"]?["cardHolderName"] ?? "Not provided"),
            _buildInfoTile(Icons.code, "IFSC Code", _userData?["bankAccountDetails"]?["ifscCode"] ?? "Not provided"),
            _buildInfoTile(Icons.payment, "UPI ID", _userData?["bankAccountDetails"]?["upiid"] ?? "Not provided"),
            SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
      child: Text(
        title,
        style: TextStyle(
          color: Color(0xFF578E7E),
          fontSize: 18,
          fontWeight: FontWeight.bold,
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
              onPressed: () async {
                await _auth.signOut();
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
                GestureDetector(
                  onTap: () async {
                    if (_userData != null) {
                      try {
                        // In NGOProfileScreen, modify the navigation code to:
                        final result = await Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => EditNGOProfileScreen(
                              userData: {
                                ..._userData!,
                                "uid": _user!.uid, // Make sure to include the UID
                              },
                            ),
                          ),
                        );

                        if (result == true) {
                          _fetchUserData();
                        }
                      } catch (e) {
                        print("Error opening edit screen: $e");
                      }
                    }
                  },
                  child: CircleAvatar(
                    radius: 50,
                    backgroundColor: Colors.grey.shade300,
                    child: Icon(Icons.apartment, size: 60, color: Colors.grey),
                  ),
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
                      onPressed: () async {
                        if (_userData != null) {
                          try {
                            final result = await Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) => EditNGOProfileScreen(userData: _userData!),
                              ),
                            );

                            if (result == true) {
                              _fetchUserData();
                            }
                          } catch (e) {
                            print("Error opening edit screen: $e");
                          }
                        }
                      },
                    ),
                  ),
                ),
              ],
            ),
            SizedBox(height: 15),
            Text(
              _userData?["ngoDetails"]?["organizationName"] ?? "Organization Name",
              style: TextStyle(
                color: Colors.black,
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),
            Text(
              _userData?["role"] ?? "NGO",
              style: TextStyle(color: Colors.grey),
            ),
          ],
        ),
      ),
    );
  }
}