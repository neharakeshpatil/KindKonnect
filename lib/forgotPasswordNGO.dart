import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'loginNGO.dart'; // Ensure this file exists
import 'ngoDetails.dart';
import 'package:fluttertoast/fluttertoast.dart';

void main() {
  runApp(MaterialApp(debugShowCheckedModeBanner: false, home: ForgotPasswordScreen2()));
}

class ForgotPasswordScreen2 extends StatefulWidget {
  @override
  _ForgotPasswordScreenState2 createState() => _ForgotPasswordScreenState2();
}

class _ForgotPasswordScreenState2 extends State<ForgotPasswordScreen2> {
  final TextEditingController _emailController = TextEditingController();
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();

  /// Function to send password reset link
  Future<void> _resetPassword() async {
    if (_formKey.currentState!.validate()) {
      try {
        await FirebaseAuth.instance.sendPasswordResetEmail(email: _emailController.text);
        Fluttertoast.showToast(
          msg: "Reset link sent! Check your email.",
          toastLength: Toast.LENGTH_LONG,
          gravity: ToastGravity.BOTTOM,
          backgroundColor: Colors.green,
          textColor: Colors.white,
        );

        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (context) => LoginScreen1()), // Navigate back to NGO login screen
        );
      } catch (e) {
        Fluttertoast.showToast(
          msg: "Error: ${e.toString()}",
          toastLength: Toast.LENGTH_LONG,
          gravity: ToastGravity.BOTTOM,
          backgroundColor: Colors.red,
          textColor: Colors.white,
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Color(0xFFFDF6E4),
      body: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 32),
        child: Column(
          children: [
            SizedBox(height: 40),
            _buildLogoWithText(),
            Spacer(),
            _buildEmailField(),
            SizedBox(height: 20),
            _buildResetButton(),
            Spacer(),
            _buildSignupOption(),
            SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  Widget _buildLogoWithText() {
    return Align(
      alignment: Alignment.topLeft,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Image.asset('assets/logo1.png'),
          SizedBox(width: 8),
          Text("KindKonnect", style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }

  Widget _buildEmailField() {
    return Form(
      key: _formKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text("Email", style: TextStyle(fontSize: 16, fontWeight: FontWeight.w500)),
          SizedBox(height: 8),
          TextFormField(
            controller: _emailController,
            keyboardType: TextInputType.emailAddress,
            decoration: InputDecoration(
              hintText: "Enter your registered NGO email",
              hintStyle: TextStyle(color: Colors.black38),
              filled: true,
              fillColor: Color(0xFFF1E5CA),
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: BorderSide.none),
            ),
            validator: (value) {
              if (value == null || value.isEmpty) return "Email is required";
              if (!RegExp(r'^[^@]+@[^@]+\.[^@]+').hasMatch(value)) return "Enter a valid email";
              return null;
            },
          ),
        ],
      ),
    );
  }

  Widget _buildResetButton() {
    return SizedBox(
      width: double.infinity,
      height: 50,
      child: ElevatedButton(
        style: ElevatedButton.styleFrom(
          backgroundColor: Color(0xFF578E7E),
          foregroundColor: Colors.white,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        ),
        onPressed: _resetPassword,
        child: Text("Send Reset Link", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Color(0xFFF1E5CA))),
      ),
    );
  }

  Widget _buildSignupOption() {
    return Column(
      children: [
        Text("Don't have an account?", style: TextStyle(color: Colors.black54)),
        SizedBox(height: 4),
        TextButton(
          onPressed: () {
            Navigator.push(context, MaterialPageRoute(builder: (context) => NGORegisterScreen())); // Navigate to NGO registration
          },
          child: Text(
            "Create one",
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
