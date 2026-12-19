import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'loginPeople.dart';
import 'auth_errors.dart';
import 'validators.dart';

class RegistrationScreen extends StatefulWidget {
  @override
  _RegistrationScreenState createState() => _RegistrationScreenState();
}

class _RegistrationScreenState extends State<RegistrationScreen> {
  String? _selectedGender;
  TextEditingController _dateController = TextEditingController();
  final TextEditingController _usernameController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _phoneController = TextEditingController();
  final TextEditingController _addressController = TextEditingController();
  final _formKey = GlobalKey<FormState>();

  bool _obscurePassword = true; // Password visibility toggle

  bool _isRegistering = false;

  void _toast(String msg, Color color, {bool long = false}) {
    Fluttertoast.showToast(
      msg: msg,
      toastLength: long ? Toast.LENGTH_LONG : Toast.LENGTH_SHORT,
      gravity: ToastGravity.BOTTOM,
      backgroundColor: color,
      textColor: Colors.white,
    );
  }

  Future<void> _register() async {
    if (_isRegistering) return; // ignore double taps
    if (!(_formKey.currentState?.validate() ?? false)) return;

    final String email = _emailController.text.trim();
    final String phone = normalizePhone(_phoneController.text) ?? _phoneController.text.trim();

    setState(() => _isRegistering = true);

    User? createdUser;
    bool success = false;
    try {
      final UserCredential userCredential = await FirebaseAuth.instance
          .createUserWithEmailAndPassword(
        email: email,
        password: _passwordController.text.trim(),
      );

      createdUser = userCredential.user;
      if (createdUser == null) throw Exception('no-user');

      await FirebaseFirestore.instance.collection('users').doc(createdUser.uid).set({
        'username': _usernameController.text.trim(),
        'email': email,
        'phone': phone,
        'address': _addressController.text.trim(),
        'gender': _selectedGender,
        'dob': _dateController.text,
        'createdAt': FieldValue.serverTimestamp(),
      });

      // Registration done: the person logs in explicitly on the next screen
      await FirebaseAuth.instance.signOut();
      success = true;
    } catch (e) {
      // Roll back the half-created account so they can try again cleanly
      try {
        await createdUser?.delete();
      } catch (_) {}
      _toast(friendlyAuthError(e), Colors.red, long: true);
      if (mounted) setState(() => _isRegistering = false);
    }

    if (!success) return;

    _toast("Registration Successful!", Colors.green);
    await Future.delayed(Duration(seconds: 2));
    if (!mounted) return;
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (context) => LoginScreen()),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Color(0xFFFFF8E1),
      body: SafeArea(
        child: SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 32),
            child: Form(
              key: _formKey,
              child: Column(
                children: [
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 4),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        Image.asset('assets/logo1.png'),
                        SizedBox(width: 8),
                        Text("KindKonnect", style: TextStyle(fontSize: 24,
                            fontWeight: FontWeight.bold)),
                      ],
                    ),
                  ),
                  Divider(color: Colors.black26, thickness: 0),
                  SizedBox(height: 24),
                  _buildTextField(
                      "Username", "Enter your username", _usernameController),
                  SizedBox(height: 16),
                  _buildPasswordField(), // Password field with eye toggle
                  SizedBox(height: 16),
                  _buildTextField(
                      "Email ID", "Enter your email", _emailController),
                  SizedBox(height: 16),
                  _buildTextField("Phone Number", "Enter your phone number",
                      _phoneController, keyboardType: TextInputType.phone),
                  SizedBox(height: 16),
                  _buildTextField(
                      "Address", "Enter your address", _addressController),
                  SizedBox(height: 16),
                  _buildDateField(context),
                  SizedBox(height: 16),
                  _buildGenderDropdown(),
                  SizedBox(height: 24),
                  _buildRegisterButton(),
                  SizedBox(height: 40),
                  _buildLoginOption(),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildTextField(String label, String hint,
      TextEditingController controller,
      {TextInputType keyboardType = TextInputType
          .text}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
            label, style: TextStyle(fontSize: 16, fontWeight: FontWeight.w500)),
        SizedBox(height: 8),
        TextFormField(
          controller: controller,
          keyboardType: keyboardType,
          decoration: InputDecoration(
            hintText: hint,
            hintStyle: TextStyle(color: Colors.black38),
            filled: true,
            fillColor: Color(0xFFF1E5CA),
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(10),
                borderSide: BorderSide.none),
          ),
          validator: (value) {
            final text = value?.trim() ?? '';
            if (text.isEmpty) return '$label is required';
            if (label == "Email ID" && !isValidEmail(text)) {
              return 'Enter a valid email address';
            }
            if (label == "Phone Number" && normalizePhone(text) == null) {
              return 'Enter a valid 10-digit mobile number';
            }
            return null;
          },
        ),
      ],
    );
  }

  Widget _buildPasswordField() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text("Password",
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.w500)),
        SizedBox(height: 8),
        TextFormField(
          controller: _passwordController,
          obscureText: _obscurePassword,
          decoration: InputDecoration(
            hintText: "Enter your password",
            hintStyle: TextStyle(color: Colors.black38),
            filled: true,
            fillColor: Color(0xFFF1E5CA),
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(10),
                borderSide: BorderSide.none),
            suffixIcon: IconButton(
              icon: Icon(
                  _obscurePassword ? Icons.visibility_off : Icons.visibility,
                  color: Colors.black54),
              onPressed: () {
                setState(() {
                  _obscurePassword = !_obscurePassword;
                });
              },
            ),
          ),
          validator: (value) {
            if (value?.isEmpty ?? true) return 'Password is required';
            if (value!.length < 6)
              return 'Password must be at least 6 characters';
            return null;
          },
        ),
      ],
    );
  }

  Widget _buildDateField(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text("Date of Birth",
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.w500)),
        SizedBox(height: 8),
        TextField(
          controller: _dateController,
          readOnly: true,
          onTap: () async {
            DateTime? pickedDate = await showDatePicker(
              context: context,
              initialDate: DateTime.now(),
              firstDate: DateTime(1900),
              lastDate: DateTime.now(),
            );
            if (pickedDate != null) {
              _dateController.text =
              "${pickedDate.day}/${pickedDate.month}/${pickedDate.year}";
            }
          },
          decoration: InputDecoration(
            hintText: "dd/mm/yyyy",
            filled: true,
            fillColor: Color(0xFFF1E5CA),
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(10),
                borderSide: BorderSide.none),
          ),
        ),
      ],
    );
  }


  Widget _buildGenderDropdown() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text("Gender", style: TextStyle(fontSize: 16, fontWeight: FontWeight.w500)),
        SizedBox(height: 8),
        Container(
          height: 56,
          decoration: BoxDecoration(
            color: Color(0xFFF1E5CA),
            borderRadius: BorderRadius.circular(10),
          ),
          padding: EdgeInsets.symmetric(horizontal: 16),
          child: DropdownButtonHideUnderline(
            child: DropdownButton<String>(
              value: _selectedGender,
              hint: Text("Select Gender"),
              isExpanded: true,
              items: ["Male", "Female", "Other"]
                  .map((gender) => DropdownMenuItem<String>(value: gender, child: Text(gender)))
                  .toList(),
              onChanged: (value) {
                setState(() {
                  _selectedGender = value;
                });
              },
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildRegisterButton() {
    return SizedBox(
      width: double.infinity,
      height: 50,
      child: ElevatedButton(
        style: ElevatedButton.styleFrom(
          backgroundColor: Color(0xFF578E7E),
          foregroundColor: Colors.white,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        ),
        onPressed: _register,
        child: Text("Register", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
      ),
    );
  }

  Widget _buildLoginOption() {
    return Column(
      children: [
        Text("Already have an account?", style: TextStyle(color: Colors.black54)),
        SizedBox(height: 4),
        TextButton(
          onPressed: () {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (context) => LoginScreen()),
            );
          },
          child: Text(
            "Login",
            style: TextStyle(
              color: Color(0xFF578E7E),
              fontWeight: FontWeight.bold,
              decoration: TextDecoration.underline,
              decorationColor: Color(0xFF578E7E),
            ),
          ),
        ),
      ],
    );
  }
}