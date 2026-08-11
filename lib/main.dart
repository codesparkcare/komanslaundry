import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:google_fonts/google_fonts.dart';

import 'constants/app_colors.dart';
import 'constants/app_constants.dart';
import 'providers/auth_provider.dart';
import 'providers/catalog_provider.dart';
import 'providers/cart_provider.dart';
import 'providers/order_provider.dart';
import 'providers/coupon_provider.dart';
import 'providers/smtp_provider.dart';

import 'screens/auth/phone_login_screen.dart';
import 'screens/home/home_screen.dart';
import 'screens/catalog/service_catalog_screen.dart';
import 'screens/checkout/cart_screen.dart';
import 'screens/checkout/location_picker_screen.dart';
import 'screens/checkout/time_slot_screen.dart';
import 'screens/checkout/order_summary_screen.dart';
import 'screens/orders/order_history_screen.dart';
import 'screens/orders/order_details_screen.dart';
import 'screens/profile/profile_screen.dart';
import 'screens/notifications/notifications_screen.dart';
import 'screens/admin/admin_dashboard_screen.dart';
import 'screens/admin/admin_smtp_settings_screen.dart';
import 'widgets/bottom_nav_bar.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AuthProvider()),
        ChangeNotifierProvider(create: (_) => CatalogProvider()),
        ChangeNotifierProvider(create: (_) => CartProvider()),
        ChangeNotifierProvider(create: (_) => OrderProvider()),
        ChangeNotifierProvider(create: (_) => CouponProvider()),
        ChangeNotifierProvider(create: (_) => SmtpProvider()),
      ],
      child: const KomansLaundryApp(),
    ),
  );
}

class KomansLaundryApp extends StatelessWidget {
  const KomansLaundryApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: AppConstants.appName,
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: AppColors.primary,
          primary: AppColors.primary,
          secondary: AppColors.secondary,
          surface: AppColors.background,
        ),
        textTheme: GoogleFonts.interTextTheme(Theme.of(context).textTheme),
        scaffoldBackgroundColor: AppColors.background,
        appBarTheme: const AppBarTheme(
          backgroundColor: Colors.white,
          elevation: 0,
          iconTheme: IconThemeData(color: AppColors.textPrimary),
        ),
      ),
      home: const MainAppWrapper(),
    );
  }
}

class MainAppWrapper extends StatefulWidget {
  const MainAppWrapper({super.key});

  @override
  State<MainAppWrapper> createState() => _MainAppWrapperState();
}

class _MainAppWrapperState extends State<MainAppWrapper> {
  int _currentTabIndex = 0;
  bool _showAuthScreen = true; // Starts at Phone Login with Skip Option

  void _onSelectTab(int index) {
    setState(() {
      _currentTabIndex = index;
    });
  }

  void _navigateToOrderDetails(String orderId) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => OrderDetailsScreen(orderId: orderId),
      ),
    );
  }

  void _navigateToNotifications() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => NotificationsScreen(
          onOrderTap: (orderId) => _navigateToOrderDetails(orderId),
        ),
      ),
    );
  }

  void _navigateToLocationPicker() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => LocationPickerScreen(
          onAddressSaved: () {
            Navigator.pop(context);
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text('Pick-Up Location set from GPS!'),
                backgroundColor: AppColors.success,
              ),
            );
          },
        ),
      ),
    );
  }

  void _navigateToCheckoutFlow() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => CartScreen(
          onProceedToSchedule: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => TimeSlotScreen(
                  onProceedToReview: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => OrderSummaryScreen(
                          onOrderPlacedSuccess: (orderId) {
                            // Pop back to root and switch tab to Orders
                            Navigator.of(context).popUntil((route) => route.isFirst);
                            setState(() {
                              _currentTabIndex = 2; // Orders tab
                            });
                            _navigateToOrderDetails(orderId);
                          },
                        ),
                      ),
                    );
                  },
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_showAuthScreen) {
      return PhoneLoginScreen(
        onLoginSuccess: () {
          setState(() {
            _showAuthScreen = false;
          });
        },
        onSkip: () {
          // Direct entry to Home Screen when Skip is clicked
          setState(() {
            _showAuthScreen = false;
          });
        },
      );
    }

    final List<Widget> pages = [
      // Index 0: Home Screen
      HomeScreen(
        onNavigateTab: _onSelectTab,
        onOpenNotifications: _navigateToNotifications,
        onOpenLocationPicker: _navigateToLocationPicker,
        onOpenOrderDetails: _navigateToOrderDetails,
      ),

      // Index 1: Services Catalog Screen
      ServiceCatalogScreen(
        onOpenCart: _navigateToCheckoutFlow,
      ),

      // Index 2: Orders History Screen
      OrderHistoryScreen(
        onSelectOrder: _navigateToOrderDetails,
      ),

      // Index 3: Profile Screen
      ProfileScreen(
        onOpenAdmin: () {
          _onSelectTab(4); // Admin tab
        },
        onOpenLocationPicker: _navigateToLocationPicker,
        onOpenSmtpSettings: () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => const AdminSmtpSettingsScreen()),
          );
        },
        onOpenLogin: () {
          setState(() {
            _showAuthScreen = true;
          });
        },
      ),

      // Index 4: Admin Dashboard Screen
      const AdminDashboardScreen(),
    ];

    return Scaffold(
      body: IndexedStack(
        index: _currentTabIndex,
        children: pages,
      ),
      bottomNavigationBar: BottomNavBar(
        currentIndex: _currentTabIndex,
        onTap: _onSelectTab,
      ),
    );
  }
}
