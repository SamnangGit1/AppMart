// import 'package:firebase_auth/firebase_auth.dart';
// import 'package:flutter/material.dart';
// import 'package:flutter_easyloading/flutter_easyloading.dart';
// import 'package:uiassignment/Appcolours.dart';
// import 'package:google_fonts/google_fonts.dart';
// import 'package:uiassignment/MainScreen.dart';
// //import 'package:uiassignment/Welcomepage.dart';

// class Verifyotp extends StatefulWidget {
//   final User? user;
//   const Verifyotp(this.user, {super.key});
//   @override
//   State<Verifyotp> createState() => _VerifyotpState();
// }

// class _VerifyotpState extends State<Verifyotp> {
//   bool isVerifyField = false;
//   Future<void> checkemailVerify() async {
//     await widget.user?.reload();
//     setState(() {
//       isVerifyField = widget.user?.emailVerified ?? false;
//     });
//     if (isVerifyField) {
//       EasyLoading.showSuccess('Email Verified');
//       Navigator.of(
//         context,
//       ).push(MaterialPageRoute(builder: (context) => Mainscreen()));
//     }
//   }

//   final List<TextEditingController> _controllers = List.generate(
//     6,
//     (_) => TextEditingController(),
//   );

//   final List<FocusNode> _focusNodes = List.generate(6, (_) => FocusNode());
//   @override
//   void dispose() {
//     for (var c in _controllers) {
//       c.dispose();
//     }
//     for (var f in _focusNodes) {
//       f.dispose();
//     }
//     super.dispose();
//   }

//   void _onChanged(String value, int index) {
//     if (value.length == 1 && index < 5) {
//       _focusNodes[index + 1].requestFocus();
//     } else if (value.isEmpty && index > 0) {
//       _focusNodes[index - 1].requestFocus();
//     }
//   }

//   Widget build(BuildContext context) {
//     return Scaffold(
//       backgroundColor: AppColors.bgColors,
//       body: SafeArea(
//         child: SingleChildScrollView(
//           child: Padding(
//             padding: EdgeInsets.zero,
//             child: Column(
//               mainAxisAlignment: MainAxisAlignment.center,
//               children: [
//                 SizedBox(height: 40),
//                 // Logo
//                 Image(
//                   image: AssetImage('assets/images/logo.png'),
//                   fit: BoxFit.cover,
//                   width: 150,
//                   height: 150,
//                 ),

//                 //SizedBox(height: 20),

//                 // Welcome Text
//                 RichText(
//                   textAlign: TextAlign.center,
//                   text: TextSpan(
//                     style: GoogleFonts.dynaPuff(
//                       fontSize: 24, // Slightly reduced
//                       color: AppColors.textColor,
//                     ),
//                     children: [TextSpan(text: 'Email Verification')],
//                   ),
//                 ),

//                 SizedBox(height: 5),

//                 Text(
//                   'Enter the OTP sent to your email',
//                   style: TextStyle(color: AppColors.textColor, fontSize: 16),
//                   textAlign: TextAlign.center,
//                 ),

//                 SizedBox(height: 20),
//                 Center(
//                   child: Row(
//                     mainAxisAlignment: MainAxisAlignment.center,
//                     children: List.generate(6, (index) {
//                       return Container(
//                         width: 50,
//                         margin: const EdgeInsets.symmetric(
//                           horizontal: 6,
//                           vertical: 12,
//                         ),
//                         child: TextField(
//                           controller: _controllers[index],
//                           focusNode: _focusNodes[index],
//                           keyboardType: TextInputType.number,
//                           maxLength: 1,
//                           textAlign: TextAlign.center,
//                           style: TextStyle(
//                             fontSize: 24,
//                             color: AppColors.textColor,
//                           ),
//                           decoration: InputDecoration(
//                             counterText: '',
//                             border: OutlineInputBorder(
//                               borderRadius: BorderRadius.circular(12),
//                             ),
//                             enabledBorder: OutlineInputBorder(
//                               borderRadius: BorderRadius.circular(12),

//                               borderSide: BorderSide(
//                                 color: Colors.white,
//                                 width: 1.5,
//                               ),
//                             ),
//                             focusedBorder: OutlineInputBorder(
//                               borderRadius: BorderRadius.circular(12),

//                               borderSide: BorderSide(
//                                 color: Colors.white,
//                                 width: 2,
//                               ),
//                             ),
//                           ),
//                           onChanged: (value) => _onChanged(value, index),
//                         ),
//                       );
//                     }),
//                   ),
//                 ),
//                 SizedBox(height: 30),
//                 Column(
//                   mainAxisAlignment: MainAxisAlignment.center,
//                   children: [
//                     Text(
//                       'Didn’t you received any code? ',
//                       style: TextStyle(
//                         color: AppColors.textColor,
//                         fontSize: 18,
//                       ),
//                     ),
//                     TextButton(
//                       onPressed: () async{
//                         EasyLoading.show(status: 'Sending...');
//                         await Future.delayed(Duration(seconds: 2));
//                         await widget.user?.sendEmailVerification();
//                         EasyLoading.showSuccess('OTP Resent');
//                       },
//                       child: Text(
//                         'Resend OTP',
//                         style: TextStyle(
//                           color: AppColors.textColor,
//                           fontSize: 18,
//                         ),
//                       ),
//                     ),
//                   ],
//                 ),

//                 SizedBox(height: 30),
//                 Container(
//                   padding: EdgeInsets.only(left: 20, right: 20),
//                   child: SizedBox(
//                     width: double.infinity,
//                     height: 50,
//                     child: ElevatedButton(
//                       onPressed: () {
//                         checkemailVerify();
//                       },
//                       style: ElevatedButton.styleFrom(
//                         backgroundColor: Colors.white,
//                         foregroundColor: Color(0xFF13B58C),
//                         elevation: 0,
//                         shape: RoundedRectangleBorder(
//                           borderRadius: BorderRadius.circular(30),
//                         ),
//                       ),
//                       child: Text(
//                         'Verify',
//                         style: TextStyle(
//                           fontSize: 18,
//                           fontWeight: FontWeight.w600,
//                           color: Color(0xFF13B58C),
//                         ),
//                       ),
//                     ),
//                   ),
//                 ),
//               ],
//             ),
//           ),
//         ),
//       ),
//     );
//   }
// }
