import 'dart:async';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_storage/firebase_storage.dart';
//import 'package:firebase_storage/firebase_storage.dart'; // Add this import
import 'package:flutter/material.dart';
import 'package:flutter_easyloading/flutter_easyloading.dart';
import 'package:uiassignment/model/category_model.dart';

class Mainscreen extends StatefulWidget {
  final String username;

  const Mainscreen({super.key, required this.username});

  @override
  State<Mainscreen> createState() => _MainscreenState();
}

class _MainscreenState extends State<Mainscreen> {
  bool isDarkmode = false;

Future<List<CategoryModel>> fetchCategories() async {
  final snapshot = await FirebaseFirestore.instance.collection('Categories').get();
  List<CategoryModel> categories = [];

  for (var doc in snapshot.docs) {
    final data = doc.data();
    
    String storagePath = extractStoragePathFromUrl(data['ImageUrl'] ?? '');
    
    if (storagePath.isEmpty) {
      storagePath = 'file/basket.png';
    }
    
    String imageUrl = '';
    try {
      imageUrl = await FirebaseStorage.instance.ref(storagePath).getDownloadURL();
    } catch (e) {
      print('Error fetching image: $e');
      imageUrl = data['ImageUrl'] ?? '';
    }

    categories.add(CategoryModel(
      name: data['CategoryName'] ?? '',
      descriptions: data['Description'] ?? '',
      imageUrl: imageUrl,
    ));
  }

  EasyLoading.dismiss();
  return categories;
}

String extractStoragePathFromUrl(String url) {
  if (url.isEmpty) return '';
  
  try {
    final uri = Uri.parse(url);
    String path = uri.path;
    if (path.startsWith('/')) {
      path = path.substring(1);
    }
    
    final parts = path.split('/');
    if (parts.length > 2 && parts[0] == 'v0' && parts[1] == 'b') {
      final match = RegExp(r'o\/(.+?)\?').firstMatch(url);
      if (match != null) {
        return Uri.decodeFull(match.group(1)!);
      }
    }
    
    return path;
  } catch (e) {
    print('Error parsing URL: $e');
    return '';
  }
}

  void initState() {
    super.initState();
    _setInitialTheme();
  }

  void _setInitialTheme() {
    final hour = DateTime.now().hour;
    if (hour >= 5 && hour < 18) {
      isDarkmode = false; // Light mode
    } else {
      isDarkmode = true; // Dark mode
    }
  }

