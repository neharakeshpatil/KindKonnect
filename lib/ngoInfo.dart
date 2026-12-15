import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'donationForm.dart';

class ngoInfoScreen extends StatefulWidget {
  final String ngoId;

  const ngoInfoScreen({required this.ngoId, Key? key}) : super(key: key);

  @override
  _SmileFoundationScreenState createState() => _SmileFoundationScreenState();
}

class _SmileFoundationScreenState extends State<ngoInfoScreen> {
  String organizationName = "Loading...";
  String description = "Loading...";
  String phone = "Loading...";
  String email = "Loading...";
  String address = "Loading...";
  String closingTime = "Loading...";
  String openingTime = "Loading...";
  String facebook = "";
  String instagram = "";
  String website = "";
  String donationType = "";
  String imageUrl = "";

  @override
  void initState() {
    super.initState();
    fetchNGODetails();
  }

  void fetchNGODetails() async {
    try {
      DocumentSnapshot ngoDoc = await FirebaseFirestore.instance
          .collection('NGOs')
          .doc(widget.ngoId)
          .get();

      if (ngoDoc.exists) {
        var ngoData = ngoDoc.data() as Map<String, dynamic>;
        var details = ngoData['ngoDetails'] ?? {};
        var contact = ngoData['contactDetails'] ?? {};

        setState(() {
          organizationName = details['organizationName'] ?? 'Unknown NGO';
          description = details['description'] ?? 'No description available';
          phone = contact['phone'] ?? 'Not provided';
          email = contact['email'] ?? 'Not provided';
          address = contact['address'] ?? 'Address not available';
          closingTime = details['closingTime'] ?? 'N/A';
          openingTime = details['openingTime'] ?? 'N/A';
          facebook = details['facebook'] ?? '';
          instagram = details['instagram'] ?? '';
          website = details['website'] ?? '';
          donationType = details['donationType'] ?? '';
          imageUrl = details['imageUrl'] ??
              'https://imgstaticcontent.lbb.in/lbbnew/wp-content/uploads/2017/08/14091813/14082017_ShareAtDoorStep_01.jpg';
        });
      }
    } catch (e) {
      print('Error fetching NGO details: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFDF6E4),
      body: SafeArea(
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header
              Padding(
                padding: const EdgeInsets.all(16.0),
                child: Row(
                  children: [
                    GestureDetector(
                      onTap: () => Navigator.pop(context),
                      child: const Icon(Icons.arrow_back),
                    ),
                    const SizedBox(width: 16),
                    Image.asset('assets/logo1.png', height: 30),
                    const SizedBox(width: 8),
                    const Text(
                      'KindKonnect',
                      style: TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),

              // Organization Card
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16.0),
                child: Card(
                  elevation: 0,
                  color: const Color(0xFFFDF6EC),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Organization name and logo
                        Row(
                          children: [
                            Image.asset('assets/logo1.png', height: 40),
                            const SizedBox(width: 12),
                            Text(
                              organizationName,
                              style: const TextStyle(
                                fontSize: 22,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),

                        // Image
                        Container(
                          height: 200,
                          width: double.infinity,
                          decoration: BoxDecoration(
                            color: Colors.grey[300],
                            borderRadius: BorderRadius.circular(8),
                            image: DecorationImage(
                              image: NetworkImage(imageUrl),
                              fit: BoxFit.cover,
                            ),
                          ),
                        ),
                        const SizedBox(height: 16),

                        // Details
                        Text(
                          'From $organizationName',
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 20,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          description,
                          style: const TextStyle(fontSize: 18),
                        ),
                        const SizedBox(height: 16),

                        Row(
                          children: [
                            const Text(
                              'Hours: ',
                              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
                            ),
                            Text(
                              'Open $openingTime · Closes $closingTime',
                              style: const TextStyle(fontSize: 17),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),

                        Row(
                          children: [
                            const Text(
                              'Phone: ',
                              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
                            ),
                            Text(
                              phone,
                              style: const TextStyle(fontSize: 17),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),

                        Row(
                          children: [
                            const Text(
                              'Email: ',
                              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
                            ),
                            Text(
                              email,
                              style: const TextStyle(fontSize: 17),
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),

                        Row(
                          children: [
                            const Text(
                              'Address: ',
                              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
                            ),
                            Expanded(
                              child: Text(
                                address,
                                style: const TextStyle(fontSize: 17),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),

                        Row(
                          children: [
                            const Text(
                              'Donation Type: ',
                              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
                            ),
                            Expanded(
                              child: Text(
                                donationType,
                                style: const TextStyle(fontSize: 17),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),

                        // Social Media Icons
                        const Text(
                          'Profile:',
                          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
                        ),
                        const SizedBox(height: 8),
                        Row(
                          children: [
                            _SocialButton(
                              icon: Icons.facebook,
                              label: 'Facebook',
                              onTap: () {}, // You can add launch URL later
                            ),
                            const SizedBox(width: 16),
                            _SocialButton(
                              icon: Icons.camera_alt,
                              label: 'Instagram',
                              onTap: () {},
                            ),
                            const SizedBox(width: 16),
                            _SocialButton(
                              icon: Icons.language,
                              label: 'Website',
                              onTap: () {},
                            ),
                          ],
                        ),

                        const SizedBox(height: 16),
                        SizedBox(
                          width: double.infinity,
                          child: ElevatedButton(
                            onPressed: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) =>
                                      DonationForm(
                                        donationType: donationType,
                                        ngoId: widget.ngoId,
                                        ngoName: organizationName,
                                      ),
                                ),
                              );
                            },
                            style: ElevatedButton.styleFrom(
                              backgroundColor: const Color(0xFF578E7E),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(8),
                              ),
                              padding: const EdgeInsets.symmetric(vertical: 16),
                            ),
                            child: const Text(
                              'Donate Now',
                              style: TextStyle(
                                fontSize: 20,
                                color: Color(0xFFF1E5CA),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SocialButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;

  const _SocialButton({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        GestureDetector(
          onTap: onTap,
          child: Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(color: Colors.grey),
            ),
            child: Icon(icon, size: 28),
          ),
        ),
        const SizedBox(height: 4),
        Text(
          label,
          style: const TextStyle(fontSize: 14),
        ),
      ],
    );
  }
}