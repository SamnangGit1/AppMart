import 'package:flutter/material.dart';
import 'package:projectemart/Appcolours.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:projectemart/Welcomepage.dart';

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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bgColors,
      body: SafeArea(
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
                  child: TextField(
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
                          'First Name', 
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
                  child: TextField(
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
                          'Last Name', 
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
                  child: TextField(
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
                          'Username / Mobile Number', 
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
                  child: TextField(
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
                  child: TextField(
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
                      onPressed: () {},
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
    );
  }
}
