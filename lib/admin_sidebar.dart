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
  final String adminName;

  const AdminSidebar({super.key, required this.currentRoute, this.adminName = "Admin"});

  @override
  Widget build(BuildContext context) {
    // ✅ เช็คขนาดหน้าจอ: ถ้ากว้างน้อยกว่า 850px ถือว่าเป็นมือถือ
    double screenWidth = MediaQuery.of(context).size.width;
    bool isMobile = screenWidth < 850;

    if (isMobile) {
      // 📱 สำหรับโทรศัพท์: แถบแนวนอนด้านล่าง (Bottom Navigation Bar)
      return Container(
        height: 70,
        margin: const EdgeInsets.fromLTRB(15, 0, 15, 20),
        padding: const EdgeInsets.symmetric(horizontal: 10),
        decoration: BoxDecoration(
          color: const Color(0xFFD32F2F),
          borderRadius: BorderRadius.circular(35),
          boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.2), blurRadius: 10)],
        ),
        child: SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: _buildNavItems(context, isMobile),
          ),
        ),
      );
    } else {
      // 💻 สำหรับคอมพิวเตอร์: แถบแนวตั้งด้านข้าง (Sidebar)
      return Container(
        width: 100,
        margin: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: const Color(0xFFD32F2F),
          borderRadius: BorderRadius.circular(30),
          boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.1), blurRadius: 20)],
        ),
        child: Column(
          children: [
            const SizedBox(height: 40),
            _buildAvatar(),
            const SizedBox(height: 30),
            Expanded(
              child: SingleChildScrollView(
                child: Column(
                  children: _buildNavItems(context, isMobile),
                ),
              ),
            ),
          ],
        ),
      );
    }
  }

  // ✅ สร้างรายการเมนู (ใช้ร่วมกันทั้ง Mobile และ Web)
  List<Widget> _buildNavItems(BuildContext context, bool isMobile) {
    return [
      _NavItem(icon: Icons.dashboard_rounded, label: 'Dashboard', route: 'Dashboard', page: AdminPage(adminName: adminName), currentRoute: currentRoute, isMobile: isMobile),
      _NavItem(icon: Icons.person, label: 'User', route: 'User', page: const ManageUserPage(), currentRoute: currentRoute, isMobile: isMobile),
      _NavItem(icon: Icons.layers_rounded, label: 'Extra', route: 'Extra', page: const ManageExtraPage(), currentRoute: currentRoute, isMobile: isMobile),
      _NavItem(icon: Icons.restaurant, label: 'Menu', route: 'Menu', page: const ManageMenuPage(), currentRoute: currentRoute, isMobile: isMobile),
      _NavItem(icon: Icons.receipt_long, label: 'Order', route: 'Order', page: const ManageOrderPage(), currentRoute: currentRoute, isMobile: isMobile),
      _NavItem(icon: Icons.settings_suggest_rounded, label: 'Options', route: 'MenuOptions', page: const ManageMenuOptionsPage(), currentRoute: currentRoute, isMobile: isMobile),
      _NavItem(icon: Icons.logout, label: 'Logout', route: 'Logout', page: const LoginPage(), currentRoute: currentRoute, isMobile: isMobile),
    ];
  }

  Widget _buildAvatar() {
    return Container(
      padding: const EdgeInsets.all(3),
      decoration: BoxDecoration(shape: BoxShape.circle, border: Border.all(color: Colors.white24, width: 2)),
      child: const CircleAvatar(
        backgroundColor: Colors.white12,
        radius: 25,
        child: Icon(Icons.admin_panel_settings, color: Colors.white, size: 28),
      ),
    );
  }
}

// ✅ อนิเมชั่นปุ่มเมนู (Hover Effect)
class _NavItem extends StatefulWidget {
  final IconData icon;
  final String label;
  final String route;
  final Widget page;
  final String currentRoute;
  final bool isMobile;

  const _NavItem({required this.icon, required this.label, required this.route, required this.page, required this.currentRoute, required this.isMobile});

  @override
  State<_NavItem> createState() => _NavItemState();
}

class _NavItemState extends State<_NavItem> {
  bool _isHovered = false;

  @override
  Widget build(BuildContext context) {
    bool isActive = widget.currentRoute == widget.route;

    return MouseRegion(
      onEnter: (_) => setState(() => _isHovered = true),
      onExit: (_) => setState(() => _isHovered = false),
      child: GestureDetector(
        onTap: () {
          if (!isActive) {
            Navigator.pushReplacement(context, MaterialPageRoute(builder: (c) => widget.page));
          }
        },
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          curve: Curves.easeInOut,
          margin: EdgeInsets.symmetric(
            vertical: widget.isMobile ? 0 : 6,
            horizontal: widget.isMobile ? 4 : 12,
          ),
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: isActive 
                ? Colors.white 
                : (_isHovered ? Colors.white.withOpacity(0.2) : Colors.transparent),
            borderRadius: BorderRadius.circular(15),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                widget.icon, 
                color: isActive ? const Color(0xFFD32F2F) : Colors.white, 
                size: 26
              ),
              if (!widget.isMobile) ...[
                const SizedBox(height: 4),
                Text(
                  widget.label, 
                  style: TextStyle(
                    color: isActive ? const Color(0xFFD32F2F) : Colors.white, 
                    fontSize: 10, 
                    fontWeight: FontWeight.bold
                  ),
                ),
              ]
            ],
          ),
        ),
      ),
    );
  }
}