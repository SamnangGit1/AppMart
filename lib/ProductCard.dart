import 'package:flutter/material.dart';
import 'package:projectemart/service/cart_service.dart';
import 'package:provider/provider.dart';

class ProductCard extends StatelessWidget {
  final String itemId; // Add this parameter
  final String name;
  final String description;
  final String imageUrl;
  final String price;
  final VoidCallback? onAdd;

  const ProductCard({
    Key? key,
    required this.itemId, // Required parameter
    required this.name,
    required this.description,
    required this.imageUrl,
    required this.price,
    this.onAdd,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Consumer<CartService>(
      builder: (context, cartService, child) {
        final isInCart = cartService.isItemInCart(itemId);
        final quantity = cartService.getItemQuantity(itemId);

        return Container(
          width: 160,
          margin: EdgeInsets.only(right: 12),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(12),
            boxShadow: [
              BoxShadow(
                color: Colors.black12,
                blurRadius: 4,
                offset: Offset(0, 2),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Product Image
              ClipRRect(
                borderRadius: BorderRadius.vertical(top: Radius.circular(12)),
                child: Container(
                  height: 120,
                  width: double.infinity,
                  child: imageUrl.isNotEmpty
                      ? Image.network(
                          imageUrl,
                          fit: BoxFit.cover,
                          errorBuilder: (context, error, stackTrace) {
                            return Container(
                              color: Colors.grey[300],
                              child: Icon(Icons.image, size: 40),
                            );
                          },
                        )
                      : Container(
                          color: Colors.grey[300],
                          child: Icon(Icons.image, size: 40),
                        ),
                ),
              ),
              
              Padding(
                padding: EdgeInsets.all(8),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Product Name
                    Text(
                      name,
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    
                    SizedBox(height: 4),
                    
                    // Description
                    Text(
                      description,
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.grey[600],
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    
                    SizedBox(height: 8),
                    
                    // Price and Add Button
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          price,
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF2F4F4F),
                          ),
                        ),
                        
                        if (isInCart)
                          // Quantity controls
                          Container(
                            decoration: BoxDecoration(
                              color: Color(0xFF2F4F4F),
                              borderRadius: BorderRadius.circular(16),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                GestureDetector(
                                  onTap: () {
                                    final index = cartService.cartItems
                                        .indexWhere((item) => item.itemId == itemId);
                                    if (index != -1) {
                                      cartService.updateQuantity(index, quantity - 1);
                                    }
                                  },
                                  child: Container(
                                    padding: EdgeInsets.all(4),
                                    child: Icon(
                                      Icons.remove,
                                      size: 16,
                                      color: Colors.white,
                                    ),
                                  ),
                                ),
                                Container(
                                  padding: EdgeInsets.symmetric(horizontal: 8),
                                  child: Text(
                                    quantity.toString(),
                                    style: TextStyle(
                                      color: Colors.white,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ),
                                GestureDetector(
                                  onTap: () {
                                    final index = cartService.cartItems
                                        .indexWhere((item) => item.itemId == itemId);
                                    if (index != -1) {
                                      cartService.updateQuantity(index, quantity + 1);
                                    }
                                  },
                                  child: Container(
                                    padding: EdgeInsets.all(4),
                                    child: Icon(
                                      Icons.add,
                                      size: 16,
                                      color: Colors.white,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          )
                        else
                          // Add to cart button
                          GestureDetector(
                            onTap: () async {
                              final priceDouble = double.tryParse(
                                price.replaceAll('\$', '').replaceAll(',', '')
                              ) ?? 0.0;
                              
                              final success = await cartService.addToCart(
                                itemId: itemId,
                                itemName: name,
                                image: imageUrl,
                                price: priceDouble,
                              );
                              
                              if (success && onAdd != null) {
                                onAdd!();
                              }
                            },
                            child: Container(
                              padding: EdgeInsets.all(6),
                              decoration: BoxDecoration(
                                color: Color(0xFF2F4F4F),
                                borderRadius: BorderRadius.circular(6),
                              ),
                              child: Icon(
                                Icons.add,
                                size: 18,
                                color: Colors.white,
                              ),
                            ),
                          ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}