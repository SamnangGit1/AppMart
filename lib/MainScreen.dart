import 'dart:async';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter/material.dart';
import 'package:flutter_easyloading/flutter_easyloading.dart';
import 'package:projectemart/Appcolours.dart';
import 'package:projectemart/ProductCard.dart';
import 'package:projectemart/model/category_model.dart';
import 'package:projectemart/service/cart_service.dart';
import 'package:provider/provider.dart';

class Mainscreen extends StatefulWidget {
  final String username;

  const Mainscreen({super.key, required this.username});

  @override
  State<Mainscreen> createState() => _MainscreenState();
}

class _MainscreenState extends State<Mainscreen> {
  bool isDarkmode = false;
  int _currentIndex = 0;
  int selectedMenuIndex = 0;
  List<String> menuItems = ['All', 'Fruit', 'Meat', 'Bakery', 'Beverages'];

  @override
  void initState() {
    super.initState();
    _setInitialTheme();
    EasyLoading.show(status: 'Loading...');
  }

  void _setInitialTheme() {
    final hour = DateTime.now().hour;
    isDarkmode = hour < 5 || hour >= 18;
  }

  String _getGreeting() {
    final hour = DateTime.now().hour;
    if (hour >= 1 && hour < 11) return 'Good morning';
    if (hour >= 11 && hour < 15) return 'Good afternoon';
    if (hour >= 15 && hour < 19) return 'Good evening';
    return 'Good night';
  }

  Future<List<CategoryModel>> fetchCategories() async {
    try {
      final snapshot = await FirebaseFirestore.instance
          .collection('Category')
          .get();
      List<CategoryModel> categories = [];

      for (var doc in snapshot.docs) {
        final data = doc.data();
        categories.add(
          CategoryModel(
            name: data['CategoryName'] ?? '',
            descriptions: data['Description'] ?? '',
            imageUrl: (data['ImageFile'] ?? '').trim(),
          ),
        );
      }
      EasyLoading.dismiss();
      return categories;
    } catch (e) {
      EasyLoading.dismiss();
      return [];
    }
  }

