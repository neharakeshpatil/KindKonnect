import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class DonationForm extends StatefulWidget {
  final String donationType;
  final String ngoId;
  final String ngoName;

  const DonationForm({
    Key? key,
    required this.donationType,
    required this.ngoId,
    required this.ngoName,
  }) : super(key: key);

  @override
  _DonationFormState createState() => _DonationFormState();
}

class _DonationFormState extends State<DonationForm> {
  final _formKey = GlobalKey<FormState>();
  String donorName = '';
  String? idType;

  // "Food, Clothes ,Books" -> [Food, Clothes, Books]; never empty
  List<String> get _donationItems {
    final items = widget.donationType
        .split(',')
        .map((e) => e.trim())
        .where((e) => e.isNotEmpty && e != 'Not specified')
        .toList();
    return items.isEmpty ? ['Other'] : items;
  }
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
                _buildTextField("Enter on whose name you want to donate", "Enter your full name", (value) {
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
                _buildCheckboxField("What do you want to donate?", _donationItems),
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

  bool _isSubmitting = false;

  Widget _buildSubmitButton() {
    return Center(
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(horizontal: 12),
        child: ElevatedButton(
          style: ElevatedButton.styleFrom(
            backgroundColor: const Color(0xFF578E7E),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
          ),
          onPressed: _isSubmitting ? null : _submitDonation,
          child: const Text("Submit", style: TextStyle(fontSize: 18, color: Colors.white)),
        ),
      ),
    );
  }

  void _showMessage(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
  }

  /// Returns an error message, or null if everything is valid.
  String? _validateDonation() {
    if (idType == null) return "Please select an ID type.";

    if (idType == "Aadhaar") {
      idNumber = idNumber.replaceAll(' ', '');
      if (!RegExp(r'^\d{12}$').hasMatch(idNumber)) {
        return "Aadhaar number must be 12 digits.";
      }
    } else {
      idNumber = idNumber.trim().toUpperCase();
      if (!RegExp(r'^[A-Z]{5}[0-9]{4}[A-Z]$').hasMatch(idNumber)) {
        return "Enter a valid PAN (e.g. ABCDE1234F).";
      }
    }

    if (selectedItems.isEmpty) return "Please select what you want to donate.";
    if (donationMethod == null) return "Please choose how you would like to donate.";
    if (pickupDate == null) return "Please select a date.";
    if (pickupTime == null) return "Please select a time.";
    return null;
  }

  Future<void> _submitDonation() async {
    if (!_formKey.currentState!.validate()) return;
    _formKey.currentState!.save();

    final error = _validateDonation();
    if (error != null) {
      _showMessage(error);
      return;
    }

    final user = FirebaseAuth.instance.currentUser;
    if (user == null) {
      _showMessage("Please log in to donate.");
      return;
    }

    setState(() => _isSubmitting = true);
    try {
      await FirebaseFirestore.instance.collection('donations').add({
        'userId': user.uid,
        'ngoId': widget.ngoId,
        'ngoName': widget.ngoName,
        'name': donorName.trim(),
        'idType': idType,
        'idNumberLast4': idNumber.substring(idNumber.length - 4),
        'donationItems': selectedItems,
        'donationMethod': donationMethod,
        'pickupLocation': donationMethod == "Pickup" ? pickupLocation.trim() : '',
        'pickupDate': pickupDate?.toIso8601String(),
        'pickupTime':
        '${pickupTime!.hour}:${pickupTime!.minute.toString().padLeft(2, '0')}',
        'timestamp': FieldValue.serverTimestamp(),
        'status': 'pending',
      });

      if (!mounted) return;
      _showMessage("Form submitted successfully!");
      Navigator.pop(context);
    } catch (e) {
      if (!mounted) return;
      _showMessage("Failed to submit. Please check your connection and try again.");
    } finally {
      if (mounted) setState(() => _isSubmitting = false);
    }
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