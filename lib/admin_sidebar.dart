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

  // ฟังก์ชันเปิดเมนูสไลด์ด้านข้าง (เฉพาะในโทรศัพท์) สไตล์รูปตัวอย่าง
  void _showMobileDrawer(BuildContext context) {
    showGeneralDialog(
      context: context,
      barrierDismissible: true,
      barrierLabel: "Menu",
      transitionDuration: const Duration(milliseconds: 300),
      pageBuilder: (context, animation, secondaryAnimation) {
        return Align(
          alignment: Alignment.centerLeft,
          child: Material(
            color: Colors.transparent,
            child: Container(
              width: 270,
              height: double.infinity,
              decoration: const BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.only(
                  topRight: Radius.circular(35),
                  bottomRight: Radius.circular(35),
                ),
                boxShadow: [BoxShadow(color: Colors.black26, blurRadius: 15, offset: Offset(5, 0))]
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: 60),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 25),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        CircleAvatar(
                          radius: 35,
                          backgroundColor: const Color(0xFFD32F2F).withOpacity(0.1),
                          child: const Icon(Icons.admin_panel_settings, color: Color(0xFFD32F2F), size: 40),
                        ),
                        const SizedBox(height: 15),
                        Text(adminName, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Colors.black87)),
                        const Text("View profile", style: TextStyle(color: Colors.grey, fontSize: 13)),
                      ],
                    ),
                  ),
                  const SizedBox(height: 30),
                  Expanded(
                    child: ListView(
                      padding: EdgeInsets.zero,
                      children: [
                        _MobileNavItem(icon: Icons.dashboard_rounded, label: 'Dashboard', route: 'Dashboard', page: AdminPage(adminName: adminName), currentRoute: currentRoute),
                        _MobileNavItem(icon: Icons.person_outline, label: 'User', route: 'User', page: const ManageUserPage(), currentRoute: currentRoute),
                        _MobileNavItem(icon: Icons.layers_outlined, label: 'Extra', route: 'Extra', page: const ManageExtraPage(), currentRoute: currentRoute),
                        _MobileNavItem(icon: Icons.restaurant_menu, label: 'Menu', route: 'Menu', page: const ManageMenuPage(), currentRoute: currentRoute),
                        _MobileNavItem(icon: Icons.receipt_long_outlined, label: 'Order', route: 'Order', page: const ManageOrderPage(), currentRoute: currentRoute),
                        _MobileNavItem(icon: Icons.settings_suggest_outlined, label: 'Options', route: 'MenuOptions', page: const ManageMenuOptionsPage(), currentRoute: currentRoute),
                        const Padding(padding: EdgeInsets.symmetric(horizontal: 25, vertical: 10), child: Divider()),
                        _MobileNavItem(icon: Icons.logout, label: 'Log out', route: 'Logout', page: const LoginPage(), currentRoute: currentRoute),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
      transitionBuilder: (context, animation, secondaryAnimation, child) {
        return SlideTransition(
          position: Tween<Offset>(begin: const Offset(-1.0, 0.0), end: Offset.zero)
              .animate(CurvedAnimation(parent: animation, curve: Curves.easeOutCubic)),
          child: child,
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    double screenWidth = MediaQuery.of(context).size.width;
    bool isMobile = screenWidth < 850;

    if (isMobile) {
      // 📱 สำหรับโทรศัพท์: ปุ่มกดมุมซ้ายบน เพื่อเปิด Drawer
      return Container(
        height: 70, 
        alignment: Alignment.centerLeft,
        padding: const EdgeInsets.only(left: 20, top: 10),
        child: InkWell(
          onTap: () => _showMobileDrawer(context),
          borderRadius: BorderRadius.circular(15),
          child: Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(15),
              boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10, offset: const Offset(0, 4))]
            ),
            child: const Icon(Icons.menu_rounded, color: Color(0xFFD32F2F), size: 30),
          ),
        ),
      );
    } else {
      // 💻 สำหรับคอมพิวเตอร์: แถบแนวตั้งด้านข้าง สีแดง (แบบเดิม)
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
                  children: [
                    _NavItem(icon: Icons.dashboard_rounded, label: 'Dashboard', route: 'Dashboard', page: AdminPage(adminName: adminName), currentRoute: currentRoute, isMobile: false),
                    _NavItem(icon: Icons.person, label: 'User', route: 'User', page: const ManageUserPage(), currentRoute: currentRoute, isMobile: false),
                    _NavItem(icon: Icons.layers_rounded, label: 'Extra', route: 'Extra', page: const ManageExtraPage(), currentRoute: currentRoute, isMobile: false),
                    _NavItem(icon: Icons.restaurant, label: 'Menu', route: 'Menu', page: const ManageMenuPage(), currentRoute: currentRoute, isMobile: false),
                    _NavItem(icon: Icons.receipt_long, label: 'Order', route: 'Order', page: const ManageOrderPage(), currentRoute: currentRoute, isMobile: false),
                    _NavItem(icon: Icons.settings_suggest_rounded, label: 'Options', route: 'MenuOptions', page: const ManageMenuOptionsPage(), currentRoute: currentRoute, isMobile: false),
                    _NavItem(icon: Icons.logout, label: 'Logout', route: 'Logout', page: const LoginPage(), currentRoute: currentRoute, isMobile: false),
                  ],
                ),
              ),
            ),
          ],
        ),
      );
    }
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

// 💻 Widget เมนูสำหรับคอมพิวเตอร์ (โค้ดเดิม)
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
          margin: const EdgeInsets.symmetric(vertical: 6, horizontal: 12),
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
              Icon(widget.icon, color: isActive ? const Color(0xFFD32F2F) : Colors.white, size: 26),
              const SizedBox(height: 4),
              Text(
                widget.label, 
                style: TextStyle(
                  color: isActive ? const Color(0xFFD32F2F) : Colors.white, 
                  fontSize: 10, 
                  fontWeight: FontWeight.bold
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// 📱 Widget เมนูสำหรับโทรศัพท์ (ดีไซน์ Drawer สีขาวมินิมอล)
class _MobileNavItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final String route;
  final Widget page;
  final String currentRoute;

  const _MobileNavItem({required this.icon, required this.label, required this.route, required this.page, required this.currentRoute});

  @override
  Widget build(BuildContext context) {
    bool isActive = currentRoute == route;
    return InkWell(
      onTap: () {
        if (!isActive) {
          Navigator.pop(context); // ปิดเมนูก่อนเปลี่ยนหน้า
          Navigator.pushReplacement(context, MaterialPageRoute(builder: (c) => page));
        }
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 25, vertical: 16),
        child: Row(
          children: [
            Icon(icon, color: isActive ? const Color(0xFFD32F2F) : Colors.grey.shade500, size: 26),
            const SizedBox(width: 20),
            Text(
              label,
              style: TextStyle(
                fontSize: 16,
                fontWeight: isActive ? FontWeight.bold : FontWeight.w500,
                color: isActive ? const Color(0xFFD32F2F) : Colors.black87,
              ),
            ),
          ],
        ),
      ),
    );
  }
}