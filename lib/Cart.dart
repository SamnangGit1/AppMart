import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:projectemart/MainScreen.dart';
class Cart extends StatelessWidget {
  const Cart({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('My Cart'),
        leading: IconButton(
          icon: Icon(Icons.arrow_back),
          onPressed: () {
            Navigator.pop(context, MaterialPageRoute(builder: (context) => Mainscreen(username: FirebaseAuth.instance.currentUser?.displayName ?? 'User', profile: FirebaseAuth.instance.currentUser?.photoURL ?? '')));
          },
        ),
      ),
      body: Center(
        child: Text('Your cart items will appear here'),
      ),
    );
  }
}