  String _getGreeting() {
    final hour = DateTime.now().hour;
    if (hour >= 1 && hour < 11) {
      return 'Good morning';
    } else if (hour >= 11 && hour < 15) {
      return 'Good afternoon';
    } else if (hour >= 15 && hour < 19) {
      return 'Good evening';
    } else {
      return 'Good night';
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: isDarkmode ? Colors.black : Colors.white,
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            return SingleChildScrollView(
              child: ConstrainedBox(
                constraints: BoxConstraints(minHeight: constraints.maxHeight),
                child: Padding(
                  padding: EdgeInsets.all(16),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      Stack(
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.start,
                            children: [
                              Text(
                                _getGreeting(),
                                style: TextStyle(
                                  color: isDarkmode
                                      ? Colors.white
                                      : Colors.black,
                                  fontSize: 18,
                                ),
                              ),
                              SizedBox(width: 8),
                              IconButton(
                                onPressed: () {
                                  setState(() {
                                    isDarkmode = !isDarkmode;
                                  });
                                },
                                icon: Icon(
                                  isDarkmode
                                      ? Icons.light_mode
                                      : Icons.dark_mode,
                                ),
                                color: isDarkmode ? Colors.white : Colors.black,
                              ),
                            ],
                          ),
                          Positioned(
                            top: 0,
                            right: 0,
                            child: Row(
                              children: [
                                IconButton(
                                  onPressed: () {},
                                  icon: Icon(Icons.shopping_cart_outlined),
                                  color: isDarkmode
                                      ? Colors.white
                                      : Colors.black,
                                ),
                                IconButton(
                                  onPressed: () {},
                                  icon: Icon(Icons.notifications_outlined),
                                  color: isDarkmode
                                      ? Colors.white
                                      : Colors.black,
                                ),
                                SizedBox(width: 10),
                                Container(
                                  padding: EdgeInsets.zero,
                                  width: 40,
                                  height: 40,
                                  child: CircleAvatar(
                                    radius: 15,
                                    backgroundColor: Colors.transparent,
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
                      Container(
                        padding: EdgeInsets.zero,
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.start,
                          children: [
                            Text(
                              'Mr.${widget.username}',
                              style: TextStyle(
                                color: isDarkmode ? Colors.white : Colors.black,
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                      ),
                      SizedBox(height: 40),
                      Row(
                        children: [
                          Expanded(
                            child: Container(
                              height: 45,
                              padding: EdgeInsets.zero,
                              decoration: BoxDecoration(
                                color: isDarkmode
                                    ? Colors.grey[800]
                                    : Colors.grey[200],
                                borderRadius: BorderRadius.circular(8),
                                border: Border.all(
                                  color: isDarkmode
                                      ? Colors.white54
                                      : Colors.black54,
                                  width: 1,
                                ),
                              ),
                              child: TextField(
                                style: TextStyle(
                                  color: isDarkmode
                                      ? Colors.white
                                      : Colors.black,
                                  fontSize: 16,
                                ),
                                decoration: InputDecoration(
                                  border: InputBorder.none,
                                  hintText: 'Search...',
                                  hintStyle: TextStyle(
                                    color: isDarkmode
                                        ? Colors.white
                                        : Colors.black54,
                                  ),
                                  prefixIcon: Icon(
                                    Icons.search,
                                    color: isDarkmode
                                        ? Colors.white
                                        : Colors.black,
                                  ),
                                ),
                              ),
                            ),
                          ),
                          SizedBox(width: 10),
                          Container(
                            width: 40,
                            height: 40,
                            decoration: BoxDecoration(
                              color: Color(0xFF2F4F4F),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: IconButton(
                              onPressed: () {},
                              icon: Icon(Icons.tune_sharp, color: Colors.white),
                            ),
                          ),
                        ],
                      ),
                      SizedBox(height: 30),
                      BannerSlider(),
                      SizedBox(height: 30),
                      Container(
                        padding: EdgeInsets.zero,
                        height: 40,
                        child: Stack(
                          children: [
                            Positioned(
                              top: 0,
                              left: 15,
                              child: Text(
                                'Categories',
                                style: TextStyle(
                                  color: isDarkmode
                                      ? Colors.white
                                      : Colors.black,
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                            Positioned(
                              top: 10,
                              right: 15,
                              child: MouseRegion(
                                cursor: SystemMouseCursors.click,
                                child: GestureDetector(
                                  onTap: () {
                                    print('See All tapped');
                                  },
                                  child: Text(
                                    'See All ',
                                    style: TextStyle(
                                      color: const Color.fromARGB(
                                        255,
                                        5,
                                        118,
                                        184,
                                      ),
                                      fontSize: 14,
                                      fontWeight: FontWeight.bold,
                                      decoration: TextDecoration.underline,
                                      decorationColor: const Color.fromARGB(
                                        255,
                                        5,
                                        118,
                                        184,
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      SizedBox(height: 20),
                      Container(
                        height: 110,
                        child: FutureBuilder<List<CategoryModel>>(
                          future: fetchCategories(),
                          builder: (context, snapshot) {
                            if (snapshot.connectionState ==
                                ConnectionState.waiting) {
                              return Center(
                                child: CircularProgressIndicator(
                                  color: isDarkmode
                                      ? Colors.white
                                      : Colors.black,
                                ),
                              );
                            }
                            if (snapshot.hasError) {
                              return Center(
                                child: Text(
                                  'Error: ${snapshot.error}',
                                  style: TextStyle(
                                    color: isDarkmode
                                        ? Colors.white
                                        : Colors.black,
                                  ),
                                ),
                              );
                            }
                            if (!snapshot.hasData || snapshot.data!.isEmpty) {
                              return Center(
                                child: Text(
                                  'No categories found',
                                  style: TextStyle(
                                    color: isDarkmode
                                        ? Colors.white
                                        : Colors.black,
                                  ),
                                ),
                              );
                            }

                            final categories = snapshot.data!;
                            return ListView.builder(
                              scrollDirection: Axis.horizontal,
                              itemCount: categories.length,
                              itemBuilder: (context, index) {
                                final category = categories[index];
                                return CategoryItem(
                                  name: category.name,
                                  imageUrl: category
                                      .imageUrl, // <-- changed property name
                                  isDarkmode: isDarkmode,
                                );
                              },
                            );
                          },
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}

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

// Updated CategoryItem widget with better image loading
class CategoryItem extends StatelessWidget {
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
  Widget build(BuildContext context) {
    return Container(
      width: 80,
      margin: EdgeInsets.symmetric(horizontal: 8),
      child: Column(
        children: [
          Container(
            width: 60,
            height: 60,
            decoration: BoxDecoration(
              color: Colors.grey[300],
              borderRadius: BorderRadius.circular(10),
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(10),
              child: imageUrl.isEmpty
                  ? Icon(Icons.broken_image, color: Colors.red, size: 30)
                  : Image.network(
                      imageUrl,
                      fit: BoxFit.cover,
                      errorBuilder: (context, error, stackTrace) {
                        return Icon(Icons.broken_image, color: Colors.red, size: 30);
                      },
                    ),
            ),
          ),
          SizedBox(height: 6),
          Text(
            name,
            style: TextStyle(
              color: isDarkmode ? Colors.white : Colors.black,
              fontWeight: FontWeight.w500,
              fontSize: 12,
            ),
            textAlign: TextAlign.center,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }
}
