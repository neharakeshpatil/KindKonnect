import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class DonationForm extends StatefulWidget {
  final String donationType;

  const DonationForm({Key? key, required this.donationType}) : super(key: key);

  @override
  _DonationFormState createState() => _DonationFormState();
}

class _DonationFormState extends State<DonationForm> {
  final _formKey = GlobalKey<FormState>();
  String donorName = '';
  String? idType;
  String idNumber = '';
  List<String> selectedItems = [];
  String? donationMethod;
  String pickupLocation = '';
  DateTime? pickupDate;
  TimeOfDay? pickupTime;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFDF6E4),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 32),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 30),
                Row(
                  children: [
                    IconButton(
                      icon: const Icon(Icons.arrow_back, color: Colors.black),
                      onPressed: () {
                        Navigator.pop(context);
                      },
                    ),
                    const Text(
                      "Donate Form",
                      style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                _buildTextField("Enter your name", "Enter your full name", (value) {
                  setState(() {
                    donorName = value!;
                  });
                }),
                const SizedBox(height: 16),
                _buildDropdownField("Select ID Type", idType, ["Aadhaar", "PAN Card"], (value) {
                  setState(() {
                    idType = value;
                  });
                }),
                const SizedBox(height: 16),
                if (idType != null)
                  _buildTextField(
                    idType == "Aadhaar" ? "Aadhaar Number" : "PAN Number",
                    "Enter your $idType Number",
                        (value) {
                      setState(() {
                        idNumber = value!;
                      });
                    },
                  ),
                const SizedBox(height: 16),
                _buildCheckboxField("What do you want to donate?", widget.donationType.split(',')),
                const SizedBox(height: 16),
                _buildRadioField("How would you like to donate?", ["Self", "Pickup"], donationMethod, (value) {
                  setState(() {
                    donationMethod = value;
                  });
                }),
                const SizedBox(height: 16),
                if (donationMethod == "Self") ...[
                  _buildDatePickerField("Select Donation Date", pickupDate, () async {
                    DateTime? pickedDate = await _selectDate(context);
                    if (pickedDate != null) {
                      setState(() {
                        pickupDate = pickedDate;
                      });
                    }
                  }),
                  const SizedBox(height: 16),
                  _buildTimePickerField("Select Donation Time", pickupTime, () async {
                    TimeOfDay? pickedTime = await _selectTime(context);
                    if (pickedTime != null) {
                      setState(() {
                        pickupTime = pickedTime;
                      });
                    }
                  }),
                ],
                if (donationMethod == "Pickup") ...[
                  _buildTextField("Pickup Location", "Enter Pickup Location", (value) {
                    setState(() {
                      pickupLocation = value!;
                    });
                  }),
                  const SizedBox(height: 16),
                  _buildDatePickerField("Select Pickup Date", pickupDate, () async {
                    DateTime? pickedDate = await _selectDate(context);
                    if (pickedDate != null) {
                      setState(() {
                        pickupDate = pickedDate;
                      });
                    }
                  }),
                  const SizedBox(height: 16),
                  _buildTimePickerField("Select Pickup Time", pickupTime, () async {
                    TimeOfDay? pickedTime = await _selectTime(context);
                    if (pickedTime != null) {
                      setState(() {
                        pickupTime = pickedTime;
                      });
                    }
                  }),
                ],
                const SizedBox(height: 40),
                _buildSubmitButton(),
                const SizedBox(height: 20),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Future<DateTime?> _selectDate(BuildContext context) async {
    return await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime.now(),
      lastDate: DateTime(2100),
    );
  }

  Future<TimeOfDay?> _selectTime(BuildContext context) async {
    return await showTimePicker(
      context: context,
      initialTime: TimeOfDay.now(),
    );
  }

  Widget _buildTextField(String label, String hint, FormFieldSetter<String> onSaved, {bool isOptional = false}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w500)),
        const SizedBox(height: 8),
        TextFormField(
          decoration: InputDecoration(
            hintText: hint,
            filled: true,
            fillColor: const Color(0xFFF1E5CA),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10.0),
              borderSide: BorderSide.none,
            ),
          ),
          validator: isOptional
              ? null
              : (value) {
            if (value == null || value.isEmpty) {
              return 'This field cannot be empty';
            }
            return null;
          },
          onSaved: onSaved,
        ),
      ],
    );
  }

  Widget _buildDropdownField(String label, String? value, List<String> items, ValueChanged<String?> onChanged) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w500)),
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
              value: value,
              hint: const Text("Select your ID type"),
              items: items.map<DropdownMenuItem<String>>((String value) {
                return DropdownMenuItem<String>(
                  value: value,
                  child: Text(value),
                );
              }).toList(),
              onChanged: onChanged,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildCheckboxField(String label, List<String> items) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w500)),
        ...items.map((item) {
          return CheckboxListTile(
            title: Text(item),
            value: selectedItems.contains(item),
            onChanged: (bool? value) {
              setState(() {
                if (value!) {
                  selectedItems.add(item);
                } else {
                  selectedItems.remove(item);
                }
              });
            },
          );
        }).toList(),
      ],
    );
  }

  Widget _buildRadioField(String label, List<String> options, String? groupValue, ValueChanged<String?> onChanged) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w500)),
        ...options.map((option) {
          return RadioListTile(
            title: Text(option == "Self" ? "I will go and donate" : "I want someone to pick it up"),
            value: option,
            groupValue: groupValue,
            onChanged: onChanged,
          );
        }).toList(),
      ],
    );
  }

  Widget _buildSubmitButton() {
    return Center(
      child: Container(
        width: double.infinity, // This will make the button fill the available width
        padding: const EdgeInsets.symmetric(horizontal: 12), // Optional, to add padding around the button
        child: ElevatedButton(
          style: ElevatedButton.styleFrom(
            backgroundColor: const Color(0xFF578E7E),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
          ),
          onPressed: () async {
            if (_formKey.currentState!.validate()) {
              _formKey.currentState!.save();

              try {
                final user = FirebaseAuth.instance.currentUser;

                final donationData = {
                  'userId': user?.uid ?? '',
                  'name': donorName,
                  'idType': idType,
                  'idNumber': idNumber,
                  'donationItems': selectedItems,
                  'donationMethod': donationMethod,
                  'pickupLocation': pickupLocation,
                  'pickupDate': pickupDate?.toIso8601String(),
                  'pickupTime': pickupTime != null
                      ? '${pickupTime!.hour}:${pickupTime!.minute.toString().padLeft(2, '0')}'
                      : null,
                  'timestamp': FieldValue.serverTimestamp(),
                  'status': 'pending',
                };

                // 1. Save donation
                await FirebaseFirestore.instance.collection('donations').add(donationData);

                // 2. Find NGO by unique ID
                const donatedNGOUniqueID = "1234578"; // Replace with dynamic ID if needed
                final ngoQuery = await FirebaseFirestore.instance
                    .collection('NGOs')
                    .where('ngoDetails.uniqueID', isEqualTo: donatedNGOUniqueID)
                    .get();

                if (ngoQuery.docs.isNotEmpty) {
                  final ngoDoc = ngoQuery.docs.first;
                  final ngoUID = ngoDoc['uid'];
                  final ngoUsername = ngoDoc['username'];

                  // 3. Send notification
                  await FirebaseFirestore.instance.collection('user_notifications').add({
                    'receiver_uid': ngoUID,
                    'message': "You received a new donation from $donorName.",
                    'timestamp': FieldValue.serverTimestamp(),
                    'username': ngoUsername,
                  });
                  print("✅ Notification sent to: $ngoUsername");
                } else {
                  print("❌ NGO with uniqueID not found");
                }

                // 4. Confirmation message
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text("Form submitted successfully!")),
                );

                Navigator.pop(context);
              } catch (e) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text("Failed to submit: $e")),
                );
              }
            }
          },
          child: const Text("Submit", style: TextStyle(fontSize: 18, color: Colors.white)),
        ),
      ),
    );
  }



  Widget _buildDatePickerField(String label, DateTime? selectedDate, VoidCallback onTap) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w500)),
        const SizedBox(height: 8),
        GestureDetector(
          onTap: onTap,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            decoration: BoxDecoration(
              color: const Color(0xFFF1E5CA),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  selectedDate != null
                      ? "${selectedDate.day}/${selectedDate.month}/${selectedDate.year}"
                      : "Select Date",
                  style: const TextStyle(fontSize: 16),
                ),
                const Icon(Icons.calendar_today, color: Colors.black54),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildTimePickerField(String label, TimeOfDay? selectedTime, VoidCallback onTap) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w500)),
        const SizedBox(height: 8),
        GestureDetector(
          onTap: onTap,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            decoration: BoxDecoration(
              color: const Color(0xFFF1E5CA),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  selectedTime != null
                      ? "${selectedTime.hour}:${selectedTime.minute.toString().padLeft(2, '0')}"
                      : "Select Time",
                  style: const TextStyle(fontSize: 16),
                ),
                const Icon(Icons.access_time, color: Colors.black54),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
