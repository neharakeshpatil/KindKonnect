import 'package:flutter/material.dart';
import 'image_utils.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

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

  @override
  void initState() {
    super.initState();

    var ngoDetails = widget.userData["ngoDetails"] ?? {};
    var contactDetails = widget.userData["contactDetails"] ?? {};
    var bankDetails = widget.userData["bankAccountDetails"] ?? {};

    organizationNameController = TextEditingController(text: ngoDetails["organizationName"] ?? "");
    uniqueIdController = TextEditingController(text: ngoDetails["uniqueID"] ?? "");
    openingTimeController = TextEditingController(text: ngoDetails["openingTime"] ?? "");
    closingTimeController = TextEditingController(text: ngoDetails["closingTime"] ?? "");
    websiteController = TextEditingController(text: ngoDetails["website"] ?? "");
    instagramController = TextEditingController(text: ngoDetails["instagram"] ?? "");
    facebookController = TextEditingController(text: ngoDetails["facebook"] ?? "");
    descriptionController = TextEditingController(text: ngoDetails["description"] ?? "");
    donationTypeController = TextEditingController(text: ngoDetails["donationType"] ?? "");
    imageUrlController = TextEditingController(text: ngoDetails["imageUrl"] ?? "");

    emailController = TextEditingController(text: contactDetails["email"] ?? "");
    phoneController = TextEditingController(text: contactDetails["phone"] ?? "");
    addressController = TextEditingController(text: contactDetails["address"] ?? "");
    pincodeController = TextEditingController(text: contactDetails["pincode"] ?? "");

    accountHolderNameController = TextEditingController(text: bankDetails["cardHolderName"] ?? "");
    accountNumberController = TextEditingController(text: bankDetails["accountNumber"] ?? "");
    confirmAccountNumberController = TextEditingController(text: bankDetails["accountNumber"] ?? "");
    ifscCodeController = TextEditingController(text: bankDetails["ifscCode"] ?? "");
    upiIdController = TextEditingController(text: bankDetails["upiid"] ?? "");
  }

  Future<void> _updateProfile() async {
    if (!_formKey.currentState!.validate()) return;

    if (accountNumberController.text != confirmAccountNumberController.text) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Account numbers don't match")),
      );
      return;
    }

    try {
      String? uid = widget.userData["uid"];

      if (uid == null || uid.isEmpty) {
        throw Exception("User ID is missing");
      }

      await _firestore.collection('NGO_Auth').doc(uid).update({
        "bankAccountDetails": {
          "accountNumber": accountNumberController.text,
          "cardHolderName": accountHolderNameController.text,
          "ifscCode": ifscCodeController.text,
          "upiid": upiIdController.text,
        },
        "username": emailController.text,
      });

      QuerySnapshot ngoSnapshot = await _firestore.collection('NGOs').where('uid', isEqualTo: uid).get();

      if (ngoSnapshot.docs.isEmpty) {
        await _firestore.collection('NGOs').add({
          "uid": uid,
          "ngoDetails": {
            "organizationName": organizationNameController.text,
            "uniqueID": uniqueIdController.text,
            "openingTime": openingTimeController.text,
            "closingTime": closingTimeController.text,
            "website": websiteController.text,
            "instagram": instagramController.text,
            "facebook": facebookController.text,
            "description": descriptionController.text,
            "donationType": donationTypeController.text,
            "imageUrl": normalizeImageUrl(imageUrlController.text),
          },
          "contactDetails": {
            "email": emailController.text,
            "phone": phoneController.text,
            "address": addressController.text,
            "pincode": pincodeController.text,
          },
        });
      } else {
        await ngoSnapshot.docs.first.reference.update({
          "ngoDetails": {
            "organizationName": organizationNameController.text,
            "uniqueID": uniqueIdController.text,
            "openingTime": openingTimeController.text,
            "closingTime": closingTimeController.text,
            "website": websiteController.text,
            "instagram": instagramController.text,
            "facebook": facebookController.text,
            "description": descriptionController.text,
            "donationType": donationTypeController.text,
            "imageUrl": normalizeImageUrl(imageUrlController.text),
          },
          "contactDetails": {
            "email": emailController.text,
            "phone": phoneController.text,
            "address": addressController.text,
            "pincode": pincodeController.text,
          },
        });
      }

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Profile updated successfully!")),
      );
      Navigator.pop(context, true);
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Failed to update profile: ${e.toString()}")),
      );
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
      body: SingleChildScrollView(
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
              _buildTextField(uniqueIdController, "Unique ID"),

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
                  onPressed: _updateProfile,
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

  Widget _buildTextField(TextEditingController controller, String hint, {int maxLines = 1}) {
    return TextField(
      controller: controller,
      maxLines: maxLines,
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: TextStyle(color: Colors.grey),
        filled: true,
        fillColor: Color(0xFFFDF6E4),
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