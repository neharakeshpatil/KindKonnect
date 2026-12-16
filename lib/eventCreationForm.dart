import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:kindkonnect/homePage_NGO.dart';
import 'package:intl/intl.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'DynamicForm.dart';
import 'ngo_helper.dart';

class EventCreationFormScreen extends StatefulWidget {
  @override
  _EventCreationFormScreenState createState() => _EventCreationFormScreenState();
}

class _EventCreationFormScreenState extends State<EventCreationFormScreen> {
  final picker = ImagePicker();
  File? _pickedImage;

  TextEditingController _organizerController = TextEditingController();
  TextEditingController _eventNameController = TextEditingController();
  TextEditingController _locationController = TextEditingController();
  TextEditingController _dateController = TextEditingController();
  TextEditingController _timeController = TextEditingController();
  TextEditingController _descriptionController = TextEditingController();
  TextEditingController _volunteerController = TextEditingController();

  Future<void> _selectDate(BuildContext context) async {
    DateTime? picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime.now(),
      lastDate: DateTime(2100),
    );
    if (picked != null) {
      setState(() {
        _dateController.text = DateFormat('yyyy-MM-dd').format(picked);
      });
    }
  }

  Future<void> _selectTime(BuildContext context) async {
    TimeOfDay? picked = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.now(),
    );
    if (picked != null) {
      setState(() {
        _timeController.text = picked.format(context);
      });
    }
  }

  Future<void> _pickImageFromGallery() async {
    final pickedFile = await picker.pickImage(source: ImageSource.gallery, imageQuality: 80);
    if (pickedFile != null) {
      setState(() {
        _pickedImage = File(pickedFile.path);
      });
    }
  }

  String? _validateEvent() {
    if (_organizerController.text.trim().isEmpty) return "Please enter the organizer name.";
    if (_eventNameController.text.trim().isEmpty) return "Please enter the event name.";
    if (_locationController.text.trim().isEmpty) return "Please enter the location.";
    if (_dateController.text.trim().isEmpty) return "Please select the event date.";
    if (_timeController.text.trim().isEmpty) return "Please select the event time.";
    if (_descriptionController.text.trim().isEmpty) return "Please describe the event.";
    final volunteers = int.tryParse(_volunteerController.text.trim());
    if (volunteers == null || volunteers <= 0) {
      return "Enter a valid number of volunteers (1 or more).";
    }
    return null;
  }

  Future<void> _onNext() async {
    final error = _validateEvent();
    if (error != null) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(error)));
      return;
    }

    final ngoId = await getCurrentNgoId();
    if (!mounted) return;
    if (ngoId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Could not find your NGO profile. Please log in again.")),
      );
      return;
    }

    final eventId = FirebaseFirestore.instance.collection('Event').doc().id;
    final eventData = {
      'eventinfo': {
        'organizer': _organizerController.text.trim(),
        'eventName': _eventNameController.text.trim(),
        'location': _locationController.text.trim(),
        'date': _dateController.text.trim(),
        'time': _timeController.text.trim(),
        'description': _descriptionController.text.trim(),
        'volunteersRequired': _volunteerController.text.trim(),
        'imagePath': _pickedImage?.path ?? '',
      },
      'ngoId': ngoId,
    };

    // Nothing is saved yet. The event is created when the form is submitted.
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => DynamicFormPage(eventId: eventId, eventData: eventData),
      ),
    );
  }

  Widget _buildButton({required String text, required VoidCallback onPressed, bool isPrimary = true}) {
    return Expanded(
      child: isPrimary
          ? ElevatedButton(
        onPressed: onPressed,
        style: ElevatedButton.styleFrom(backgroundColor: Color(0xFF578E7E)),
        child: Text(text, style: TextStyle(color: Colors.white, fontSize: 16)),
      )
          : OutlinedButton(
        onPressed: onPressed,
        child: Text(text, style: TextStyle(color: Color(0xFF578E7E), fontSize: 16)),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Color(0xFFFDF6E4),
      appBar: AppBar(
        backgroundColor: Color(0xFFFDF6E4),
        elevation: 0,
        automaticallyImplyLeading: false,
        title: Row(
          children: [
            Image.asset('assets/logo1.png', height: 40),
            SizedBox(width: 8),
            Text('KindKonnect',
                style: TextStyle(color: Colors.black, fontSize: 24, fontWeight: FontWeight.bold)),
          ],
        ),
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: EdgeInsets.all(20.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Text("Create an Event",
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              ),
              SizedBox(height: 20),
              _buildTextField("Organizer Name", _organizerController, "Name"),
              _buildTextField("Name of the event", _eventNameController, "Event"),
              _buildTextField("Location", _locationController, "Location"),
              _buildDateField("Date", _dateController, () => _selectDate(context)),
              _buildDateField("Time", _timeController, () => _selectTime(context)),
              _buildMultilineTextField("About the event", _descriptionController),
              _buildTextField("Number of Volunteers Required", _volunteerController,
                  "Enter number", keyboardType: TextInputType.number),

              SizedBox(height: 20),
              Text("Event Image", style: TextStyle(fontWeight: FontWeight.bold)),
              SizedBox(height: 8),
              GestureDetector(
                onTap: _pickImageFromGallery,
                child: Container(
                  height: 150,
                  width: double.infinity,
                  decoration: BoxDecoration(
                    border: Border.all(color: Colors.black),
                    color: Colors.grey[200],
                  ),
                  child: _pickedImage != null
                      ? Image.file(_pickedImage!, fit: BoxFit.cover)
                      : Center(child: Icon(Icons.image, size: 40, color: Colors.grey)),
                ),
              ),

              SizedBox(height: 30),
              Row(
                children: [
                  _buildButton(
                    text: "Back",
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(builder: (context) => DashboardPage()),
                      );
                    },
                    isPrimary: false,
                  ),
                  SizedBox(width: 16),
                  _buildButton(
                    text: "Next",
                    onPressed: _onNext,
                    isPrimary: true,
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTextField(String label, TextEditingController controller, String hint,
      {TextInputType keyboardType = TextInputType.text}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(label, style: TextStyle(fontWeight: FontWeight.bold)),
        TextField(
          controller: controller,
          keyboardType: keyboardType,
          decoration: InputDecoration(
            hintText: hint,
            hintStyle: TextStyle(color: Colors.black),
            enabledBorder: UnderlineInputBorder(
              borderSide: BorderSide(color: Colors.black),
            ),
            focusedBorder: UnderlineInputBorder(
              borderSide: BorderSide(color: Colors.black),
            ),
          ),
        ),
      ]),
    );
  }

  Widget _buildDateField(
      String label, TextEditingController controller, VoidCallback onTap) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(label, style: TextStyle(fontWeight: FontWeight.bold)),
        TextField(
          controller: controller,
          readOnly: true,
          onTap: onTap,
          decoration: InputDecoration(
            hintText: label,
            hintStyle: TextStyle(color: Colors.black),
            enabledBorder: UnderlineInputBorder(
              borderSide: BorderSide(color: Colors.black),
            ),
            focusedBorder: UnderlineInputBorder(
              borderSide: BorderSide(color: Colors.black),
            ),
          ),
        ),
      ]),
    );
  }

  Widget _buildMultilineTextField(String label, TextEditingController controller) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(label, style: TextStyle(fontWeight: FontWeight.bold)),
        TextField(
          controller: controller,
          maxLines: null,
          keyboardType: TextInputType.multiline,
          decoration: InputDecoration(
            hintText: "Enter details",
            hintStyle: TextStyle(color: Colors.black),
            enabledBorder: UnderlineInputBorder(
              borderSide: BorderSide(color: Colors.black),
            ),
            focusedBorder: UnderlineInputBorder(
              borderSide: BorderSide(color: Colors.black),
            ),
          ),
        ),
      ]),
    );
  }
}