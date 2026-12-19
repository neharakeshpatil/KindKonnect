import 'package:flutter/material.dart';
import 'package:flutter_form_builder/flutter_form_builder.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:intl/intl.dart';
import 'package:firebase_auth/firebase_auth.dart';

class ApplicationForm extends StatefulWidget {
  final String eventId;

  const ApplicationForm({Key? key, required this.eventId}) : super(key: key);

  @override
  _ApplicationFormState createState() => _ApplicationFormState();
}

class _ApplicationFormState extends State<ApplicationForm> {
  final _formKey = GlobalKey<FormBuilderState>();
  List<Map<String, dynamic>> formFields = [];
  String formTitle = 'Application Form';
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadFormFields();
  }

  Future<void> _loadFormFields() async {
    try {
      final doc = await FirebaseFirestore.instance
          .collection('Event')
          .doc(widget.eventId)
          .get();

      final fields = doc.data()?['formFields'];
      final title = (doc.data()?['formTitle'] ?? '').toString().trim();
      if (!mounted) return;
      setState(() {
        if (title.isNotEmpty) formTitle = title;
        if (fields is List) {
          formFields = fields
              .map((e) => Map<String, dynamic>.from(e as Map))
              .toList();
        }
        isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() => isLoading = false);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Could not load the form. Please try again.")),
      );
    }
  }

  bool _isSubmitting = false;

  void _snack(String text) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));
  }

  Future<void> _submitResponse() async {
    if (_isSubmitting) return; // ignore double taps
    if (!(_formKey.currentState?.saveAndValidate() ?? false)) return;

    final formData = _formKey.currentState?.value;

    // A required group of checkboxes needs at least one ticked option
    for (var i = 0; i < formFields.length; i++) {
      final f = formFields[i];
      if (f['type'] == 'Checkbox' && f['required'] == true) {
        final options = (f['options'] as List?) ?? [];
        final anyTicked = options.any((o) => formData?['field_${i}_$o'] == true);
        if (!anyTicked) {
          _snack("Please select at least one option for \"${f['label']}\"");
          return;
        }
      }
    }

    bool hasData = formData?.values.any((value) =>
    value != null &&
        value.toString().trim().isNotEmpty &&
        value != false) ??
        false;

    if (!hasData) {
      _snack("Please fill at least one field");
      return;
    }

    final user = FirebaseAuth.instance.currentUser;
    if (user == null) {
      _snack("Please log in to apply.");
      return;
    }

    setState(() => _isSubmitting = true);
    try {
      final db = FirebaseFirestore.instance;

      // 1. The event must exist, belong to an NGO, and still have room
      final eventDoc = await db.collection('Event').doc(widget.eventId).get();
      final event = eventDoc.data();
      final ngoId = (event?['ngoId'] ?? '').toString();
      if (!eventDoc.exists || ngoId.isEmpty) {
        _snack("This event is not accepting applications.");
        return;
      }

      final required = int.tryParse(
          (event?['eventinfo']?['volunteersRequired'] ?? '').toString());
      final accepted = ((event?['acceptedCount'] as num?) ?? 0).toInt();
      if (required != null && accepted >= required) {
        _snack("Sorry, this event already has all the volunteers it needs.");
        return;
      }

      // 2. One application per person per event
      final existing = await db
          .collection('responses')
          .where('userId', isEqualTo: user.uid)
          .where('eventId', isEqualTo: widget.eventId)
          .limit(1)
          .get();
      if (existing.docs.isNotEmpty) {
        final status =
        (existing.docs.first.data()['status'] ?? 'pending').toString();
        _snack(status == 'accepted'
            ? "You are already accepted for this event."
            : status == 'rejected'
            ? "Your application for this event was not accepted."
            : "You have already applied. Please wait for the NGO's response.");
        return;
      }

      // Save the applicant's real name so the NGO doesn't depend on question 1
      String applicantName = '';
      try {
        final userDoc = await db.collection('users').doc(user.uid).get();
        applicantName = (userDoc.data()?['username'] ?? '').toString().trim();
      } catch (_) {}
      if (applicantName.isEmpty) applicantName = user.email ?? 'Volunteer';

      await db.collection('responses').add({
        'applicantName': applicantName,
        'eventId': widget.eventId,
        'ngoId': ngoId,
        'formData': formData,
        'timestamp': FieldValue.serverTimestamp(),
        'status': 'pending',
        'userId': user.uid,
      });

      _snack("Application submitted successfully!");
      if (!mounted) return;
      Navigator.pop(context);
    } catch (e) {
      _snack("Could not submit your application. Please check your connection and try again.");
    } finally {
      if (mounted) setState(() => _isSubmitting = false);
    }
  }

  Widget _buildFormField(Map<String, dynamic> field, int index) {
    return Card(
      color: const Color(0xFFF1E5CA),
      margin: const EdgeInsets.only(bottom: 10),
      child: Padding(
        padding: const EdgeInsets.all(10),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              (field['label'].isNotEmpty ? field['label'] : "Untitled Field") +
                  (field['required'] == true ? " *" : ""),
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            _buildFieldWidget(field, index),
          ],
        ),
      ),
    );
  }

  Widget _buildFieldWidget(Map<String, dynamic> field, int index) {
    switch (field['type']) {
      case 'TextField':
        return FormBuilderTextField(
          name: "field_$index",
          decoration: const InputDecoration(
            contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 14),
            filled: true,
            fillColor: Color(0xFFF1E5CA),
            border: OutlineInputBorder(),
          ),
          validator: (value) {
            if (field['required'] == true && (value == null || value.isEmpty)) {
              return 'This field is required';
            }
            return null;
          },
        );

      case 'Dropdown':
        return FormBuilderDropdown<String>(
          name: "field_$index",
          items: field["options"]
              .map<DropdownMenuItem<String>>(
                (option) => DropdownMenuItem<String>(
              value: option.toString(),
              child: Text(option.toString()),
            ),
          )
              .toList(),
          decoration: const InputDecoration(
            contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 14),
            filled: true,
            fillColor: Color(0xFFF1E5CA),
            border: OutlineInputBorder(),
          ),
          validator: (value) {
            if (field['required'] == true && value == null) {
              return 'Please select an option';
            }
            return null;
          },
        );

      case 'Checkbox':
        return Column(
          children: field["options"].map<Widget>((option) {
            return FormBuilderCheckbox(
              name: "field_${index}_$option",
              title: Text(option.toString()),
            );
          }).toList(),
        );

      case 'RadioButton':
        return FormBuilderRadioGroup<String>(
          name: "field_$index",
          options: field["options"]
              .map<FormBuilderFieldOption<String>>(
                (option) => FormBuilderFieldOption<String>(
              value: option.toString(),
              child: Text(option.toString()),
            ),
          )
              .toList(),
          validator: (value) {
            if (field['required'] == true && value == null) {
              return 'Please select an option';
            }
            return null;
          },
        );

      case 'Date':
        return FormBuilderDateTimePicker(
          name: "field_$index",
          inputType: InputType.date,
          format: DateFormat("yyyy-MM-dd"),
          decoration: const InputDecoration(
            labelText: "Select Date",
            contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 14),
            filled: true,
            fillColor: Color(0xFFF1E5CA),
            border: OutlineInputBorder(),
          ),
          validator: (value) {
            if (field['required'] == true && value == null) {
              return 'Please select a date';
            }
            return null;
          },
        );

      case 'Time':
        return FormBuilderDateTimePicker(
          name: "field_$index",
          inputType: InputType.time,
          format: DateFormat("HH:mm"),
          decoration: const InputDecoration(
            labelText: "Select Time",
            contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 14),
            filled: true,
            fillColor: Color(0xFFF1E5CA),
            border: OutlineInputBorder(),
          ),
          validator: (value) {
            if (field['required'] == true && value == null) {
              return 'Please select a time';
            }
            return null;
          },
        );

      default:
        return Container();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFDF6E4),
      appBar: AppBar(
        title: Text(formTitle, style: const TextStyle(color: Colors.white)),
        backgroundColor: const Color(0xFF578E7E),
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : formFields.isEmpty
          ? const Center(
          child: Text('No application form available for this event'))
          : Padding(
        padding: const EdgeInsets.all(16.0),
        child: FormBuilder(
          key: _formKey,
          child: Column(
            children: [
              Expanded(
                child: ListView.builder(
                  itemCount: formFields.length,
                  itemBuilder: (context, index) {
                    return _buildFormField(formFields[index], index);
                  },
                ),
              ),
              const SizedBox(height: 10),
              ElevatedButton(
                onPressed: _submitResponse,
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF578E7E),
                  minimumSize: const Size(double.infinity, 50),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
                child: const Text(
                  "Submit Application",
                  style:
                  TextStyle(fontSize: 16, color: Colors.white),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}