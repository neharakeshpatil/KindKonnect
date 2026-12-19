import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'loginNGO.dart';
import 'ngoContactDetails.dart';

class NGORegisterScreen extends StatefulWidget {
  const NGORegisterScreen({Key? key}) : super(key: key);

  @override
  _NGORegisterScreenState createState() => _NGORegisterScreenState();
}

class _NGORegisterScreenState extends State<NGORegisterScreen> {
  TimeOfDay? openingTime;
  TimeOfDay? closingTime;
  String? selectedRole;
  String? _docId; // reused if the person goes back and presses Next again
  bool _isSaving = false;
  final TextEditingController organizationNameController = TextEditingController();
  final TextEditingController uniqueIDController = TextEditingController();
  final TextEditingController websiteController = TextEditingController();
  final TextEditingController instagramController = TextEditingController();
  final TextEditingController facebookController = TextEditingController();
  final TextEditingController descriptionController = TextEditingController();
  final TextEditingController donationTypeController = TextEditingController();

  Future<void> _selectTime(BuildContext context, bool isOpeningTime) async {
    final TimeOfDay? picked = await showTimePicker(
      context: context,
      initialTime: isOpeningTime ? openingTime ?? TimeOfDay.now() : closingTime ?? TimeOfDay.now(),
    );
    if (picked != null) {
      setState(() {
        if (isOpeningTime) {
          openingTime = picked;
        } else {
          closingTime = picked;
        }
      });
    }
  }

