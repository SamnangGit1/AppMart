import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:projectemart/model/cart_model.dart';

class CartService extends ChangeNotifier {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  List<CartItem> _cartItems = [];
  bool _isLoading = false;

  List<CartItem> get cartItems => _cartItems;
  bool get isLoading => _isLoading;

  int get totalItems => _cartItems.fold(0, (sum, item) => sum + item.quantity);
  double get subtotal =>
      _cartItems.fold(0, (sum, item) => sum + item.totalPrice);

  // REMOVE tax and total getters
  // double get tax => subtotal * 0.1;
  // double get total => subtotal + tax;

  double get total => subtotal;

  String? get _userId => _auth.currentUser?.uid;

  // Load cart from Firestore
  Future<void> loadCart() async {
    if (_userId == null) {
      print('User not authenticated');
      return;
    }

    _isLoading = true;
    notifyListeners();

    try {
      final snapshot = await _firestore
          .collection('users')
          .doc(_userId)
          .collection('Cart')
          .get();

      _cartItems = snapshot.docs.map((doc) {
        final data = doc.data();
        return CartItem(
          id: doc.id,
          itemId:
              data['itemId'] ?? '', 
          itemName: data['ItemName'] ?? '',
          image: data['Image'] ?? '',
          price: (data['Price'] ?? 0).toDouble(),
          quantity: (data['QTY'] ?? 1) as int,
        );
      }).toList();

     // print('Loaded ${_cartItems.length} items from cart');
    } catch (e) {
      print('Error loading cart: $e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Add item to cart
  Future<bool> addToCart({
    required String itemId,
    required String itemName,
    required String image,
    required double price,
    int quantity = 1,
  }) async {
    if (_userId == null) {
      print('User not authenticated');
      return false;
    }

    if (itemId.isEmpty || itemName.isEmpty) {
      print('Invalid item data');
      return false;
    }

    try {
      // Check if item already exists in cart
      final existingItemIndex = _cartItems.indexWhere(
        (item) => item.itemId == itemId,
      );

      if (existingItemIndex != -1) {
        // Update quantity if item exists
        await updateQuantity(
          existingItemIndex,
          _cartItems[existingItemIndex].quantity + quantity,
        );
        print('Updated existing item quantity');
        return true;
      }

      // Create new cart item
      final cartData = {
        'itemId': itemId,
        'ItemName': itemName,
        'Image': image,
        'Price': price,
        'QTY': quantity,
        'createdAt': FieldValue.serverTimestamp(),
        'updatedAt': FieldValue.serverTimestamp(),
      };

      final docRef = await _firestore
          .collection('users')
          .doc(_userId)
          .collection('Cart')
          .add(cartData);

      final newCartItem = CartItem(
        id: docRef.id,
        itemId: itemId,
        itemName: itemName,
        image: image,
        price: price,
        quantity: quantity,
      );

      _cartItems.insert(0, newCartItem); // Add to beginning of list
      notifyListeners();

      print('Added new item to cart: $itemName');
      return true;
    } catch (e) {
      print('Error adding to cart: $e');
      return false;
    }
  }

  // Update item quantity
  Future<void> updateQuantity(int index, int newQuantity) async {
    if (_userId == null || index >= _cartItems.length || index < 0) return;

    try {
      if (newQuantity <= 0) {
        await removeFromCart(index);
        return;
      }

      final item = _cartItems[index];
      item.quantity = newQuantity;

      await _firestore
          .collection('users')
          .doc(_userId)
          .collection('Cart')
          .doc(item.id)
          .update({
            'QTY': newQuantity,
            'updatedAt': FieldValue.serverTimestamp(),
          });

      notifyListeners();
      print('Updated quantity for ${item.itemName} to $newQuantity');
    } catch (e) {
      print('Error updating quantity: $e');
    }
  }

  // Remove item from cart
  Future<void> removeFromCart(int index) async {
    if (_userId == null || index >= _cartItems.length || index < 0) return;

    try {
      final item = _cartItems[index];

      await _firestore
          .collection('users')
          .doc(_userId)
          .collection('Cart')
          .doc(item.id)
          .delete();

      _cartItems.removeAt(index);
      notifyListeners();

      print('Removed ${item.itemName} from cart');
    } catch (e) {
      print('Error removing from cart: $e');
    }
  }

  // Clear all items from cart
  Future<void> clearCart() async {
    if (_userId == null) return;

    try {
      final batch = _firestore.batch();
      final cartRef = _firestore
          .collection('users')
          .doc(_userId)
          .collection('Cart');

      final snapshot = await cartRef.get();
      for (final doc in snapshot.docs) {
        batch.delete(doc.reference);
      }

      await batch.commit();
      _cartItems.clear();
      notifyListeners();

      print('Cart cleared');
    } catch (e) {
      print('Error clearing cart: $e');
    }
  }

  // Get cart item count for a specific item
  int getItemQuantity(String itemId) {
    final item = _cartItems.firstWhere(
      (item) => item.itemId == itemId,
      orElse: () => CartItem(
        id: '',
        itemId: '',
        itemName: '',
        image: '',
        price: 0,
        quantity: 0,
      ),
    );
    return item.quantity;
  }

  // Check if item is in cart
  bool isItemInCart(String itemId) {
    return _cartItems.any((item) => item.itemId == itemId);
  }
}
