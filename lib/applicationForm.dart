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
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadFormFields();
  }

  Future<void> _loadFormFields() async {
    try {
      DocumentSnapshot doc = await FirebaseFirestore.instance
          .collection('Event')
          .doc(widget.eventId)
          .get();

      if (doc.exists && doc.data().toString().contains('formFields')) {
        setState(() {
          formFields = List<Map<String, dynamic>>.from(doc['formFields'] ?? []);
          isLoading = false;
        });
      } else {
        setState(() {
          isLoading = false;
        });
      }
    } catch (e) {
      setState(() {
        isLoading = false;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Error loading form: $e")),
      );
    }
  }

  Future<void> _submitResponse() async {
    if (_formKey.currentState?.saveAndValidate() ?? false) {
      final formData = _formKey.currentState?.value;

      bool hasData = formData?.values.any((value) =>
      value != null &&
          value.toString().trim().isNotEmpty &&
          value != false) ??
          false;

      if (!hasData) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Please fill at least one field")),
        );
        return;
      }

      try {
        final user = FirebaseAuth.instance.currentUser;

        // Get event to fetch ngoId
        final eventDoc = await FirebaseFirestore.instance
            .collection('Event')
            .doc(widget.eventId)
            .get();

        final ngoId = (eventDoc.data() as Map<String, dynamic>?)?['ngoId'] ?? '';

        await FirebaseFirestore.instance.collection('responses').add({
          'eventId': widget.eventId,
          'ngoId': ngoId,
          'formData': formData,
          'timestamp': FieldValue.serverTimestamp(),
          'status': 'pending',
          'userId': user?.uid ?? '', // Correct field name
        });


        // Create notification for NGO
        await FirebaseFirestore.instance.collection('notifications').add({
          'ngoId': ngoId,
          'eventId': widget.eventId,
          'type': 'application_submitted',
          'message': 'A new application was submitted for your event.',
          'timestamp': FieldValue.serverTimestamp(),
          'seen': false,
        });

        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Application submitted successfully!")),
        );

        Navigator.pop(context);
      } catch (e) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Error submitting application: $e")),
        );
      }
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
              field['label'].isNotEmpty ? field['label'] : "Untitled Field",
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
              validator: (value) {
                if (field['required'] == true && value != true) {
                  return 'This option is required';
                }
                return null;
              },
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
        title:
        const Text('Application Form', style: TextStyle(color: Colors.white)),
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