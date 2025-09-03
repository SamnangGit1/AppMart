import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_easyloading/flutter_easyloading.dart';
import 'package:projectemart/SignUp.dart';
import 'package:projectemart/service/cart_service.dart';
import 'package:provider/provider.dart'; // Add this import
import 'package:projectemart/Appcolours.dart';
import 'package:projectemart/MainScreen.dart';
import 'package:projectemart/Welcomepage.dart';
import 'package:projectemart/firebase_options.dart';


Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  await testfirebaseConnection();

  runApp(
    ChangeNotifierProvider(
      create: (context) => CartService(),
      child: MartApp(),
    ),
  );

  configLoading();
}

Future<void> testfirebaseConnection() async {
  try {
    final snapshot = await FirebaseFirestore.instance
        .collection('Categories')
        .get();
    print('Firebase initialized successfully');
  } catch (e) {
    print('Error initializing Firebase: $e');
  }
}

void configLoading() {
  EasyLoading.instance
    ..displayDuration = const Duration(milliseconds: 2000)
    ..indicatorType = EasyLoadingIndicatorType.fadingCircle
    ..loadingStyle = EasyLoadingStyle.dark
    ..indicatorSize = 45.0
    ..radius = 10.0
    ..progressColor = Colors.grey
    ..backgroundColor = Colors.white
    ..indicatorColor = Colors.grey
    ..textColor = Colors.white
    ..maskColor = Colors.grey.withOpacity(0.5)
    ..userInteractions = true
    ..dismissOnTap = false;
}

class MartApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Emart',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(primaryColor: AppColors.bgColors, fontFamily: 'Roboto'),
      builder: EasyLoading.init(),
      home: Consumer<CartService>(
        builder: (context, cartService, child) {
          // Load cart when app starts
          WidgetsBinding.instance.addPostFrameCallback((_) {
            cartService.loadCart();
          });

          return OnboardingScreen();
        },
      ),
      // Alternatively, you can keep it simple and load cart in Mainscreen's initState:
      // home: Mainscreen(username: 'Guest'),
    );
  }
}

class OnboardingScreen extends StatefulWidget {
  @override
  _OnboardingScreenState createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  PageController _pageController = PageController();
  int _currentPage = 0;

  final List<OnboardingPage> _pages = [
    OnboardingPage(
      image: Icons.shopping_cart,
      title: "Welcome to Emart",
      description:
          "Discover thousands of products at your fingertips. Shop from the comfort of your home with amazing deals and fast delivery.",
    ),
    OnboardingPage(
      image: Icons.local_shipping,
      title: "Fast Delivery",
      description:
          "Get your orders delivered quickly and safely to your doorstep. Track your package in real-time and enjoy hassle-free shopping.",
    ),
    OnboardingPage(
      image: Icons.payment,
      title: "Secure Payment",
      description:
          "Shop with confidence using our secure payment system. Multiple payment options available for your convenience.",
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: PageView(
                controller: _pageController,
                onPageChanged: (int page) {
                  setState(() {
                    _currentPage = page;
                  });
                },
                children: [
                  ..._pages.map((page) => _buildOnboardingPage(page)).toList(),
                  _buildFinalPage(),
                ],
              ),
            ),
            _buildBottomSection(),
          ],
        ),
      ),
    );
  }

  Widget _buildOnboardingPage(OnboardingPage page) {
    return Padding(
      padding: const EdgeInsets.all(40.0),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            height: 200,
            width: 200,
            decoration: BoxDecoration(
              color: AppColors.bgColors.withOpacity(0.1),
              shape: BoxShape.circle,
            ),
            child: Icon(page.image, size: 100, color: AppColors.bgColors),
          ),
          const SizedBox(height: 50),
          Text(
            page.title,
            style: const TextStyle(
              fontSize: 28,
              fontWeight: FontWeight.bold,
              color: Colors.black87,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 20),
          Text(
            page.description,
            style: const TextStyle(
              fontSize: 16,
              color: Colors.grey,
              height: 1.5,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildFinalPage() {
    return Padding(
      padding: const EdgeInsets.all(40.0),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            height: 200,
            width: 200,
            decoration: BoxDecoration(
              color: AppColors.bgColors.withOpacity(0.1),
              shape: BoxShape.circle,
            ),
            child: Icon(
              Icons.shopping_bag,
              size: 100,
              color: AppColors.bgColors,
            ),
          ),
          const SizedBox(height: 50),
          const Text(
            "Let's Get Started!",
            style: TextStyle(
              fontSize: 28,
              fontWeight: FontWeight.bold,
              color: Colors.black87,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 20),
          const Text(
            "Join thousands of happy customers and start your shopping journey with Emart today!",
            style: TextStyle(fontSize: 16, color: Colors.grey, height: 1.5),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 60),
          Column(
            children: [
              SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton(
                  onPressed: () {
                    Navigator.pushAndRemoveUntil(
                      context,
                      MaterialPageRoute(
                        builder: (context) => const Signup(),
                      ),
                      (route) => false,
                    );
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.bgColors,
                    foregroundColor: AppColors.textColor,
                    elevation: 2,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(25),
                    ),
                  ),
                  child: const Text(
                    "Create Account",
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
                  ),
                ),
              ),
              const SizedBox(height: 15),
              SizedBox(
                width: double.infinity,
                height: 50,
                child: OutlinedButton(
                  onPressed: () {
                    Navigator.pushAndRemoveUntil(
                      context,
                      MaterialPageRoute(
                        builder: (context) => const WelcomePage(),
                      ),
                      (route) => false,
                    );
                  },
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AppColors.bgColors,
                    side: BorderSide(color: AppColors.bgColors, width: 2),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(25),
                    ),
                  ),
                  child: const Text(
                    "Login Account",
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildBottomSection() {
    return Padding(
      padding: const EdgeInsets.all(20.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          if (_currentPage < 3)
            TextButton(
              onPressed: () {
                _pageController.animateToPage(
                  3,
                  duration: const Duration(milliseconds: 300),
                  curve: Curves.easeInOut,
                );
              },
              child: Text(
                "Skip",
                style: TextStyle(color: Colors.grey.shade600, fontSize: 16),
              ),
            )
          else
            const SizedBox(),

          if (_currentPage < 3)
            Row(
              children: List.generate(
                _pages.length,
                (index) => Container(
                  margin: const EdgeInsets.symmetric(horizontal: 4),
                  height: 8,
                  width: _currentPage == index ? 24 : 8,
                  decoration: BoxDecoration(
                    color: _currentPage == index
                        ? AppColors.bgColors
                        : Colors.grey.shade300,
                    borderRadius: BorderRadius.circular(4),
                  ),
                ),
              ),
            )
          else
            const SizedBox(),

          if (_currentPage < 3)
            ElevatedButton(
              onPressed: () {
                if (_currentPage < 3) {
                  _pageController.nextPage(
                    duration: const Duration(milliseconds: 300),
                    curve: Curves.easeInOut,
                  );
                }
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.bgColors,
                foregroundColor: AppColors.textColor,
                shape: const CircleBorder(),
                padding: const EdgeInsets.all(16),
              ),
              child: const Icon(Icons.arrow_forward),
            )
          else
            const SizedBox(),
        ],
      ),
    );
  }
}

class OnboardingPage {
  final IconData image;
  final String title;
  final String description;

  OnboardingPage({
    required this.image,
    required this.title,
    required this.description,
  });
}
