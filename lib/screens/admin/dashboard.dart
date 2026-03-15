import 'dart:async';
import 'package:flutter/material.dart';
import 'package:project_coffee/screens/admin/product_mgm.dart';
import 'package:project_coffee/screens/admin/report_mgm.dart';
import 'package:project_coffee/screens/admin/user_mgm.dart';
import 'package:project_coffee/screens/users/loginscreeen.dart';
import 'package:project_coffee/theme/color.dart';
import 'orders_mgm.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import '../../services/drinks_service.dart';

class AdminDashboard extends StatefulWidget {
  final Map<String, dynamic> user;

  const AdminDashboard({super.key, required this.user});

  @override
  State<AdminDashboard> createState() => _AdminDashboardState();
}

class _AdminDashboardState extends State<AdminDashboard> {
  int _selectedIndex = 0;
  bool _isSidebarOpen = true;
  
  String baseUrl = DrinkService().baseUrl;

  final List<String> menuItems = [
    "Orders",
    "Users",
    "Products",
    "Reports",
    "Logout",
  ];
  int pendingOrders = 0;

  @override
  void initState() {
    super.initState();
    _fetchPendingOrders();
    Timer.periodic(Duration(seconds: 10), (_) => _fetchPendingOrders());
  }

  Future<void> _fetchPendingOrders() async {
    try {
      final response = await http.get(
        Uri.parse("$baseUrl/orders/pending-count"),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);

        setState(() {
          pendingOrders = int.tryParse(data['pending'].toString()) ?? 0;
        });
      } else {
        print("Server error: ${response.statusCode}");
      }
    } catch (e) {
      print("Error fetching pending orders: $e");
      setState(() {
        pendingOrders = 0;
      });
    }
  }

  void _onItemTapped(int index) {
    setState(() {
      if (menuItems[index] == "Logout") {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (_) => LoginScreen()),
        );
        return;
      }
      _selectedIndex = index;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Row(
        children: [
          // Sidebar
          AnimatedContainer(
            duration: const Duration(milliseconds: 300),
            width: _isSidebarOpen ? 200 : 60,
            padding: const EdgeInsets.all(12),
            color: AppColors.background,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                IconButton(
                  icon: Icon(
                    _isSidebarOpen
                        ? Icons.arrow_back_ios
                        : Icons.arrow_forward_ios,
                  ),
                  onPressed: () {
                    setState(() {
                      _isSidebarOpen = !_isSidebarOpen;
                    });
                  },
                ),

                if (_isSidebarOpen)
                  Container(
                    padding: const EdgeInsets.all(18),
                    child: const Text(
                      "Admin Panel",
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: AppColors.primary,
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),

                for (int i = 0; i < menuItems.length; i++)
                  GestureDetector(
                    onTap: () => _onItemTapped(i),
                    child: Container(
                      margin: const EdgeInsets.symmetric(vertical: 4),
                      padding: EdgeInsets.symmetric(
                        vertical: 16,
                        horizontal: _isSidebarOpen ? 12 : 0,
                      ),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(10),
                        color: _selectedIndex == i
                            ? AppColors.primary.withOpacity(0.2)
                            : Colors.transparent,
                      ),
                      child: _isSidebarOpen
                          ? Row(
                              children: [
                                Icon(
                                  _getMenuIcon(menuItems[i]),
                                  color: AppColors.primary,
                                ),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: Text(
                                    menuItems[i],
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(
                                      fontWeight: _selectedIndex == i
                                          ? FontWeight.bold
                                          : FontWeight.normal,
                                      color: AppColors.primary,
                                    ),
                                  ),
                                ),
                                // ✅ Add badge for pending orders
                                if (menuItems[i] == "Orders" &&
                                    pendingOrders > 0)
                                  Container(
                                    padding: EdgeInsets.symmetric(
                                      horizontal: 8,
                                      vertical: 2,
                                    ),
                                    decoration: BoxDecoration(
                                      color: Colors.red,
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                    child: Text(
                                      pendingOrders.toString(),
                                      style: TextStyle(
                                        color: Colors.white,
                                        fontSize: 12,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ),
                              ],
                            )
                          : Center(
                              child: Icon(
                                _getMenuIcon(menuItems[i]),
                                color: AppColors.primary,
                              ),
                            ),
                    ),
                  ),
              ],
            ),
          ),

          // Main content
          Expanded(
            child: IndexedStack(
              index: _selectedIndex,
              children: [
                AdminOrderManagement(),
                AdminUserManagement(),
                AdminProductManagement(),
                AdminReportManagement(),
                LoginScreen(),
              ],
            ),
          ),
        ],
      ),
    );
  }

  IconData _getMenuIcon(String name) {
    switch (name) {
      case "Orders":
        return Icons.shopping_cart;
      case "Users":
        return Icons.people;
      case "Products":
        return Icons.coffee;
      case "Reports":
        return Icons.bar_chart;
      case "Logout":
        return Icons.logout;
      default:
        return Icons.circle;
    }
  }
}
