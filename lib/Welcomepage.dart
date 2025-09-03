import 'package:flutter/material.dart';
import 'package:flutter_easyloading/flutter_easyloading.dart';

import 'package:projectemart/Appcolours.dart';
import 'package:google_fonts/google_fonts.dart';
// import 'package:uiassignment/MainScreen.dart';
// import 'package:uiassignment/SignUp.dart';
//import 'package:uiassignment/Verifyotp.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:projectemart/MainScreen.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class WelcomePage extends StatefulWidget {
  const WelcomePage({super.key});
  @override
  State<WelcomePage> createState() => _WelcomePageState();
}

class _WelcomePageState extends State<WelcomePage> {
  bool isPasswordVisible =
      false; // Fixed: Should start as false (password hidden)
  final txt = FocusNode();

  void togglePasswordVisibility() {
    setState(() {
      isPasswordVisible = !isPasswordVisible;
    });
  }

  final FirebaseAuth _auth = FirebaseAuth.instance;
  Future<void> LoginUser(
    String email,
    String password,
    BuildContext context,
  ) async {
    try {
      UserCredential userCredential = await _auth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );
      User? user = userCredential.user;
      if (user != null) {
        await user.reload();
        user = _auth.currentUser;
        // if (!(user!.emailVerified)) {
        //   EasyLoading.showError('Please verify your email before logging in.');
        //   return;
        // }

        final sp = await SharedPreferences.getInstance();
        DocumentSnapshot userDoc = await FirebaseFirestore.instance
            .collection('users')
            .doc(user!.uid)
            .get();
        Map<String, dynamic> userData = userDoc.data() as Map<String, dynamic>;
        sp.setString('userId', user.uid);
        sp.setString('username', userData['username']);
        sp.setString('profile', userData['profile']);
        sp.setString('email', user.email!);
        if (!mounted) return;
        EasyLoading.showSuccess('Login Successful');
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => Mainscreen(
              username: userData['username'],
              profile: userData['profile'],
            ),
          ),
        );
      } else {
        EasyLoading.showError('User not found');
      }
    } catch (e) {
      EasyLoading.showError('Login Failed');
    }
  }

  final _keyform = GlobalKey<FormState>();
  TextEditingController _emailController = TextEditingController();
  TextEditingController _passwordController = TextEditingController();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bgColors,
      body: Form(
        key: _keyform,
        child: SafeArea(
          child: SingleChildScrollView(
            child: Padding(
              padding: EdgeInsets.zero,
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  SizedBox(height: 40),
                  // Logo
                  Image(
                    image: AssetImage('assets/images/logo.png'),
                    fit: BoxFit.cover,
                    width: 150,
                    height: 150,
                  ),

                  //SizedBox(height: 20),

                  // Welcome Text
                  RichText(
                    textAlign: TextAlign.center,
                    text: TextSpan(
                      style: GoogleFonts.dynaPuff(
                        fontSize: 24, // Slightly reduced
                        color: AppColors.textColor,
                      ),
                      children: [
                        TextSpan(text: 'Welcome to '),
                        TextSpan(
                          text: 'Angkrong Farm EMart',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            color: AppColors.textColor,
                          ),
                        ),
                      ],
                    ),
                  ),

                  SizedBox(height: 10),

                  Text(
                    'Login to your account',
                    style: TextStyle(color: AppColors.textColor, fontSize: 16),
                    textAlign: TextAlign.center,
                  ),

                  SizedBox(height: 30),

                  Container(
                    padding: EdgeInsets.only(left: 20, right: 20),
                    height: 50, // Fixed height
                    child: TextFormField(
                      controller: _emailController,
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'Please enter your email';
                        }
                        final emailRegex = RegExp(
                          r'^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$',
                        );
                        if (!emailRegex.hasMatch(value)) {
                          return 'Please enter a valid email';
                        }
                        return null;
                      },
                      style: TextStyle(color: Colors.white, fontSize: 16),
                      decoration: InputDecoration(
                        contentPadding: EdgeInsets.symmetric(
                          horizontal: 20,
                          vertical: 16,
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(30),
                          borderSide: BorderSide(
                            color: Colors.white,
                            width: 1.5,
                          ),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(30),
                          borderSide: BorderSide(color: Colors.white, width: 2),
                        ),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(30),
                          borderSide: BorderSide(
                            color: Colors.white,
                            width: 1.5,
                          ),
                        ),
                        labelText: 'Email', // Changed to match design
                        labelStyle: TextStyle(
                          color: AppColors.textColor,
                          fontSize: 14,
                        ),
                        // floatingLabelBehavior: FloatingLabelBehavior.never, // Keep label inside
                        prefixIcon: Icon(
                          Icons.person,
                          color: AppColors.textColor,
                        ), // Added prefix icon
                      ),
                    ),
                  ),
                  SizedBox(height: 20),
                  Container(
                    padding: EdgeInsets.only(left: 20, right: 20),

                    height: 50, // Fixed height
                    child: TextFormField(
                      controller: _passwordController,
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'Please enter your password';
                        }
                        if (value.length < 6) {
                          return 'Password must be at least 6 characters';
                        }
                        return null;
                      },
                      style: TextStyle(color: Colors.white, fontSize: 16),
                      obscureText: !isPasswordVisible, // Fixed logic
                      decoration: InputDecoration(
                        contentPadding: EdgeInsets.symmetric(
                          horizontal: 20,
                          vertical: 16,
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(30),
                          borderSide: BorderSide(
                            color: Colors.white,
                            width: 1.5,
                          ),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(30),
                          borderSide: BorderSide(color: Colors.white, width: 2),
                        ),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(30),
                          borderSide: BorderSide(
                            color: Colors.white,
                            width: 1.5,
                          ),
                        ),
                        labelText: 'Password',
                        labelStyle: TextStyle(
                          color: AppColors.textColor,
                          fontSize: 14,
                        ),
                        //floatingLabelBehavior: FloatingLabelBehavior.never,
                        prefixIcon: Icon(
                          Icons.lock,
                          color: AppColors.textColor,
                        ), // Added prefix icon
                        suffixIcon: GestureDetector(
                          onTap: togglePasswordVisibility,
                          child: Icon(
                            isPasswordVisible
                                ? Icons.visibility
                                : Icons.visibility_off,
                            color: AppColors.textColor,
                          ),
                        ),
                      ),
                    ),
                  ),

                  SizedBox(height: 30),
                  Container(
                    padding: EdgeInsets.only(left: 20, right: 20),
                    child: SizedBox(
                      width: double.infinity,
                      height: 50,
                      child: ElevatedButton(
                        onPressed: () {
                          if (_keyform.currentState!.validate()) {
                            String email = _emailController.text.trim();
                            String password = _passwordController.text.trim();
                            LoginUser(email, password, context);
                          } else {
                            EasyLoading.showError(
                              "Please fix the errors in red before submitting.",
                            );
                          }
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.white,
                          foregroundColor: Color(0xFF13B58C),
                          elevation: 0,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(30),
                          ),
                        ),
                        child: Text(
                          'Login',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w600,
                            color: Color(0xFF13B58C),
                          ),
                        ),
                      ),
                    ),
                  ),

                  // Login Button
                  // SizedBox(height: 20),
                  Container(
                    margin: const EdgeInsets.only(top: 20),
                    child: TextButton(
                      onPressed: () {},
                      child: Text(
                        'Forgot Password?',
                        style: TextStyle(
                          color: AppColors.textColor,
                          fontSize: 16,
                          //    decoration: TextDecoration.underline,
                        ),
                      ),
                    ),
                  ),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: <Widget>[
                      Text(
                        'Does not have an account? ',
                        style: TextStyle(
                          color: AppColors.textColor,
                          fontSize: 16,
                        ),
                      ),
                      SizedBox(width: 5),
                      TextButton(
                        onPressed: () {
                          // Navigator.push(
                          //   context,
                          //   MaterialPageRoute(builder: (context) => Signup()),
                          // );
                        },

                        child: Text(
                          'Sign Up',
                          style: TextStyle(
                            color: AppColors.textColor,
                            fontSize: 16,
                            //   decoration: TextDecoration.underline,
                          ),
                        ),
                      ),
                    ],
                  ),

                  //SizedBox(height: 40), // Bottom spacing
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