  Widget _buildHomePage() {
    return SafeArea(
      child: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(15),
          child: Column(
            children: [
              // Header
              Stack(
                children: [
                  Row(
                    children: [
                      Text(
                        _getGreeting(),
                        style: TextStyle(
                          color: isDarkmode ? Colors.white : Colors.black,
                          fontSize: 18,
                        ),
                      ),
                      IconButton(
                        onPressed: () =>
                            setState(() => isDarkmode = !isDarkmode),
                        icon: Icon(
                          isDarkmode ? Icons.light_mode : Icons.dark_mode,
                        ),
                        color: isDarkmode ? Colors.white : Colors.black,
                      ),
                    ],
                  ),
                  Positioned(
                    right: 0,
                    child: Row(
                      children: [
                        IconButton(
                          onPressed: () => setState(() => _currentIndex = 2),
                          icon: Icon(Icons.shopping_bag_outlined),
                          color: isDarkmode ? Colors.white : Colors.black,
                        ),
                        SizedBox(width: 10),
                        GestureDetector(
                          onTap: () => setState(() => _currentIndex = 3),
                          child: CircleAvatar(
                            radius: 20,
                            backgroundImage: AssetImage(
                              'assets/images/Profile.jpg',
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),

              // Username
              Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  'Mr.${widget.username}',
                  style: TextStyle(
                    color: isDarkmode ? Colors.white : Colors.black,
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),

              SizedBox(height: 30),

              // Search Bar
              Row(
                children: [
                  Expanded(
                    child: Container(
                      height: 45,
                      decoration: BoxDecoration(
                        color: isDarkmode ? Colors.grey[800] : Colors.grey[200],
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(
                          color: isDarkmode ? Colors.white54 : Colors.black54,
                        ),
                      ),
                      child: TextField(
                        style: TextStyle(
                          color: isDarkmode ? Colors.white : Colors.black,
                        ),
                        decoration: InputDecoration(
                          border: InputBorder.none,
                          hintText: 'Search...',
                          hintStyle: TextStyle(
                            color: isDarkmode ? Colors.white54 : Colors.black54,
                          ),
                          prefixIcon: Icon(
                            Icons.search,
                            color: isDarkmode ? Colors.white : Colors.black,
                          ),
                        ),
                      ),
                    ),
                  ),
                  SizedBox(width: 10),
                  Container(
                    width: 45,
                    height: 45,
                    decoration: BoxDecoration(
                      color: Color(0xFF2F4F4F),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Icon(Icons.tune_sharp, color: Colors.white),
                  ),
                ],
              ),

              SizedBox(height: 30),
              BannerSlider(),
              SizedBox(height: 30),

              // Categories Section
              _buildSectionHeader(
                'Categories',
                () => setState(() => _currentIndex = 1),
              ),
              SizedBox(height: 10),
              _buildCategoriesList(),

              SizedBox(height: 20),
              _buildSectionHeader('Top Products', () {}),
              SizedBox(height: 20),
              buildProductList(),
              SizedBox(height: 20),
              _buildSectionHeader('Menu', () {}),
              SizedBox(height: 20),
              _buildMenuButtons(),

              ProductList(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSectionHeader(String title, VoidCallback onSeeAll) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          title,
          style: TextStyle(
            color: isDarkmode ? Colors.white : Colors.black,
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
        ),
        GestureDetector(
          onTap: onSeeAll,
          child: Text(
            'See All',
            style: TextStyle(
              color: Color(0xFF4285F4),
              fontSize: 14,
              fontWeight: FontWeight.bold,
              decoration: TextDecoration.underline,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildCategoriesList() {
    return Container(
      height: 110,
      child: FutureBuilder<List<CategoryModel>>(
        future: fetchCategories(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError ||
              !snapshot.hasData ||
              snapshot.data!.isEmpty) {
            return Center(child: Text('No categories found'));
          }
          return ListView.builder(
            scrollDirection: Axis.horizontal,
            itemCount: snapshot.data!.length,
            itemBuilder: (context, index) {
              final category = snapshot.data![index];
              return CategoryItem(
                name: category.name,
                imageUrl: category.imageUrl,
                isDarkmode: isDarkmode,
              );
            },
          );
        },
      ),
    );
  }

  Widget _buildMenuButtons() {
    return Container(
      height: 60,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        itemCount: menuItems.length,
        itemBuilder: (context, index) {
          return HoverMenuButton(
            title: menuItems[index],
            isSelected: selectedMenuIndex == index,
            onTap: () => setState(() => selectedMenuIndex = index),
          );
        },
      ),
    );
  }

  // Page widgets
  Widget _buildCategoryPage() {
    return Scaffold(
      appBar: AppBar(
        title: Text('Category Page'),
        backgroundColor: isDarkmode ? Colors.black : Colors.white,
        foregroundColor: isDarkmode ? Colors.white : Colors.black,
        elevation: 0,
      ),
      body: Center(
        child: Text(
          'Category Page Content',
          style: TextStyle(
            fontSize: 24,
            color: isDarkmode ? Colors.white : Colors.black,
          ),
        ),
      ),
      backgroundColor: isDarkmode ? Colors.black : Colors.white,
    );
  }

  Widget _buildCartPage() {
    return Scaffold(
      appBar: AppBar(
        // Remove the default back arrow by setting automaticallyImplyLeading to false
        automaticallyImplyLeading: false,
        title: Text('My Cart'),
        backgroundColor: isDarkmode ? Colors.black : Colors.white,
        foregroundColor: isDarkmode ? Colors.white : Colors.black,
        elevation: 0,
        actions: [
          Consumer<CartService>(
            builder: (context, cartService, child) {
              return Padding(
                padding: EdgeInsets.only(right: 16),
                child: Center(
                  child: Container(
                    padding: EdgeInsets.all(6),
                    decoration: BoxDecoration(
                      color: Color(0xFF2F4F4F),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      '${cartService.totalItems}',
                      style: TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
              );
            },
          ),
        ],
      ),
      backgroundColor: isDarkmode ? Colors.black : Colors.white,
      body: Consumer<CartService>(
        builder: (context, cartService, child) {
          if (cartService.isLoading) {
            return Center(child: CircularProgressIndicator());
          }

          if (cartService.cartItems.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.shopping_cart_outlined,
                    size: 64,
                    color: Colors.grey,
                  ),
                  SizedBox(height: 16),
                  Text(
                    'Your cart is empty',
                    style: TextStyle(
                      fontSize: 20,
                      color: isDarkmode ? Colors.white : Colors.black,
                    ),
                  ),
                  SizedBox(height: 8),
                  Text(
                    'Add some items to get started',
                    style: TextStyle(color: Colors.grey),
                  ),
                ],
              ),
            );
          }

          return Column(
            children: [
              Expanded(
                child: ListView.builder(
                  padding: EdgeInsets.all(16),
                  itemCount: cartService.cartItems.length,
                  itemBuilder: (context, index) {
                    final item = cartService.cartItems[index];
                    return Container(
                      margin: EdgeInsets.only(bottom: 16),
                      padding: EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: isDarkmode ? Colors.grey[900] : Colors.white,
                        borderRadius: BorderRadius.circular(12),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black12,
                            blurRadius: 4,
                            offset: Offset(0, 2),
                          ),
                        ],
                      ),
                      child: Row(
                        children: [
                          // Product Image
                          ClipRRect(
                            borderRadius: BorderRadius.circular(8),
                            child: Container(
                              width: 60,
                              height: 60,
                              child: item.image.isNotEmpty
                                  ? Image.network(
                                      item.image,
                                      fit: BoxFit.cover,
                                      errorBuilder:
                                          (context, error, stackTrace) {
                                            return Container(
                                              color: Colors.grey[300],
                                              child: Icon(Icons.image),
                                            );
                                          },
                                    )
                                  : Container(
                                      color: Colors.grey[300],
                                      child: Icon(Icons.image),
                                    ),
                            ),
                          ),

                          SizedBox(width: 16),

                          // Product Details
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  item.itemName,
                                  style: TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.bold,
                                    color: isDarkmode
                                        ? Colors.white
                                        : Colors.black,
                                  ),
                                ),
                                SizedBox(height: 4),
                                Text(
                                  '\$${item.price.toStringAsFixed(2)}',
                                  style: TextStyle(
                                    fontSize: 14,
                                    color: Color(0xFF2F4F4F),
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ],
                            ),
                          ),

                          // Quantity Controls
                          Row(
                            children: [
                              GestureDetector(
                                onTap: () => cartService.updateQuantity(
                                  index,
                                  item.quantity - 1,
                                ),
                                child: Container(
                                  padding: EdgeInsets.all(8),
                                  decoration: BoxDecoration(
                                    color: Colors.grey[300],
                                    borderRadius: BorderRadius.circular(6),
                                  ),
                                  child: Icon(Icons.remove, size: 16),
                                ),
                              ),
                              Container(
                                width: 40,
                                alignment: Alignment.center,
                                child: Text(
                                  item.quantity.toString(),
                                  style: TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.bold,
                                    color: isDarkmode
                                        ? Colors.white
                                        : Colors.black,
                                  ),
                                ),
                              ),
                              GestureDetector(
                                onTap: () => cartService.updateQuantity(
                                  index,
                                  item.quantity + 1,
                                ),
                                child: Container(
                                  padding: EdgeInsets.all(8),
                                  decoration: BoxDecoration(
                                    color: Color(0xFF2F4F4F),
                                    borderRadius: BorderRadius.circular(6),
                                  ),
                                  child: Icon(
                                    Icons.add,
                                    size: 16,
                                    color: Colors.white,
                                  ),
                                ),
                              ),
                              // Delete Icon
                              SizedBox(width: 8),
                              GestureDetector(
                                onTap: () async {
                                  await cartService.removeFromCart(index);
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    SnackBar(
                                      content: Text(
                                        '${item.itemName} removed from cart',
                                      ),
                                    ),
                                  );
                                },
                                child: Container(
                                  margin: EdgeInsets.only(left: 8),
                                  padding: EdgeInsets.all(8),
                                  decoration: BoxDecoration(
                                    color: Colors.red[400],
                                    borderRadius: BorderRadius.circular(6),
                                  ),
                                  child: Icon(
                                    Icons.delete,
                                    size: 18,
                                    color: Colors.white,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    );
                  },
                ),
              ),

              // Cart Summary
              Container(
                padding: EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: isDarkmode ? Colors.grey[900] : Colors.white,
                  borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black12,
                      blurRadius: 10,
                      offset: Offset(0, -5),
                    ),
                  ],
                ),
                child: Column(
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'Subtotal:',
                          style: TextStyle(
                            fontSize: 16,
                            color: isDarkmode ? Colors.white : Colors.black,
                          ),
                        ),
                        Text(
                          '\$${cartService.subtotal.toStringAsFixed(2)}',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: isDarkmode ? Colors.white : Colors.black,
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: 8),
                    // Removed Tax Row
                    Divider(),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'Total:',
                          style: TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                            color: isDarkmode ? Colors.white : Colors.black,
                          ),
                        ),
                        Text(
                          '\$${cartService.total.toStringAsFixed(2)}',
                          style: TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF2F4F4F),
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: 16),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed: () {
                          // Handle checkout
                          showDialog(
                            context: context,
                            builder: (context) => AlertDialog(
                              title: Text('Checkout'),
                              content: Text('Proceed to checkout?'),
                              actions: [
                                TextButton(
                                  onPressed: () => Navigator.pop(context),
                                  child: Text('Cancel'),
                                ),
                                ElevatedButton(
                                  onPressed: () {
                                    // Implement checkout logic
                                    Navigator.pop(context);
                                    cartService.clearCart();
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      SnackBar(
                                        content: Text(
                                          'Order placed successfully!',
                                        ),
                                      ),
                                    );
                                  },
                                  child: Text('Confirm'),
                                ),
                              ],
                            ),
                          );
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Color(0xFF2F4F4F),
                          foregroundColor: Colors.white,
                          padding: EdgeInsets.symmetric(vertical: 16),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        child: Text(
                          'Checkout (${cartService.totalItems} items)',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildProfilePage() {
    return Center(
      child: Text(
        'Profile Page',
        style: TextStyle(
          fontSize: 24,
          color: isDarkmode ? Colors.white : Colors.black,
        ),
      ),
    );
  }

  Widget _getCurrentPage() {
    switch (_currentIndex) {
      case 0:
        return _buildHomePage();
      case 1:
        return _buildCategoryPage();
      case 2:
        return _buildCartPage();
      case 3:
        return _buildProfilePage();
      default:
        return _buildHomePage();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: isDarkmode ? Colors.black : Colors.white,
      body: _getCurrentPage(),
      bottomNavigationBar: HoverBottomNavigationBar(
        currentIndex: _currentIndex,
        onTap: (index) => setState(() => _currentIndex = index),
        isDarkMode: isDarkmode,
      ),
    );
  }

  Widget buildProductList() {
    return Container(
      height: 240,
      child: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance
            .collection('Items')
            .where('isPopular', isEqualTo: true)
            .snapshots(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError ||
              !snapshot.hasData ||
              snapshot.data!.docs.isEmpty) {
            return Center(child: Text('No products found'));
          }
          return ListView.builder(
            scrollDirection: Axis.horizontal,
            itemCount: snapshot.data!.docs.length,
            itemBuilder: (context, index) {
              final doc = snapshot.data!.docs[index];
              final data = doc.data() as Map<String, dynamic>;
              return ProductCard(
                itemId: doc.id,
                name: data['ItemName'] ?? '',
                description: data['Description'] ?? '',
                imageUrl: data['Image'] ?? '',
                price: data['Price'] != null ? '\$${data['Price']}' : '',
                onAdd: () {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text('${data['ItemName']} added to cart'),
                      duration: Duration(seconds: 2),
                    ),
                  );
                },
              );
            },
          );
        },
      ),
    );
  }

  Widget ProductList() {
    return Container(
      height: 240,
      child: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance.collection('Items').snapshots(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError ||
              !snapshot.hasData ||
              snapshot.data!.docs.isEmpty) {
            return Center(child: Text('No products found'));
          }
          return GridView.builder(
            shrinkWrap: true,
            physics: NeverScrollableScrollPhysics(),
            gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              crossAxisSpacing: 10,
              mainAxisSpacing: 10,
              childAspectRatio: 0.73,
            ),
            itemCount: snapshot.data!.docs.length,
            itemBuilder: (context, index) {
              final doc = snapshot.data!.docs[index];
              final data = doc.data() as Map<String, dynamic>;
              return ProductCard(
                itemId: doc.id,
                name: data['ItemName'] ?? '',
                description: data['Description'] ?? '',
                imageUrl: data['Image'] ?? '',
                price: data['Price'] != null ? '\$${data['Price']}' : '',
                onAdd: () {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text('${data['ItemName']} added to cart'),
                      duration: Duration(seconds: 2),
                    ),
                  );
                },
              );
            },
          );
        },
      ),
    );
  }
}

// Rest of the classes remain the same...

class BannerSlider extends StatefulWidget {
  const BannerSlider({Key? key}) : super(key: key);

  @override
  _BannerSliderState createState() => _BannerSliderState();
}

class _BannerSliderState extends State<BannerSlider> {
  int _current = 0;
  late PageController _controller;
  Timer? _timer;
  final List<String> _images = [
    'assets/images/Banner1.jpg',
    'assets/images/Banner2.jpg',
    'assets/images/Banner3.png',
  ];

  @override
  void initState() {
    super.initState();
    _controller = PageController(initialPage: 0, viewportFraction: 1.0);
    _startAutoSlide();
  }

  void _startAutoSlide() {
    _timer?.cancel();
    _timer = Timer.periodic(Duration(seconds: 3), (timer) {
      if (_controller.hasClients) {
        int nextPage = _current + 1;
        if (nextPage >= _images.length) nextPage = 0;
        _controller.animateToPage(
          nextPage,
          duration: Duration(milliseconds: 400),
          curve: Curves.easeInOut,
        );
      }
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Stack(
          alignment: Alignment.center,
          children: [
            Container(
              height: 200,
              width: double.infinity,
              child: PageView.builder(
                controller: _controller,
                physics: BouncingScrollPhysics(),
                allowImplicitScrolling: true,
                pageSnapping: true,
                itemCount: _images.length,
                onPageChanged: (index) {
                  setState(() {
                    _current = index;
                  });
                },
                itemBuilder: (context, index) {
                  return GestureDetector(
                    child: Container(
                      margin: const EdgeInsets.symmetric(horizontal: 4),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(16),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black26,
                            blurRadius: 4,
                            offset: Offset(0, 2),
                          ),
                        ],
                      ),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(16),
                        child: Container(
                          color: Color(0xFF2F4F4F),
                          width: double.infinity,
                          height: double.infinity,
                          child: Image.asset(
                            _images[index],
                            fit: BoxFit.cover,
                            width: double.infinity,
                            height: double.infinity,
                            errorBuilder: (context, error, stackTrace) {
                              return Container(
                                color: Color(0xFF2F4F4F),
                                child: Center(
                                  child: Column(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      Icon(
                                        Icons.image_not_supported,
                                        color: Colors.white,
                                        size: 40,
                                      ),
                                      SizedBox(height: 8),
                                      Text(
                                        'Image not found',
                                        style: TextStyle(
                                          color: Colors.white,
                                          fontSize: 12,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              );
                            },
                          ),
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
            Positioned(
              left: 8,
              child: IconButton(
                icon: Icon(Icons.arrow_back_ios, color: Colors.white, size: 28),
                onPressed: () {
                  if (_current > 0) {
                    _controller.previousPage(
                      duration: Duration(milliseconds: 300),
                      curve: Curves.easeInOut,
                    );
                  }
                },
                splashRadius: 24,
                color: Colors.black.withOpacity(0.5),
                tooltip: 'Previous',
              ),
            ),
            Positioned(
              right: 8,
              child: IconButton(
                icon: Icon(
                  Icons.arrow_forward_ios,
                  color: Colors.white,
                  size: 28,
                ),
                onPressed: () {
                  if (_current < _images.length - 1) {
                    _controller.nextPage(
                      duration: Duration(milliseconds: 300),
                      curve: Curves.easeInOut,
                    );
                  }
                },
                splashRadius: 24,
                color: Colors.black.withOpacity(0.5),
                tooltip: 'Next',
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: List.generate(_images.length, (index) {
            return GestureDetector(
              onTap: () {
                _controller.animateToPage(
                  index,
                  duration: Duration(milliseconds: 300),
                  curve: Curves.easeInOut,
                );
              },
              child: AnimatedContainer(
                duration: Duration(milliseconds: 300),
                margin: const EdgeInsets.symmetric(horizontal: 4),
                width: _current == index ? 24 : 8,
                height: 8,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(4),
                  color: _current == index
                      ? Color(0xFF2F4F4F)
                      : Color(0xFF2F4F4F).withOpacity(0.4),
                ),
              ),
            );
          }),
        ),
      ],
    );
  }
}

class CategoryItem extends StatefulWidget {
  final String name;
  final String imageUrl;
  final bool isDarkmode;

  const CategoryItem({
    Key? key,
    required this.name,
    required this.imageUrl,
    required this.isDarkmode,
  }) : super(key: key);

  @override
  State<CategoryItem> createState() => _CategoryItemState();
}

class _CategoryItemState extends State<CategoryItem> {
  late Future<String> _imageFuture;
  bool _hasError = false;

  @override
  void initState() {
    super.initState();
    _imageFuture = _loadImage(widget.imageUrl);
  }

  @override
  void didUpdateWidget(CategoryItem oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.imageUrl != widget.imageUrl) {
      setState(() {
        _hasError = false;
        _imageFuture = _loadImage(widget.imageUrl);
      });
    }
  }

  Future<String> _loadImage(String url) async {
    if (url.isEmpty) {
      throw Exception('Empty URL');
    }

    final uri = Uri.tryParse(url);
    if (uri == null || !uri.isAbsolute) {
      throw Exception('Invalid URL: $url');
    }

    try {
      if (url.contains('firebasestorage.googleapis.com')) {
        final ref = FirebaseStorage.instance.refFromURL(url);
        await ref.getMetadata();
      }

      return url;
    } catch (e) {
      print('Image validation failed: $e');
      throw Exception('Image not available');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 80,
      margin: EdgeInsets.symmetric(horizontal: 4),
      child: Column(
        children: [
          Container(
            width: 60,
            height: 60,
            decoration: BoxDecoration(borderRadius: BorderRadius.circular(10)),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(10),
              child: FutureBuilder<String>(
                future: _imageFuture,
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return Center(
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        valueColor: AlwaysStoppedAnimation<Color>(
                          widget.isDarkmode ? Colors.white : Colors.grey,
                        ),
                      ),
                    );
                  }

                  if (snapshot.hasError || !snapshot.hasData) {
                    return _buildErrorState();
                  }

                  return Image.network(
                    snapshot.data!,
                    fit: BoxFit.cover,
                    loadingBuilder: (context, child, loadingProgress) {
                      if (loadingProgress == null) return child;
                      return Center(
                        child: CircularProgressIndicator(
                          value: loadingProgress.expectedTotalBytes != null
                              ? loadingProgress.cumulativeBytesLoaded /
                                    loadingProgress.expectedTotalBytes!
                              : null,
                          strokeWidth: 2,
                          valueColor: AlwaysStoppedAnimation<Color>(
                            widget.isDarkmode ? Colors.white : Colors.grey,
                          ),
                        ),
                      );
                    },
                    errorBuilder: (context, error, stackTrace) {
                      return _buildErrorState();
                    },
                  );
                },
              ),
            ),
          ),
          SizedBox(height: 6),
          Text(
            widget.name,
            style: TextStyle(
              color: widget.isDarkmode ? Colors.white : Color(0xFF2F4F4F),
              fontWeight: FontWeight.w500,
              fontSize: 14,
            ),
            textAlign: TextAlign.center,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }

  Widget _buildErrorState() {
    return Center(
      child: Icon(
        Icons.category,
        color: widget.isDarkmode ? Colors.grey[400] : Colors.grey[600],
        size: 30,
      ),
    );
  }
}

Widget btn(title, Color? color) {
  return Container(
    width: 130,
    margin: EdgeInsets.symmetric(horizontal: 6),
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 130,
          height: 45,
          child: ElevatedButton(
            onPressed: () {},
            style: ElevatedButton.styleFrom(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              elevation: 2,
              padding: EdgeInsets.all(12),
              backgroundColor: AppColors.textColor,
            ),
            child: Text(
              title,
              style: TextStyle(color: color),
              textAlign: TextAlign.center,
            ),
          ),
        ),
      ],
    ),
  );
}

class BottomNavItem {
  final IconData icon;
  final String label;

  BottomNavItem(this.icon, this.label);
}

class HoverMenuButton extends StatefulWidget {
  final String title;
  final bool isSelected;
  final VoidCallback onTap;

  const HoverMenuButton({
    Key? key,
    required this.title,
    required this.isSelected,
    required this.onTap,
  }) : super(key: key);

  @override
  State<HoverMenuButton> createState() => _HoverMenuButtonState();
}

class _HoverMenuButtonState extends State<HoverMenuButton> {
  bool isHovered = false;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 6, vertical: 8),
      child: MouseRegion(
        onEnter: (_) => setState(() => isHovered = true),
        onExit: (_) => setState(() => isHovered = false),
        cursor: SystemMouseCursors.click,
        child: GestureDetector(
          onTap: widget.onTap,
          child: AnimatedContainer(
            duration: Duration(milliseconds: 200),
            padding: EdgeInsets.symmetric(horizontal: 24, vertical: 10),
            decoration: BoxDecoration(
              color: (widget.isSelected || isHovered)
                  ? Color(0xFF2F4F4F)
                  : Colors.white,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: Color(0xFF2F4F4F), width: 1.5),
              boxShadow: isHovered && !widget.isSelected
                  ? [
                      BoxShadow(
                        color: Color(0xFF2F4F4F).withOpacity(0.3),
                        blurRadius: 8,
                        offset: Offset(0, 4),
                      ),
                    ]
                  : [],
            ),
            child: Text(
              widget.title,
              style: TextStyle(
                color: (widget.isSelected || isHovered)
                    ? Colors.white
                    : Color(0xFF2F4F4F),
                fontWeight: FontWeight.w600,
                fontSize: 16,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class HoverBottomNavigationBar extends StatefulWidget {
  final int currentIndex;
  final Function(int) onTap;
  final bool isDarkMode;

  const HoverBottomNavigationBar({
    Key? key,
    required this.currentIndex,
    required this.onTap,
    required this.isDarkMode,
  }) : super(key: key);

  @override
  State<HoverBottomNavigationBar> createState() =>
      _HoverBottomNavigationBarState();
}

class _HoverBottomNavigationBarState extends State<HoverBottomNavigationBar> {
  int? hoveredIndex;

  final List<BottomNavItem> items = [
    BottomNavItem(Icons.home, 'Home'),
    BottomNavItem(Icons.category, 'Category'),
    BottomNavItem(Icons.shopping_cart, 'Cart'),
    BottomNavItem(Icons.person, 'Profile'),
  ];

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 70,
      decoration: BoxDecoration(
        color: widget.isDarkMode ? Colors.black : Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 10,
            offset: Offset(0, -2),
          ),
        ],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: List.generate(items.length, (index) {
          final isSelected = widget.currentIndex == index;
          final isHovered = hoveredIndex == index;

          return MouseRegion(
            onEnter: (_) => setState(() => hoveredIndex = index),
            onExit: (_) => setState(() => hoveredIndex = null),
            cursor: SystemMouseCursors.click,
            child: GestureDetector(
              onTap: () => widget.onTap(index),
              child: AnimatedContainer(
                duration: Duration(milliseconds: 200),
                padding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                decoration: BoxDecoration(
                  color: (isSelected || isHovered)
                      ? Color(0xFF2F4F4F).withOpacity(0.1)
                      : Colors.transparent,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    AnimatedContainer(
                      duration: Duration(milliseconds: 200),
                      child: Icon(
                        items[index].icon,
                        color: (isSelected || isHovered)
                            ? Color(0xFF2F4F4F)
                            : Colors.grey,
                        size: isSelected ? 28 : 24,
                      ),
                    ),
                    SizedBox(height: 4),
                    Text(
                      items[index].label,
                      style: TextStyle(
                        color: (isSelected || isHovered)
                            ? Color(0xFF2F4F4F)
                            : Colors.grey,
                        fontSize: 12,
                        fontWeight: isSelected
                            ? FontWeight.bold
                            : FontWeight.normal,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        }),
      ),
    );
  }
}
