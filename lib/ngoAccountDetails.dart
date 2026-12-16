import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:kindkonnect/loginNGO.dart';
import 'ngoContactDetails.dart';
import 'package:firebase_auth/firebase_auth.dart';


class AccountDetailsScreen extends StatefulWidget {
  final String ngoId;
  final String? selectedRole;

  const AccountDetailsScreen({Key? key, required this.ngoId, this.selectedRole}) : super(key: key);

  @override
  _AccountDetailsScreen createState() => _AccountDetailsScreen();
}

class _AccountDetailsScreen extends State<AccountDetailsScreen> {
  bool _obscureText = true;

  final TextEditingController usernameController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();
  final TextEditingController cardHolderNameController = TextEditingController();
  final TextEditingController accountNoController = TextEditingController();
  final TextEditingController confirmAccountNoController = TextEditingController();
  final TextEditingController ifscCodeController = TextEditingController();
  final TextEditingController upiIdController = TextEditingController();


  Future<void> _saveAccountDetails() async {
    if (usernameController.text.isEmpty || passwordController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Username and Password are required")));
      return;
    }

    try {
      // Register NGO in Firebase Authentication (Separate from users)
      UserCredential userCredential = await FirebaseAuth.instance.createUserWithEmailAndPassword(
        email: usernameController.text.trim(),
        password: passwordController.text.trim(),
      );

      String ngoUid = userCredential.user!.uid; // Unique ID for NGO

      // Prepare data for Firestore (Without storing password)
      Map<String, dynamic> accountData = {
        'uid': ngoUid, // Store unique ID
        'username': usernameController.text.trim(),
        'role': 'NGO', // Identify this as an NGO account
      };

      if (widget.selectedRole == 'NGO' || widget.selectedRole == 'All of the above') {
        if (accountNoController.text.isEmpty || ifscCodeController.text.isEmpty) {
          ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text("Please fill all required fields")));
          return;
        }

        if (accountNoController.text != confirmAccountNoController.text) {
          ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text("Account numbers do not match!")));
          return;
        }

        accountData['bankAccountDetails'] = {
          'cardHolderName': cardHolderNameController.text.trim(),
          'accountNumber': accountNoController.text.trim(),
          'ifscCode': ifscCodeController.text.trim(),
          'upiid': upiIdController.text.trim(),
        };
      }

      // Store NGO login details in a separate collection in Firestore
      await FirebaseFirestore.instance
          .collection("NGO_Auth") // Store NGO authentication details here
          .doc(ngoUid)
          .set(accountData);

      // Store NGO details in the specific Firestore collection
      String collectionName = widget.selectedRole == 'NGO'
          ? "NGOs"
          : widget.selectedRole == 'Organization'
          ? "Organization"
          : "AllOfTheAbove";

      // Bank details stay private in NGO_Auth only; the public NGO
      // document must never contain them.
      final publicData = Map<String, dynamic>.from(accountData)
        ..remove('bankAccountDetails');

      await FirebaseFirestore.instance
          .collection(collectionName)
          .doc(widget.ngoId)
          .set(publicData, SetOptions(merge: true));

      ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Registration Successful!")));

      // Redirect to login page
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (context) => LoginScreen1()),
      ); // Ensure '/login' is registered in routes

    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Error: $e")));
    }
  }





  @override
  Widget build(BuildContext context) {
    bool showAccountDetails = widget.selectedRole == 'NGO' ||
        widget.selectedRole == 'All of the above';

    return Scaffold(
      backgroundColor: Color(0xFFFDF6E4),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 32),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.start,
          children: [
            SizedBox(height: 40),
            _buildLogoWithText(),
            SizedBox(height: 32),
            _buildNavigationTabs(),
            SizedBox(height: 40),
            _buildTextField(
                "Username", "Enter your username", false, usernameController),
            SizedBox(height: 16),
            _buildTextField(
                "Password", "Enter your password", true, passwordController),
            if (showAccountDetails) ...[
              SizedBox(height: 32),
              Text(
                "Account Details:",
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                ),
              ),
              SizedBox(height: 16),
              _buildTextField("Card Holder Name", "card holder name", false,
                  cardHolderNameController),
              SizedBox(height: 16),
              _buildTextField(
                  "Account No", "account number", false, accountNoController),
              SizedBox(height: 16),
              _buildTextField(
                  "Confirm Account No", "confirm account number", false,
                  confirmAccountNoController),
              SizedBox(height: 16),
              _buildTextField(
                  "IFSC Code", "IFSC code", false, ifscCodeController),
              SizedBox(height: 16),
              _buildTextField("UPI ID", "upi id", false, upiIdController),
            ],
            SizedBox(height: 40),
            _buildNavigationButtons(),
            SizedBox(height: 20),
          ],
        ),
      ),
    );
  }


  Widget _buildTextField(String label, String hint, bool isPassword,
      TextEditingController controller, {int maxLines = 1}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label,
            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w500)),
        const SizedBox(height: 8),
        TextField(
          controller: controller,
          maxLines: maxLines,
          obscureText: isPassword,
          decoration: InputDecoration(
            hintText: hint,
            filled: true,
            fillColor: const Color(0xFFF1E5CA),
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(10),
                borderSide: BorderSide.none),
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
            child: Text("Back",
                style: TextStyle(color: Color(0xFF578E7E), fontSize: 16)),
          ),
        ),
        SizedBox(width: 16),
        Expanded(
          child: ElevatedButton(
            onPressed: _saveAccountDetails,
            style: ElevatedButton.styleFrom(backgroundColor: Color(0xFF578E7E)),
            child: Text(
                "Finish", style: TextStyle(color: Colors.white, fontSize: 16)),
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
        _buildNavTab("Contact", false),
        SizedBox(width: 24),
        _buildNavTab("Account", true),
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
}
