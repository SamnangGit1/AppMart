import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter_easyloading/flutter_easyloading.dart';

class CheckoutService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // Process checkout
  Future<bool> processCheckout({
    required String userId,
    required List<Map<String, dynamic>> cartItems,
    required double totalAmount,
    required String invoiceNo,
  }) async {
    try {
      EasyLoading.show(status: 'Processing checkout...');

      // Generate a new Sale document ID
      String saleId = _firestore.collection('Sale').doc().id;
      
      // Create Sale document
      Map<String, dynamic> saleData = {
        'InvoiceNo': invoiceNo,
        'SaleDate': Timestamp.now(),
        'UserID': userId,
        'TotalAmount': totalAmount,
        'Status': 'completed',
      };

      // Save Sale document
      await _firestore.collection('Sale').doc(saleId).set(saleData);

      // Save each item to SaleDetail collection
      for (var item in cartItems) {
        String saleDetailId = _firestore.collection('SaleDetail').doc().id;
        
        Map<String, dynamic> saleDetailData = {
          'ItemID': item['itemId'],
          'Price': item['price'],
          'Quantity': item['quantity'],
          'SaleID': saleId,
          'CreatedAt': Timestamp.now(),
        };

        await _firestore.collection('SaleDetail').doc(saleDetailId).set(saleDetailData);
      }

      EasyLoading.dismiss();
      return true;
    } catch (e) {
      EasyLoading.dismiss();
      print('Error during checkout: $e');
      return false;
    }
  }
}

// Example usage in a checkout button
class CheckoutButton extends StatelessWidget {
  final String userId;
  final List<Map<String, dynamic>> cartItems;
  final double totalAmount;
  final String invoiceNo;

  const CheckoutButton({
    Key? key,
    required this.userId,
    required this.cartItems,
    required this.totalAmount,
    required this.invoiceNo,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return ElevatedButton(
      onPressed: () async {
        CheckoutService checkoutService = CheckoutService();
        
        bool isSuccess = await checkoutService.processCheckout(
          userId: userId,
          cartItems: cartItems,
          totalAmount: totalAmount,
          invoiceNo: invoiceNo,
        );

        if (isSuccess) {
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(builder: (context) => SuccessPage()),
          );
        } else {
          // Show error message or stay on current page
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Checkout failed. Please try again.')),
          );
        }
      },
      child: Text('Complete Checkout'),
    );
  }
}

// Success Page
class SuccessPage extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Order Successful'),
      ),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.check_circle, color: Colors.green, size: 100),
            SizedBox(height: 20),
            Text(
              'Order Placed Successfully!',
              style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
            ),
            SizedBox(height: 10),
            Text('Your order has been processed successfully.'),
            SizedBox(height: 30),
            ElevatedButton(
              onPressed: () {
                Navigator.popUntil(context, (route) => route.isFirst);
              },
              child: Text('Continue Shopping'),
            ),
          ],
        ),
      ),
    );
  }
}

// Example cart item structure (should match your actual cart structure)
/*
List<Map<String, dynamic>> cartItems = [
  {
    'itemId': 'jFYFOY1hgjdEjm4e2Yov',
    'price': 0.7,
    'quantity': 1,
    'name': 'Product Name',
  },
  // ... more items
];
*/

// Generate invoice number function (you can customize this)
String generateInvoiceNo() {
  DateTime now = DateTime.now();
  return '#${now.year}${now.month.toString().padLeft(2, '0')}${now.day.toString().padLeft(2, '0')}${now.hour.toString().padLeft(2, '0')}${now.minute.toString().padLeft(2, '0')}';
}