import 'package:flutter/material.dart';
import 'image_utils.dart';
import 'validators.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class EditNGOProfileScreen extends StatefulWidget {
  final Map<String, dynamic> userData;

  const EditNGOProfileScreen({Key? key, required this.userData}) : super(key: key);

  @override
  _EditNGOProfileScreenState createState() => _EditNGOProfileScreenState();
}

class _EditNGOProfileScreenState extends State<EditNGOProfileScreen> {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final _formKey = GlobalKey<FormState>();

  // Controllers
  late TextEditingController organizationNameController;
  late TextEditingController uniqueIdController;
  late TextEditingController openingTimeController;
  late TextEditingController closingTimeController;
  late TextEditingController websiteController;
  late TextEditingController instagramController;
  late TextEditingController facebookController;
  late TextEditingController descriptionController;
  late TextEditingController donationTypeController;
  late TextEditingController imageUrlController;

  late TextEditingController emailController;
  late TextEditingController phoneController;
  late TextEditingController addressController;
  late TextEditingController pincodeController;

  late TextEditingController accountHolderNameController;
  late TextEditingController accountNumberController;
  late TextEditingController confirmAccountNumberController;
  late TextEditingController ifscCodeController;
  late TextEditingController upiIdController;

  bool _isLoading = true;
  bool _isSaving = false;
  String _uid = '';
  DocumentReference<Map<String, dynamic>>? _profileRef;

  @override
  void initState() {
    super.initState();

    organizationNameController = TextEditingController();
    uniqueIdController = TextEditingController();
    openingTimeController = TextEditingController();
    closingTimeController = TextEditingController();
    websiteController = TextEditingController();
    instagramController = TextEditingController();
    facebookController = TextEditingController();
    descriptionController = TextEditingController();
    donationTypeController = TextEditingController();
    imageUrlController = TextEditingController();

    emailController = TextEditingController();
    phoneController = TextEditingController();
    addressController = TextEditingController();
    pincodeController = TextEditingController();

    accountHolderNameController = TextEditingController();
    accountNumberController = TextEditingController();
    confirmAccountNumberController = TextEditingController();
    ifscCodeController = TextEditingController();
    upiIdController = TextEditingController();

    _load();
  }

  @override
  void dispose() {
    for (final c in [
      organizationNameController,
      uniqueIdController,
      openingTimeController,
      closingTimeController,
      websiteController,
      instagramController,
      facebookController,
      descriptionController,
      donationTypeController,
      imageUrlController,
      emailController,
      phoneController,
      addressController,
      pincodeController,
      accountHolderNameController,
      accountNumberController,
      confirmAccountNumberController,
      ifscCodeController,
      upiIdController,
    ]) {
      c.dispose();
    }
    super.dispose();
  }

