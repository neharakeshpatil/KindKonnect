import 'package:flutter/material.dart';
import 'package:flutter_form_builder/flutter_form_builder.dart';
import 'package:intl/intl.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'manageEventPage.dart';

class DynamicFormPage extends StatefulWidget {
  final String eventId;
  final Map<String, dynamic>? eventData;

  const DynamicFormPage({Key? key, required this.eventId, this.eventData})
      : super(key: key);

  @override
  _DynamicFormPageState createState() => _DynamicFormPageState();
}

class _DynamicFormPageState extends State<DynamicFormPage> {
  final _formKey = GlobalKey<FormBuilderState>();
  List<Map<String, dynamic>> fields = [];
  bool isPreviewMode = false;
  String formTitle = "Untitled Form";
  bool isEditingTitle = false;

  void _addField(String fieldType) {
    setState(() {
      fields.add({
        "type": fieldType,
        "label": "",
        "options": [],
        "required": false,
        "value": null,
      });
    });
  }

  void _removeField(int index) {
    setState(() {
      fields.removeAt(index);
    });
  }

  void _updateLabel(int index, String label) {
    setState(() {
      fields[index]["label"] = label;
    });
  }

  void _updateOptions(int index, String options) {
    setState(() {
      fields[index]["options"] = options.split(',').map((e) => e.trim()).toList();
    });
  }

  bool _isSubmitting = false;

  String? _validateFields() {
    if (fields.isEmpty) return "Please add at least one field!";
    for (int i = 0; i < fields.length; i++) {
      final f = fields[i];
      final label = (f['label'] ?? '').toString().trim();
      if (label.isEmpty) return "Please enter a label for field ${i + 1}.";

      final needsOptions =
      ['Dropdown', 'RadioButton', 'Checkbox'].contains(f['type']);
      final options = (f['options'] as List)
          .where((o) => o.toString().trim().isNotEmpty)
          .toList();
      if (needsOptions && options.isEmpty) {
        return "Please add options for \"$label\".";
      }
    }
    return null;
  }