  Future<void> _registerNGO() async {
    if (_isSaving) return; // ignore double taps
    setState(() => _isSaving = true);
    try {
      await _registerNGOInner();
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  Future<void> _registerNGOInner() async {
    if (selectedRole == null ||
        organizationNameController.text.trim().isEmpty ||
        uniqueIDController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Please fill all required fields")));
      return;
    }

    // Check the Unique ID against the list stored in Firestore
    final String uniqueId = uniqueIDController.text.trim();
    final String idKey = uniqueId.toUpperCase().replaceAll('/', '_');
    try {
      final idSnap = await FirebaseFirestore.instance
          .collection('allowedNgoIds')
          .doc(idKey)
          .get();
      if (!mounted) return;
      if (!idSnap.exists) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Invalid Unique ID. Please enter a valid one.")),
        );
        return;
      }
      if ((idSnap.data() ?? {})['claimed'] == true) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("This NGO is already registered. Please log in instead.")),
        );
        return;
      }
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Could not verify the ID. Please check your connection.")),
      );
      return;
    }

    // Every kind of organization is saved in the same collection, so donors,
    // search and profiles all find them.
    final ngos = FirebaseFirestore.instance.collection('NGOs');
    final DocumentReference docRef = _docId == null ? ngos.doc() : ngos.doc(_docId);
    _docId = docRef.id;

    Map<String, dynamic> ngoData = {
      'ngoDetails': {
        'organizationName': organizationNameController.text.trim(),
        'uniqueID': uniqueId,
        'role': selectedRole,
        'openingTime': openingTime?.format(context) ?? "Not specified",
        'closingTime': closingTime?.format(context) ?? "Not specified",
        'website': websiteController.text.trim(),
        'instagram': instagramController.text.trim(),
        'facebook': facebookController.text.trim(),
        'description': descriptionController.text.trim(),
        if (selectedRole == 'NGO' || selectedRole == 'All of the above') 'donationType': donationTypeController.text
            .split(',')
            .map((x) => x.trim())
            .where((x) => x.isNotEmpty)
            .join(','),
      }
    };

    try {
      await docRef.set(ngoData, SetOptions(merge: true));
      if (!mounted) return;
      String ngoId = docRef.id;
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => ContactDetailsScreen(ngoId: ngoId, selectedRole: selectedRole),
        ),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Could not save your details. Please check your connection and try again.")),
      );
    }
  }

  Widget _buildRoleDropdown() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          "Your Role",
          style: TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
        ),
        const SizedBox(height: 8),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          decoration: BoxDecoration(
            color: const Color(0xFFF1E5CA),
            borderRadius: BorderRadius.circular(10),
          ),
          child: DropdownButtonHideUnderline(
            child: DropdownButton<String>(
              isExpanded: true,
              value: selectedRole,
              hint: const Text("Select your role"),
              items: <String>['NGO', 'Organization', 'All of the above']
                  .map<DropdownMenuItem<String>>((String value) {
                return DropdownMenuItem<String>(
                  value: value,
                  child: Text(value),
                );
              }).toList(),
              onChanged: (String? newValue) {
                setState(() {
                  selectedRole = newValue;
                });
              },
            ),
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFDF6E4),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 32),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 40),
              _buildLogoWithText(),
              const SizedBox(height: 32),
              _buildNavigationTabs(),
              const SizedBox(height: 40),
              _buildRoleDropdown(),
              const SizedBox(height: 16),
              _buildTextField("Organization Name", "Enter Organization name", organizationNameController),
              const SizedBox(height: 16),
              _buildTextField("Unique ID", "Enter your unique ID", uniqueIDController),
              const SizedBox(height: 16),
              _buildTimingField(),
              const SizedBox(height: 20),
              _buildSocialMediaFields(),
              const SizedBox(height: 20),
              _buildTextField("Description", "Enter your description", descriptionController, maxLines: 4),
              const SizedBox(height: 20),
              if (selectedRole == 'NGO' || selectedRole == 'All of the above')
                _buildTextField("Accepted Donations:", "e.g. Food, Clothes, Money", donationTypeController),
              const SizedBox(height: 20),
              _buildNavigationButtons(),
              const SizedBox(height: 20),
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
        Text(label, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w500)),
        const SizedBox(height: 8),
        TextField(
          controller: controller,
          maxLines: maxLines,
          decoration: InputDecoration(
            hintText: hint,
            filled: true,
            fillColor: const Color(0xFFF1E5CA),
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: BorderSide.none),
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
        _buildNavTab("Details", true),
        const SizedBox(width: 24),
        _buildNavTab("Contact", false),
        const SizedBox(width: 24),
        _buildNavTab("Account", false),
      ],
    );
  }

  Widget _buildNavTab(String text, bool isActive) {
    return Row(
      children: [
        Icon(
          text == "Details"
              ? Icons.description_outlined
              : text == "Contact"
              ? Icons.contact_page_outlined
              : Icons.person_outline,
          color: isActive ? const Color(0xFF578E7E) : Colors.grey,
          size: 20,
        ),
        const SizedBox(width: 4),
        Text(
          text,
          style: TextStyle(
            color: isActive ? const Color(0xFF578E7E) : Colors.grey,
            fontSize: 14,
            fontWeight: FontWeight.bold,
          ),
        ),
      ],
    );
  }

  Widget _buildSocialMediaFields() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          "Share your social media links (if any)",
          style: TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
        ),
        const SizedBox(height: 8),
        _buildSocialMediaTextField(Icons.language, "Website", "http://...", websiteController),
        const SizedBox(height: 8),
        _buildSocialMediaTextField(Icons.camera_alt, "Instagram", "http://...", instagramController),
        const SizedBox(height: 8),
        _buildSocialMediaTextField(Icons.facebook, "Facebook", "http://...", facebookController),
      ],
    );
  }

  Widget _buildSocialMediaTextField(IconData icon, String label, String hint, TextEditingController controller) {
    return TextField(
      controller: controller,
      decoration: InputDecoration(
        hintText: hint,
        prefixIcon: Icon(icon, color: Color(0xFF578E7E)),
        filled: true,
        fillColor: const Color(0xFFF1E5CA),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: BorderSide.none),
      ),
    );
  }

  Widget _buildTimingField() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          "Timing",
          style: TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            Expanded(
              child: GestureDetector(
                onTap: () => _selectTime(context, true),
                child: TextField(
                  enabled: false,
                  decoration: InputDecoration(
                    hintText: openingTime?.format(context) ?? "Opening",
                    hintStyle: const TextStyle(color: Colors.black38),
                    filled: true,
                    fillColor: const Color(0xFFF1E5CA),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10),
                      borderSide: BorderSide.none,
                    ),
                    suffixIcon: const Icon(Icons.access_time, color: Color(0xFF578E7E)),
                  ),
                ),
              ),
            ),
            const SizedBox(width: 16),
            const Text(
              "to",
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w500,
                color: Colors.black54,
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: GestureDetector(
                onTap: () => _selectTime(context, false),
                child: TextField(
                  enabled: false,
                  decoration: InputDecoration(
                    hintText: closingTime?.format(context) ?? "Closing",
                    hintStyle: const TextStyle(color: Colors.black38),
                    filled: true,
                    fillColor: const Color(0xFFF1E5CA),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10),
                      borderSide: BorderSide.none,
                    ),
                    suffixIcon: const Icon(Icons.access_time, color: Color(0xFF578E7E)),
                  ),
                ),
              ),
            ),
          ],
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
            child: const Text("Back", style: TextStyle(color: Color(0xFF578E7E), fontSize: 16)),
          ),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: ElevatedButton(
            onPressed: _isSaving ? null : _registerNGO,
            style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF578E7E)),
            child: const Text("Next", style: TextStyle(color: Colors.white, fontSize: 16)),
          ),
        ),
      ],
    );
  }
}