  void _snack(String text) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));
  }

  Map<String, dynamic> _asMap(dynamic v) =>
      v is Map ? Map<String, dynamic>.from(v) : <String, dynamic>{};

  /// Loads the real saved values (not the "Not provided" display text),
  /// so saving never overwrites the image, social links or other fields.
  Future<void> _load() async {
    try {
      final user = FirebaseAuth.instance.currentUser;
      if (user == null) throw Exception('not-logged-in');
      _uid = user.uid;

      final authDoc = await _firestore.collection('NGO_Auth').doc(_uid).get();
      final bank = _asMap(authDoc.data()?['bankAccountDetails']);

      final query = await _firestore
          .collection('NGOs')
          .where('uid', isEqualTo: _uid)
          .limit(1)
          .get();

      Map<String, dynamic> ngo = {};
      Map<String, dynamic> contact = {};
      if (query.docs.isNotEmpty) {
        _profileRef = query.docs.first.reference;
        final data = query.docs.first.data();
        ngo = _asMap(data['ngoDetails']);
        contact = _asMap(data['contactDetails']);
      }

      String v(Map<String, dynamic> m, String k) => (m[k] ?? '').toString();

      organizationNameController.text = v(ngo, 'organizationName');
      uniqueIdController.text = v(ngo, 'uniqueID');
      openingTimeController.text = v(ngo, 'openingTime');
      closingTimeController.text = v(ngo, 'closingTime');
      websiteController.text = v(ngo, 'website');
      instagramController.text = v(ngo, 'instagram');
      facebookController.text = v(ngo, 'facebook');
      descriptionController.text = v(ngo, 'description');
      donationTypeController.text = v(ngo, 'donationType');
      imageUrlController.text = v(ngo, 'imageUrl');

      emailController.text = v(contact, 'email');
      phoneController.text = v(contact, 'phone');
      addressController.text = v(contact, 'address');
      pincodeController.text = v(contact, 'pincode');

      accountHolderNameController.text = v(bank, 'cardHolderName');
      accountNumberController.text = v(bank, 'accountNumber');
      confirmAccountNumberController.text = v(bank, 'accountNumber');
      ifscCodeController.text = v(bank, 'ifscCode');
      upiIdController.text = v(bank, 'upiid');

      if (!mounted) return;
      setState(() => _isLoading = false);
    } catch (e) {
      if (!mounted) return;
      setState(() => _isLoading = false);
      _snack("Could not load your profile. Please try again.");
    }
  }

  Future<void> _updateProfile() async {
    if (_isSaving) return;

    final name = organizationNameController.text.trim();
    final email = emailController.text.trim();
    final phone = normalizePhone(phoneController.text.trim());
    final address = addressController.text.trim();
    final pincode = pincodeController.text.trim();
    final account = accountNumberController.text.trim();
    final ifsc = ifscCodeController.text.trim().toUpperCase();
    final imageRaw = imageUrlController.text.trim();

    if (_profileRef == null) {
      _snack("Your NGO profile could not be found.");
      return;
    }
    if (name.isEmpty) {
      _snack("Please enter the organization name");
      return;
    }
    if (!isValidEmail(email)) {
      _snack("Please enter a valid email address");
      return;
    }
    if (phone == null) {
      _snack("Please enter a valid 10-digit phone number");
      return;
    }
    if (address.isEmpty) {
      _snack("Please enter the address");
      return;
    }
    if (!isValidPincode(pincode)) {
      _snack("Please enter a valid 6-digit pincode");
      return;
    }
    if (imageRaw.isNotEmpty && !isValidImageUrl(imageRaw)) {
      _snack("The image link must start with https://");
      return;
    }
    if (account.isNotEmpty) {
      if (account != confirmAccountNumberController.text.trim()) {
        _snack("Account numbers don't match");
        return;
      }
      if (!RegExp(r'^[A-Z]{4}0[A-Z0-9]{6}$').hasMatch(ifsc)) {
        _snack("Please enter a valid IFSC code (for example SBIN0001234)");
        return;
      }
    }

    // "Food, Clothes ,Books" -> "Food,Clothes,Books"
    final donationType = donationTypeController.text
        .split(',')
        .map((e) => e.trim())
        .where((e) => e.isNotEmpty)
        .join(',');

    setState(() => _isSaving = true);
    try {
      // Update only these fields; anything else on the profile is left alone
      await _profileRef!.update({
        'ngoDetails.organizationName': name,
        'ngoDetails.openingTime': openingTimeController.text.trim(),
        'ngoDetails.closingTime': closingTimeController.text.trim(),
        'ngoDetails.website': websiteController.text.trim(),
        'ngoDetails.instagram': instagramController.text.trim(),
        'ngoDetails.facebook': facebookController.text.trim(),
        'ngoDetails.description': descriptionController.text.trim(),
        'ngoDetails.donationType': donationType,
        'ngoDetails.imageUrl': normalizeImageUrl(imageRaw),
        'contactDetails.email': email,
        'contactDetails.phone': phone,
        'contactDetails.address': address,
        'contactDetails.pincode': pincode,
      });

      if (account.isNotEmpty) {
        await _firestore.collection('NGO_Auth').doc(_uid).update({
          'bankAccountDetails': {
            'accountNumber': account,
            'cardHolderName': accountHolderNameController.text.trim(),
            'ifscCode': ifsc,
            'upiid': upiIdController.text.trim(),
          },
        });
      }

      _snack("Profile updated successfully!");
      if (!mounted) return;
      Navigator.pop(context, true);
    } catch (e) {
      _snack("Could not update your profile. Please check your connection and try again.");
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    const Color primaryColor = Color(0xFF578E7E);
    const Color backgroundColor = Color(0xFFFDF6E4);

    return Scaffold(
      backgroundColor: backgroundColor,
      appBar: AppBar(
        backgroundColor: primaryColor,
        title: Text("Edit Profile"),
        leading: IconButton(
          icon: Icon(Icons.arrow_back),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: _isLoading
          ? Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Text(
                  "KindKonnect",
                  style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: primaryColor,
                  ),
                ),
              ),
              SizedBox(height: 20),

              _buildSectionTitle("Organization Name"),
              _buildTextField(organizationNameController, "Organization Name"),

              _buildSectionTitle("Your Unique ID"),
              _buildTextField(uniqueIdController, "Unique ID", readOnly: true),

              _buildSectionTitle("Opening and Closing Time"),
              Row(
                children: [
                  Expanded(child: _buildTextField(openingTimeController, "Opening Time")),
                  SizedBox(width: 10),
                  Expanded(child: _buildTextField(closingTimeController, "Closing Time")),
                ],
              ),

              _buildSectionTitle("Social Media"),
              _buildTextField(websiteController, "Website URL"),
              SizedBox(height: 8),
              _buildTextField(instagramController, "Instagram URL"),
              SizedBox(height: 8),
              _buildTextField(facebookController, "Facebook URL"),

              _buildSectionTitle("Description"),
              _buildTextField(descriptionController, "Description", maxLines: 3),

              _buildSectionTitle("Donation Types"),
              _buildTextField(donationTypeController, "e.g. Food, Clothes, Educational Equipments"),

              _buildSectionTitle("NGO Image URL"),
              _buildTextField(imageUrlController, "Image URL for your NGO"),

              Divider(height: 40, thickness: 1),

              _buildSectionTitle("Email"),
              _buildTextField(emailController, "Email"),

              _buildSectionTitle("Phone Number"),
              _buildTextField(phoneController, "Phone Number"),

              _buildSectionTitle("Address"),
              _buildTextField(addressController, "Address"),

              _buildSectionTitle("Pincode"),
              _buildTextField(pincodeController, "Pincode"),

              Divider(height: 40, thickness: 1),

              _buildSectionTitle("Bank Account Details"),
              _buildTextField(accountHolderNameController, "Account Holder Name"),
              SizedBox(height: 8),
              _buildTextField(accountNumberController, "Account Number"),
              SizedBox(height: 8),
              _buildTextField(confirmAccountNumberController, "Confirm Account Number"),
              SizedBox(height: 8),
              _buildTextField(ifscCodeController, "IFSC Code"),
              SizedBox(height: 8),
              _buildTextField(upiIdController, "UPI ID"),

              SizedBox(height: 30),
              Center(
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: primaryColor,
                    padding: EdgeInsets.symmetric(horizontal: 40, vertical: 15),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                  onPressed: _isSaving ? null : _updateProfile,
                  child: Text(
                    "Submit",
                    style: TextStyle(fontSize: 18, color: Colors.white),
                  ),
                ),
              ),
              SizedBox(height: 30),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.only(top: 16, bottom: 8),
      child: Text(
        title,
        style: TextStyle(
          fontSize: 18,
          fontWeight: FontWeight.bold,
          color: Colors.black,
        ),
      ),
    );
  }

  Widget _buildTextField(TextEditingController controller, String hint, {int maxLines = 1, bool readOnly = false}) {
    return TextField(
      controller: controller,
      maxLines: maxLines,
      readOnly: readOnly,
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: TextStyle(color: Colors.grey),
        filled: true,
        fillColor: readOnly ? Colors.grey.shade300 : Color(0xFFFDF6E4),
        contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        border: OutlineInputBorder(
          borderSide: BorderSide(color: Colors.black),
        ),
        enabledBorder: OutlineInputBorder(
          borderSide: BorderSide(color: Colors.black),
        ),
        focusedBorder: OutlineInputBorder(
          borderSide: BorderSide(color: Colors.black, width: 1.2),
        ),
      ),
    );
  }
}