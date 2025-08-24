import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_easyloading/flutter_easyloading.dart';
import 'package:uiassignment/Appcolours.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:uiassignment/Welcomepage.dart';

class Signup extends StatefulWidget {
  const Signup({super.key});
  @override
  State<Signup> createState() => _SignupState();
}

class _SignupState extends State<Signup> {
  bool isPasswordVisible =
      false; 
  final txt = FocusNode();

  void togglePasswordVisibility() {
    setState(() {
      isPasswordVisible = !isPasswordVisible;
    });
  }
  Future<void> _signup(
    String Fullname,
    String username,
    String email,
    String password,) async {
      try{
        EasyLoading.show(status: 'Creating account...');
        await Future.delayed(Duration(seconds: 2));
        UserCredential userCredential=await FirebaseAuth.instance.createUserWithEmailAndPassword(email: email, password: password);
        String userid=userCredential.user!.uid;
        await FirebaseFirestore.instance.collection('users').doc(userid).set({
          'fullname': Fullname,
          'username': username,
          'email': email,
          'createdAt': DateTime.now()
        });
        EasyLoading.showSuccess('Account created successfully!');
        Navigator.pop(context, MaterialPageRoute(builder: (context)=>WelcomePage()));
      }
      catch(e){
        EasyLoading.showError('Failed to create account'+e.toString());
      }
    
  }
  TextEditingController fullnameController = TextEditingController();
  TextEditingController usernameController = TextEditingController();
  TextEditingController emailController = TextEditingController();
  TextEditingController passwordController = TextEditingController();
  TextEditingController confirmPasswordController = TextEditingController();
  final _keyform=GlobalKey<FormState>();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bgColors,
      body: Form(
        key: _keyform,
        child:SafeArea(
        
        child: SingleChildScrollView(
          child: Padding(
            padding: EdgeInsets.zero,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
               // SizedBox(height: 40),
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

             SizedBox(height: 5),

                Text(
                  'Signup to your account',
                  style: TextStyle(color: AppColors.textColor, fontSize: 16),
                  textAlign: TextAlign.center,
                ),

                SizedBox(height: 20),
                
                  Container(
                  
                  padding: EdgeInsets.only(left: 20, right: 20),
                  height: 50, // Fixed height
                  child: TextFormField(
                    controller: fullnameController,
                    validator: (value) {
                      if (value!.isEmpty) {
                        return 'Please enter your full name';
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
                        borderSide: BorderSide(color: Colors.white, width: 1.5),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(30),
                        borderSide: BorderSide(color: Colors.white, width: 2),
                      ),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(30),
                        borderSide: BorderSide(color: Colors.white, width: 1.5),
                      ),
                      labelText:
                          'Full name ', 
                      labelStyle: TextStyle(
                        color: AppColors.textColor,
                        fontSize: 14,
                      ),
                      prefixIcon: Icon(
                        Icons.person,
                        color: AppColors.textColor,
                      ), 
                    ),
                  ),
                ),
                SizedBox(height: 15),
                Container(
                  padding: EdgeInsets.only(left: 20, right: 20),
                  height: 50, // Fixed height
                  child: TextFormField(
                    controller: usernameController,
                    validator: (value) {
                      if (value!.isEmpty) {
                        return 'Please enter your username';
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
                        borderSide: BorderSide(color: Colors.white, width: 1.5),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(30),
                        borderSide: BorderSide(color: Colors.white, width: 2),
                      ),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(30),
                        borderSide: BorderSide(color: Colors.white, width: 1.5),
                      ),
                      labelText:
                          'UserName', 
                      labelStyle: TextStyle(
                        color: AppColors.textColor,
                        fontSize: 14,
                      ),
                      prefixIcon: Icon(
                        Icons.person,
                        color: AppColors.textColor,
                      ), 
                    ),
                  ),
                ),
                  SizedBox(height: 15),

                Container(
                  padding: EdgeInsets.only(left: 20, right: 20),
                  height: 50, // Fixed height
                  child: TextFormField(
                    controller: emailController,
                    validator: (value){
                      if(value == null || value.isEmpty) {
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
                        borderSide: BorderSide(color: Colors.white, width: 1.5),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(30),
                        borderSide: BorderSide(color: Colors.white, width: 2),
                      ),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(30),
                        borderSide: BorderSide(color: Colors.white, width: 1.5),
                      ),
                      labelText:
                          'email ', 
                      labelStyle: TextStyle(
                        color: AppColors.textColor,
                        fontSize: 14,
                      ),
                      prefixIcon: Icon(
                        Icons.email,
                        color: AppColors.textColor,
                      ), 
                    ),
                  ),
                ),
                SizedBox(height: 15),

                Container(
                  padding: EdgeInsets.only(left: 20, right: 20),

                  height: 50, // Fixed height
                  child: TextFormField(
                    controller: passwordController,
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'Please enter your password';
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
                        borderSide: BorderSide(color: Colors.white, width: 1.5),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(30),
                        borderSide: BorderSide(color: Colors.white, width: 2),
                      ),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(30),
                        borderSide: BorderSide(color: Colors.white, width: 1.5),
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
                SizedBox(height: 15),
                      Container(
                  padding: EdgeInsets.only(left: 20, right: 20),

                  height: 50, // Fixed height
                  child: TextFormField(
                    controller: confirmPasswordController,
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'Please confirm your password';
                      }
                      if (value != passwordController.text) {
                        return 'Passwords do not match';
                      }
                      if(value.length < 6) {
                        return 'Password must be at least 6 characters long';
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
                        borderSide: BorderSide(color: Colors.white, width: 1.5),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(30),
                        borderSide: BorderSide(color: Colors.white, width: 2),
                      ),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(30),
                        borderSide: BorderSide(color: Colors.white, width: 1.5),
                      ),
                      labelText: 'Confirm Password',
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
                        if(_keyform.currentState!.validate()){
                          _signup(
                            fullnameController.text,
                            usernameController.text,
                            emailController.text,
                            passwordController.text,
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
                        'Create Account',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w600,
                          color: Color(0xFF13B58C),
                        ),
                      ),
                    ),
                  ),
                ),
                SizedBox(height: 10),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                     Text('Have an account already?',style: TextStyle(color: AppColors.textColor,fontSize: 16),),
                     TextButton(
                      onPressed: (){
                        Navigator.push(context,MaterialPageRoute(builder: (context)=>WelcomePage()));
                      }, 
                     child: Text('Sign in ',style: TextStyle(color: AppColors.textColor,fontSize: 16),))
                    ],
                  )
            

              
               
              ],
            ),
          ),
        ),
      ),
      )
    );
  }
}
