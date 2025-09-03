import 'package:flutter/material.dart';
import 'package:lottie/lottie.dart';

class SuccessPage extends StatelessWidget {
  const SuccessPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      
      body: Center(
        child: Container(
          padding: EdgeInsets.zero,
          
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Lottie.asset('assets/images/Success.json '),
              SizedBox(height: 20),
              Container(
                padding: EdgeInsets.zero,
                width: 200,
                height: 50,
                child: ElevatedButton(onPressed: () {}, 
              style: ElevatedButton.styleFrom(
                backgroundColor: Color(0xFF2F4F4F),
                padding: EdgeInsets.symmetric(horizontal: 30, vertical: 12),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                  
                ),
                elevation: 3,
              ),
              child: Text('View Order',style: TextStyle(color: Colors.white),)),
              ),
               SizedBox(height: 20),
              Container(
                padding: EdgeInsets.zero,
                width: 200,
                height: 50,
                child: ElevatedButton(onPressed: () {}, 
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.white,
                padding: EdgeInsets.symmetric(horizontal: 30, vertical: 12),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                  
                ),
                elevation: 3,
              ),
              child: Text('View Invoice',style: TextStyle(color: Color(0xFF2F4F4F)),),
              ),
              )

              
            ],

          ),
        ),
        
      ),
    );
  }
}