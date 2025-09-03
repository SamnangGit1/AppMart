import 'package:cloud_firestore/cloud_firestore.dart';
//import 'package:firebase_auth/firebase_auth.dart';
//import 'package:flutter/foundation.dart';

// Updated CartItem model
class CartItem {
  final String id;
  final String itemId; // Add this to track the original item
  final String itemName;
  final String image;
  final double price;
  int quantity;

  CartItem({
    required this.id,
    required this.itemId,
    required this.itemName,
    required this.image,
    required this.price,
    this.quantity = 1,
  });

  Map<String, dynamic> toMap() {
    return {
      'itemId': itemId,
      'ItemName': itemName,
      'Image': image,
      'Price': price,
      'QTY': quantity,
      'createdAt': FieldValue.serverTimestamp(),
      'updatedAt': FieldValue.serverTimestamp(),
    };
  }

  factory CartItem.fromMap(Map<String, dynamic> map, String id) {
    return CartItem(
      id: id,
      itemId: map['itemId'] ?? '',
      itemName: map['ItemName'] ?? '',
      image: map['Image'] ?? '',
      price: (map['Price'] ?? 0).toDouble(),
      quantity: map['QTY'] ?? 1,
    );
  }

  double get totalPrice => price * quantity;
}