  Future<void> _confirmAndSubmit(String eventId) async {
    if (_isSubmitting) return;

    final error = _validateFields();
    if (error != null) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(error)));
      return;
    }

    setState(() => _isSubmitting = true);
    try {
      final formFields = fields.map((field) => {
        'type': field['type'],
        'label': field['label'].toString().trim(),
        'required': field['required'] == true,
        'options': (field['options'] as List)
            .map((o) => o.toString().trim())
            .where((o) => o.isNotEmpty)
            .toList(),
      }).toList();

      await FirebaseFirestore.instance.collection('Event').doc(eventId).set({
        ...?widget.eventData,
        'formFields': formFields,
        if (formTitle.trim().isNotEmpty && formTitle != 'Untitled Form')
          'formTitle': formTitle.trim(),
        'createdAt': FieldValue.serverTimestamp(),
      });

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Event created successfully!")),
      );
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (context) => ManageEventsPage()),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Could not create the event. Please try again.")),
      );
    } finally {
      if (mounted) setState(() => _isSubmitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Color(0xFFFDF6E4),
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
        title: isEditingTitle
            ? TextField(
          autofocus: true,
          style: const TextStyle(color: Colors.white, fontSize: 18),
          decoration: const InputDecoration(
            border: InputBorder.none,
            hintText: "Enter Form Title",
            hintStyle: TextStyle(color: Colors.white70),
          ),
          onSubmitted: (value) {
            setState(() {
              formTitle = value.isNotEmpty ? value : "Untitled Form";
              isEditingTitle = false;
            });
          },
        )
            : InkWell(
          onTap: !isPreviewMode
              ? () => setState(() => isEditingTitle = true)
              : null,
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 8.0),
            child: Text(
              formTitle,
              style: const TextStyle(
                fontSize: 20,
                color: Colors.white,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ),
        centerTitle: true,
        backgroundColor: const Color(0xFF578E7E),
        elevation: 4,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(
            bottom: Radius.circular(1),
          ),
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            Expanded(
              child: FormBuilder(
                key: _formKey,
                child: ListView.builder(
                  itemCount: fields.length,
                  itemBuilder: (context, index) {
                    final field = fields[index];

                    return Card(
                      color: const Color(0xFFF1E5CA),
                      margin: const EdgeInsets.only(bottom: 10),
                      child: Padding(
                        padding: const EdgeInsets.all(10),
                        child: Stack(
                          children: [
                            if (!isPreviewMode)
                              Positioned(
                                right: 0,
                                top: 0,
                                child: Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                  child: Text(
                                    field["type"],
                                    style: const TextStyle(
                                      color: Color(0xFF578E7E),
                                      fontSize: 12,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ),
                              ),
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  (field["label"].isNotEmpty ? field["label"] : "Untitled Field") +
                                      (field["required"] == true ? " *" : ""),
                                  style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                                ),
                                const SizedBox(height: 8),
                                if (isPreviewMode) ...[
                                  if (field["type"] == "TextField")
                                    FormBuilderTextField(name: "field_$index"),
                                  if (field["type"] == "Dropdown")
                                    FormBuilderDropdown<String>(
                                      name: "field_$index",
                                      items: field["options"]
                                          .map<DropdownMenuItem<String>>(
                                            (option) => DropdownMenuItem<String>(value: option, child: Text(option)),
                                      )
                                          .toList(),
                                    ),
                                  if (field["type"] == "Checkbox")
                                    Column(
                                      children: field["options"].map<Widget>((option) {
                                        return FormBuilderCheckbox(
                                          name: option,
                                          title: Text(option),
                                        );
                                      }).toList(),
                                    ),
                                  if (field["type"] == "RadioButton")
                                    FormBuilderRadioGroup<String>(
                                      name: "field_$index",
                                      options: field["options"]
                                          .map<FormBuilderFieldOption<String>>(
                                            (option) => FormBuilderFieldOption<String>(value: option, child: Text(option)),
                                      )
                                          .toList(),
                                    ),
                                  if (field["type"] == "Date")
                                    FormBuilderDateTimePicker(
                                      name: "field_$index",
                                      inputType: InputType.date,
                                      format: DateFormat("yyyy-MM-dd"),
                                      decoration: const InputDecoration(labelText: "Select Date"),
                                    ),
                                  if (field["type"] == "Time")
                                    FormBuilderDateTimePicker(
                                      name: "field_$index",
                                      inputType: InputType.time,
                                      format: DateFormat("HH:mm"),
                                      decoration: const InputDecoration(labelText: "Select Time"),
                                    ),
                                ] else ...[
                                  TextFormField(
                                    decoration: const InputDecoration(labelText: "Field Label"),
                                    initialValue: field["label"],
                                    onChanged: (value) => _updateLabel(index, value),
                                  ),
                                  if (["Checkbox", "RadioButton", "Dropdown"].contains(field["type"]))
                                    TextFormField(
                                      decoration: const InputDecoration(labelText: "Enter options (comma separated)"),
                                      initialValue: field["options"].join(", "),
                                      onChanged: (value) => _updateOptions(index, value),
                                    ),
                                  CheckboxListTile(
                                    contentPadding: EdgeInsets.zero,
                                    controlAffinity: ListTileControlAffinity.leading,
                                    dense: true,
                                    activeColor: const Color(0xFF578E7E),
                                    title: const Text("Required"),
                                    value: field["required"] == true,
                                    onChanged: (v) =>
                                        setState(() => fields[index]["required"] = v ?? false),
                                  ),
                                  Align(
                                    alignment: Alignment.centerRight,
                                    child: TextButton(
                                      onPressed: () => _removeField(index),
                                      child: const Text("Remove", style: TextStyle(color: Color(0xFF578E7E))),
                                    ),
                                  ),
                                ],
                              ],
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ),
            ),
            ElevatedButton(
              onPressed: () => setState(() => isPreviewMode = !isPreviewMode),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF578E7E),
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                  side: const BorderSide(color: Color(0xFF578E7E), width: 2),
                ),
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
              ),
              child: Text(
                isPreviewMode ? "Edit Form" : "Preview Form",
                style: const TextStyle(fontSize: 16),
              ),
            ),
            if (isPreviewMode)
              const SizedBox(height: 10),
            if (isPreviewMode)
              ElevatedButton(
                onPressed: _isSubmitting ? null : () => _confirmAndSubmit(widget.eventId),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF578E7E),
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                ),
                child: const Text(
                  "Confirm and Submit",
                  style: TextStyle(fontSize: 16),
                ),
              ),
          ],
        ),
      ),
      floatingActionButton: isPreviewMode
          ? null
          : FloatingActionButton(
        onPressed: () {
          showModalBottomSheet(
            context: context,
            shape: const RoundedRectangleBorder(
              borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
            ),
            builder: (context) {
              return Wrap(
                children: [
                  _buildFieldOption(Icons.text_fields, "Text Field", "TextField"),
                  _buildFieldOption(Icons.arrow_drop_down_circle, "Dropdown", "Dropdown"),
                  _buildFieldOption(Icons.radio_button_checked, "Radio Button", "RadioButton"),
                  _buildFieldOption(Icons.check_box, "Checkbox", "Checkbox"),
                  _buildFieldOption(Icons.calendar_today, "Date Picker", "Date"),
                  _buildFieldOption(Icons.access_time, "Time Picker", "Time"),
                ],
              );
            },
          );
        },
        backgroundColor: const Color(0xFF578E7E),
        foregroundColor: Colors.white,
        child: const Icon(Icons.add),
      ),
    );
  }

  ListTile _buildFieldOption(IconData icon, String title, String type) {
    return ListTile(
      leading: Icon(icon),
      title: Text(title),
      onTap: () {
        _addField(type);
        Navigator.pop(context);
      },
    );
  }
}