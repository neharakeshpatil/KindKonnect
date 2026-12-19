import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:kindkonnect/loginNGO.dart';
import 'ngoContactDetails.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'auth_errors.dart';
import 'validators.dart';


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


  void _msg(String text) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));
  }

  bool _isSaving = false;

  Future<void> _saveAccountDetails() async {
    if (_isSaving) return; // ignore double taps
    setState(() => _isSaving = true);
    try {
      await _saveAccountDetailsInner();
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  Future<void> _saveAccountDetailsInner() async {
    final String email = usernameController.text.trim();
    final String password = passwordController.text.trim();

    // 1. Validate everything BEFORE creating the account
    if (email.isEmpty || password.isEmpty) {
      _msg("Email and Password are required");
      return;
    }
    if (!isValidEmail(email)) {
      _msg("Please enter a valid email address");
      return;
    }
    if (password.length < 6) {
      _msg("Password must be at least 6 characters");
      return;
    }

    final bool needsBank =
        widget.selectedRole == 'NGO' || widget.selectedRole == 'All of the above';
    if (needsBank) {
      if (accountNoController.text.isEmpty || ifscCodeController.text.isEmpty) {
        _msg("Please fill all required fields");
        return;
      }
      if (accountNoController.text != confirmAccountNoController.text) {
        _msg("Account numbers do not match!");
        return;
      }
    }

    // Every kind of organization is saved in the same collection
    const String collectionName = 'NGOs';

    User? createdUser;
    DocumentReference<Map<String, dynamic>>? idRef;
    bool idClaimed = false;

    try {
      // Register NGO in Firebase Authentication (separate from users)
      final UserCredential userCredential = await FirebaseAuth.instance
          .createUserWithEmailAndPassword(email: email, password: password);
      createdUser = userCredential.user!;
      final String ngoUid = createdUser.uid;

      final profileRef =
      FirebaseFirestore.instance.collection(collectionName).doc(widget.ngoId);

      // 2. Claim this NGO's registration ID (one ID = one registration)
      final profileSnap = await profileRef.get();
      final String uniqueId =
      ((profileSnap.data()?['ngoDetails']?['uniqueID']) ?? '').toString().trim();
      if (uniqueId.isEmpty) throw Exception('missing-unique-id');

      final ref = FirebaseFirestore.instance
          .collection('allowedNgoIds')
          .doc(uniqueId.toUpperCase().replaceAll('/', '_'));
      idRef = ref;

      await FirebaseFirestore.instance.runTransaction((tx) async {
        final snap = await tx.get(ref);
        if (!snap.exists) throw Exception('invalid-unique-id');
        if (snap.data()?['claimed'] == true) throw Exception('already-claimed');
        tx.update(ref, {
          'claimed': true,
          'claimedBy': ngoUid,
          'ngoId': widget.ngoId,
        });
      });
      idClaimed = true;

      // 3. Save private (bank) and public NGO data
      final Map<String, dynamic> accountData = {
        'uid': ngoUid,
        'username': email,
        'role': 'NGO',
      };

      if (needsBank) {
        accountData['bankAccountDetails'] = {
          'cardHolderName': cardHolderNameController.text.trim(),
          'accountNumber': accountNoController.text.trim(),
          'ifscCode': ifscCodeController.text.trim(),
          'upiid': upiIdController.text.trim(),
        };
      }

      await FirebaseFirestore.instance
          .collection("NGO_Auth")
          .doc(ngoUid)
          .set(accountData);

      // Bank details stay private in NGO_Auth only; the public NGO
      // document must never contain them.
      final publicData = Map<String, dynamic>.from(accountData)
        ..remove('bankAccountDetails');

      await profileRef.set(publicData, SetOptions(merge: true));

      // Registration done: sign out so the NGO logs in explicitly
      await FirebaseAuth.instance.signOut();

      _msg("Registration Successful!");
      if (!mounted) return;
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (context) => LoginScreen1()),
      );
    } catch (e) {
      // Roll back so the NGO can try again cleanly
      try {
        if (idClaimed && idRef != null) {
          await idRef.update({
            'claimed': false,
            'claimedBy': FieldValue.delete(),
            'ngoId': FieldValue.delete(),
          });
        }
        await createdUser?.delete();
      } catch (_) {}

      final String text = e.toString();
      String message = friendlyAuthError(e);
      if (text.contains('already-claimed')) {
        message = "This NGO is already registered. Please log in instead.";
      } else if (text.contains('invalid-unique-id') ||
          text.contains('missing-unique-id')) {
        message = "Invalid NGO Unique ID. Please go back and check it.";
      }
      _msg(message);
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
                "Email", "Enter your email address", false, usernameController),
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
            onPressed: _isSaving ? null : _saveAccountDetails,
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