import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:fluttertoast/fluttertoast.dart';

class PasswordPage extends StatefulWidget {
  const PasswordPage({super.key});

  @override
  State<PasswordPage> createState() => _PasswordPageState();
}

class _PasswordPageState extends State<PasswordPage> {
  TextEditingController newpassEditingController = TextEditingController();
  TextEditingController oldpassEditingController = TextEditingController();
  TextEditingController confirmpassEditingController = TextEditingController();
  bool _isHidden = true;
  bool _isLoading = false;
  final _auth = FirebaseAuth.instance;

  @override
  void dispose() {
    newpassEditingController.dispose();
    oldpassEditingController.dispose();
    confirmpassEditingController.dispose();
    super.dispose();
  }

  Future<void> _changePassword() async {
    final oldPassword = oldpassEditingController.text.trim();
    final newPassword = newpassEditingController.text.trim();
    final confirmPassword = confirmpassEditingController.text.trim();

    // Validation
    if (oldPassword.isEmpty) {
      Fluttertoast.showToast(msg: 'Please enter your old password');
      return;
    }

    if (newPassword.isEmpty) {
      Fluttertoast.showToast(msg: 'Please enter a new password');
      return;
    }

    if (newPassword.length < 6) {
      Fluttertoast.showToast(msg: 'Password must be at least 6 characters');
      return;
    }

    if (newPassword != confirmPassword) {
      Fluttertoast.showToast(msg: 'New passwords do not match');
      return;
    }

    if (oldPassword == newPassword) {
      Fluttertoast.showToast(msg: 'New password must be different from old password');
      return;
    }

    setState(() {
      _isLoading = true;
    });

    try {
      final user = _auth.currentUser;
      if (user == null) {
        Fluttertoast.showToast(msg: 'User not logged in');
        setState(() {
          _isLoading = false;
        });
        return;
      }

      // Re-authenticate user with old password
      final credential = EmailAuthProvider.credential(
        email: user.email!,
        password: oldPassword,
      );

      await user.reauthenticateWithCredential(credential);

      // Update password
      await user.updatePassword(newPassword);

      // Clear the fields
      oldpassEditingController.clear();
      newpassEditingController.clear();
      confirmpassEditingController.clear();

      Fluttertoast.showToast(msg: 'Password changed successfully');

      // Navigate back after successful password change
      Navigator.of(context).pop();
    } on FirebaseAuthException catch (e) {
      if (e.code == 'wrong-password') {
        Fluttertoast.showToast(msg: 'Old password is incorrect');
      } else if (e.code == 'weak-password') {
        Fluttertoast.showToast(msg: 'New password is too weak');
      } else {
        Fluttertoast.showToast(msg: 'Error: ${e.message}');
      }
    } catch (e) {
      Fluttertoast.showToast(msg: 'An error occurred: $e');
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    void _togglePasswordView() {
      setState(() {
        _isHidden = !_isHidden;
      });
    }

    var h, w;
    h = MediaQuery.of(context).size.height;
    w = MediaQuery.of(context).size.width;

    final oldpass = Padding(
      padding: EdgeInsets.fromLTRB(w / 15, w / 80, w / 15, h / 40),
      child: TextFormField(
        obscureText: _isHidden,
        controller: oldpassEditingController,
        decoration: InputDecoration(
          suffixIcon: IconButton(
            icon: Icon(
              _isHidden ? Icons.visibility : Icons.visibility_off,
            ),
            onPressed: () {
              setState(() {
                _isHidden = !_isHidden; //show or hide password
              });
            },
          ),
          contentPadding: EdgeInsets.fromLTRB(w / 20, w / 30, w / 20, w / 30),
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
        ),
        onSaved: (String? value) {},
      ),
    );
    final newpass = Padding(
      padding: EdgeInsets.fromLTRB(w / 15, w / 80, w / 15, h / 40),
      child: TextFormField(
        obscureText: _isHidden,
        controller: newpassEditingController,
        decoration: InputDecoration(
          suffixIcon: IconButton(
            icon: Icon(
              _isHidden ? Icons.visibility : Icons.visibility_off,
            ),
            onPressed: () {
              setState(() {
                _isHidden = !_isHidden; //show or hide password
              });
            },
          ),
          contentPadding: EdgeInsets.fromLTRB(w / 20, w / 30, w / 20, w / 30),
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
        ),
        onSaved: (String? value) {},
        validator: (String? value) {
          return (value != null && value.contains('@'))
              ? 'Do not use the @ char.'
              : null;
        },
      ),
    );
    final confirmpass = Padding(
      padding: EdgeInsets.fromLTRB(w / 15, w / 80, w / 15, h / 40),
      child: TextFormField(
        obscureText: _isHidden,
        controller: confirmpassEditingController,
        decoration: InputDecoration(
          suffixIcon: IconButton(
            icon: Icon(
              _isHidden ? Icons.visibility : Icons.visibility_off,
            ),
            onPressed: () {
              setState(() {
                _isHidden = !_isHidden; //show or hide password
              });
            },
          ),
          contentPadding: EdgeInsets.fromLTRB(w / 20, w / 30, w / 20, w / 30),
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
        ),
        onSaved: (String? value) {},
      ),
    );

    final saveButton = Material(
      elevation: 10,
      borderRadius: BorderRadius.circular(30),
      color: Color(0xFF7FB77E),
      child: MaterialButton(
          onPressed: _isLoading ? null : () => _changePassword(),
          child: _isLoading
              ? SizedBox(
                  height: 20,
                  width: 20,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    valueColor:
                        AlwaysStoppedAnimation<Color>(Colors.white),
                  ),
                )
              : Text(
                  "Save",
                  textAlign: TextAlign.center,
                  style: TextStyle(
                      fontSize: 20,
                      color: Colors.white,
                      fontWeight: FontWeight.w600),
                )),
    );
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        centerTitle: true,
        title: Text('Password',
            style: GoogleFonts.montserrat(
                fontSize: w / 17,
                color: Colors.black,
                fontWeight: FontWeight.w700)),
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          onPressed: () {
            Navigator.of(context).pop();
          },
          icon: FaIcon(FontAwesomeIcons.angleLeft),
          color: Colors.black,
        ),
      ),
      body: SingleChildScrollView(
        child: Column(children: <Widget>[
          SizedBox(height: h / 20),
          Row(
            mainAxisAlignment: MainAxisAlignment.start,
            children: [
              Padding(
                padding: EdgeInsets.fromLTRB(h / 30, 0, 0, 0),
                child: Text(
                  'Old Password',
                  style:
                      GoogleFonts.lato(fontSize: h / 42, color: Colors.black),
                ),
              ),
            ],
          ),
          oldpass,
          SizedBox(height: h / 20),
          Row(
            mainAxisAlignment: MainAxisAlignment.start,
            children: [
              Padding(
                padding: EdgeInsets.fromLTRB(h / 30, 0, 0, 0),
                child: Text(
                  'New Password',
                  style:
                      GoogleFonts.lato(fontSize: h / 42, color: Colors.black),
                ),
              ),
            ],
          ),
          newpass,
          SizedBox(height: h / 20),
          Row(
            mainAxisAlignment: MainAxisAlignment.start,
            children: [
              Padding(
                padding: EdgeInsets.fromLTRB(h / 30, 0, 0, 0),
                child: Text(
                  'Confirm New Password',
                  style:
                      GoogleFonts.lato(fontSize: h / 42, color: Colors.black),
                ),
              ),
            ],
          ),
          confirmpass,
          SizedBox(height: h / 40),
          saveButton
        ]),
      ),
    );
  }
}
