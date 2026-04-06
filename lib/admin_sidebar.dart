import 'package:flutter/material.dart';
import 'admin_page.dart';
import 'manage_user_page.dart';
import 'manage_menu_page.dart';
import 'manage_order_page.dart';
import 'manage_extra_page.dart';
import 'manage_menu_options_page.dart';
import 'login_page.dart';

class AdminSidebar extends StatelessWidget {
  final String currentRoute;
  final String adminName; // ✅ 1. ประกาศตัวแปรรับชื่อไว้ที่นี่ (ใน Class)

  const AdminSidebar({super.key, required this.currentRoute, this.adminName = "Admin"});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 80,
      margin: const EdgeInsets.only(top: 20, bottom: 20, left: 20),
      decoration: BoxDecoration(
        color: const Color(0xFFD32F2F),
        borderRadius: BorderRadius.circular(40),
      ),
      child: LayoutBuilder(
        builder: (context, constraints) {
          return SingleChildScrollView(
            child: ConstrainedBox(
              constraints: BoxConstraints(minHeight: constraints.maxHeight),
              child: IntrinsicHeight(
                child: Column(
                  children: [
                    const SizedBox(height: 40),
                    const CircleAvatar(
                      backgroundColor: Colors.white24,
                      radius: 25,
                      child: Icon(Icons.admin_panel_settings, color: Colors.white, size: 30),
                    ),
                    const SizedBox(height: 50),

                    // ✅ 3. ปุ่มต่างๆ ต้องอยู่ข้างใน Column นี้เท่านั้น!
                    _navIcon(context, Icons.dashboard_rounded, 'Dashboard', AdminPage(adminName: adminName)),
                    _navIcon(context, Icons.person, 'User', const ManageUserPage()),
                    _navIcon(context, Icons.layers_rounded, 'Extra', const ManageExtraPage()),
                    _navIcon(context, Icons.restaurant, 'Menu', const ManageMenuPage()),
                    _navIcon(context, Icons.receipt_long, 'Order', const ManageOrderPage()),
                    _navIcon(context, Icons.settings_suggest_rounded, 'MenuOptions', const ManageMenuOptionsPage()),

                    const Spacer(),

                    IconButton(
                      icon: const Icon(Icons.logout, color: Colors.white70, size: 30),
                      onPressed: () => Navigator.pushReplacement(
                          context, MaterialPageRoute(builder: (c) => const LoginPage())),
                    ),
                    const SizedBox(height: 40),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  // ✅ 4. ฟังก์ชันสร้างไอคอน (ต้องอยู่นอก build แต่อยู่ใน Class)
  Widget _navIcon(BuildContext context, IconData icon, String routeName, Widget page) {
    bool isActive = currentRoute == routeName;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 15),
      child: IconButton(
        icon: Icon(icon, color: isActive ? Colors.white : Colors.white54, size: 30),
        onPressed: () {
          if (!isActive) {
            Navigator.pushReplacement(context, MaterialPageRoute(builder: (c) => page));
          }
        },
      ),
    );
  }
}