import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'admin_sidebar.dart';

class ManageUserPage extends StatefulWidget {
  const ManageUserPage({super.key});

  @override
  State<ManageUserPage> createState() => _ManageUserPageState();
}

class _ManageUserPageState extends State<ManageUserPage> {
  // --- การกำหนดค่าสีและสไตล์ส่วนกลาง ---
  static const Color primaryRed = Color(0xFFD32F2F);
  static const Color bgGrey = Color(0xFFF8F9FA);

  List users = [];
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    fetchUsers(); // โหลดข้อมูลเมื่อเปิดหน้า
  }

  // 🔄 1. ฟังก์ชันดึงข้อมูลผู้ใช้งานทั้งหมดจาก PHP API
  Future<void> fetchUsers() async {
    try {
      final res = await http.get(Uri.parse("http://localhost/flutter_project_food/php_api/get_users.php"));
      if (res.statusCode == 200 && mounted) {
        setState(() {
          users = json.decode(res.body);
          isLoading = false;
        });
      }
    } catch (e) {
      debugPrint("Fetch Users Error: $e");
      if (mounted) setState(() => isLoading = false);
    }
  }

  // 🚀 2. ฟังก์ชันสำหรับบันทึกข้อมูล (ทั้งเพิ่มใหม่และแก้ไข)
  Future<void> _saveUser(Map<String, String> data) async {
    try {
      final res = await http.post(
        Uri.parse("http://localhost/flutter_project_food/php_api/save_user.php"),
        body: data,
      );
      
      if (res.statusCode == 200) {
        var result = json.decode(res.body);
        if (result['status'] == 'success') {
          fetchUsers(); // รีเฟรชข้อมูลในหน้าจอ
          if (mounted) {
            Navigator.pop(context); // ปิด Dialog
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text("บันทึกข้อมูลเรียบร้อยแล้ว")),
            );
          }
        }
      }
    } catch (e) {
      debugPrint("Save User Error: $e");
    }
  }

  // 🗑️ 3. ฟังก์ชันสำหรับลบข้อมูลผู้ใช้งาน
  Future<void> _deleteUser(String id) async {
    bool confirm = await showDialog(
      context: context,
      builder: (c) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text("ยืนยันการลบข้อมูล", style: TextStyle(fontWeight: FontWeight.bold)),
        content: const Text("คุณต้องการลบสมาชิกคนนี้ออกจากระบบใช่หรือไม่?"),
        actions: [
          TextButton(onPressed: () => Navigator.pop(c, false), child: const Text("ยกเลิก")),
          ElevatedButton(
            onPressed: () => Navigator.pop(c, true),
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            child: const Text("ยืนยันการลบ", style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );

    if (confirm == true) {
      try {
        final res = await http.post(
          Uri.parse("http://localhost/flutter_project_food/php_api/delete_user.php"),
          body: {"customer_id": id}, // ส่งค่า customer_id ให้ตรงกับ PHP
        );
        if (res.statusCode == 200) {
          fetchUsers(); // รีเฟรชข้อมูล
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text("ลบข้อมูลสมาชิกเรียบร้อยแล้ว")),
            );
          }
        }
      } catch (e) {
        debugPrint("Delete User Error: $e");
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    // ✅ เช็คขนาดหน้าจอ
    double screenWidth = MediaQuery.of(context).size.width;
    bool isMobile = screenWidth < 800;

    return Scaffold(
      backgroundColor: bgGrey,
      body: Flex(
        // ✅ บนมือถือเรียงบนลงล่าง บนคอมเรียงซ้ายไปขวา
        direction: isMobile ? Axis.vertical : Axis.horizontal,
        children: [
          // ส่วนของ Sidebar
          isMobile 
            ? SizedBox(height: 100, child: AdminSidebar(currentRoute: 'User'))
            : const AdminSidebar(currentRoute: 'User'),

          Expanded(
            child: Padding(
              padding: EdgeInsets.all(isMobile ? 15 : 30),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text("User Management", style: TextStyle(fontSize: isMobile ? 24 : 32, fontWeight: FontWeight.bold)),
                  const Text("Manage your customers and administrators details", style: TextStyle(color: Colors.grey)),
                  const SizedBox(height: 30),

                  // ส่วนแสดงสรุปจำนวน (Summary Cards) - ปรับเป็น Responsive
                  _buildSummarySection(isMobile),
                  const SizedBox(height: 30),

                  // แถบเครื่องมือและจำนวนผู้ใช้ทั้งหมด
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(isMobile ? "Users (${users.length})" : "All Users (${users.length})", 
                           style: TextStyle(fontSize: isMobile ? 18 : 20, fontWeight: FontWeight.bold)),
                      ElevatedButton.icon(
                        onPressed: () => _showUserDialog(null),
                        icon: const Icon(Icons.person_add_rounded, size: 20),
                        label: Text(isMobile ? "เพิ่ม" : "เพิ่มสมาชิกใหม่"),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.green,
                          foregroundColor: Colors.white,
                          padding: EdgeInsets.symmetric(horizontal: isMobile ? 12 : 20, vertical: 12),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),

                  // ส่วนแสดงรายชื่อผู้ใช้แบบเลื่อนได้
                  Expanded(
                    child: isLoading
                        ? const Center(child: CircularProgressIndicator(color: primaryRed))
                        : users.isEmpty 
                          ? const Center(child: Text("ไม่พบข้อมูลผู้ใช้งาน"))
                          : ListView.builder(
                              itemCount: users.length,
                              itemBuilder: (context, i) => _buildUserCard(users[i], isMobile),
                            ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ✅ แก้ไขส่วน Widget สรุปจำนวนผู้ใช้ให้เป็น Wrap
  Widget _buildSummarySection(bool isMobile) {
    int adminCount = users.where((u) => (u['role'] ?? '').toString().toLowerCase() == 'admin').length;
    int userCount = users.where((u) => (u['role'] ?? '').toString().toLowerCase() == 'user').length;

    return Wrap(
      spacing: 20,
      runSpacing: 15,
      children: [
        _summaryCard("Total Admin", adminCount.toString(), Colors.purple, Icons.admin_panel_settings_rounded, isMobile),
        _summaryCard("Total Customers", userCount.toString(), Colors.blue, Icons.people_alt, isMobile),
      ],
    );
  }

  Widget _summaryCard(String title, String value, Color color, IconData icon, bool isMobile) {
    return Container(
      padding: const EdgeInsets.all(20),
      width: isMobile ? (MediaQuery.of(context).size.width - 50) / 2 : 240, // ปรับความกว้างตามจอ
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(25),
        boxShadow: [BoxShadow(color: color.withOpacity(0.1), blurRadius: 10, offset: const Offset(0, 4))],
      ),
      child: Row(
        children: [
          CircleAvatar(
            radius: isMobile ? 15 : 20,
            backgroundColor: color.withOpacity(0.1), 
            child: Icon(icon, color: color, size: isMobile ? 18 : 24)
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(color: Colors.grey, fontSize: 11)),
                Text(value, style: TextStyle(fontSize: isMobile ? 18 : 22, fontWeight: FontWeight.bold, color: color)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ✅ แก้ไข Widget การ์ดแสดงข้อมูลผู้ใช้
  Widget _buildUserCard(Map user, bool isMobile) {
    bool isAdmin = (user['role'] ?? '').toString().toLowerCase() == 'admin';

    return Container(
      margin: const EdgeInsets.only(bottom: 15),
      padding: const EdgeInsets.all(5),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.02), blurRadius: 5)],
      ),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 15, vertical: 5),
        leading: CircleAvatar(
          backgroundColor: isAdmin ? primaryRed.withOpacity(0.1) : Colors.blue.withOpacity(0.1),
          child: Icon(isAdmin ? Icons.admin_panel_settings_rounded : Icons.person, color: isAdmin ? primaryRed : Colors.blue),
        ),
        title: Text(user['name'] ?? "ไม่ระบุชื่อ", style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
        subtitle: Text(isMobile ? "Role: ${user['role']}" : "@${user['username']} | Role: ${user['role'].toString().toUpperCase()}", style: const TextStyle(fontSize: 12)),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            _circleActionBtn(Icons.edit_rounded, Colors.blue, () => _showUserDialog(user)),
            const SizedBox(width: 5),
            _circleActionBtn(Icons.delete_outline_rounded, Colors.red, () => _deleteUser(user['customer_id'].toString())),
          ],
        ),
      ),
    );
  }

  Widget _circleActionBtn(IconData icon, Color color, VoidCallback onTap) {
    return InkWell(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(color: color.withOpacity(0.1), shape: BoxShape.circle),
        child: Icon(icon, color: color, size: 18),
      ),
    );
  }

  // --- ส่วนของ Dialog สำหรับเพิ่ม/แก้ไขข้อมูล ---
  void _showUserDialog(Map? user) {
    final nameCtrl = TextEditingController(text: user?['name']?.toString() ?? "");
    final userCtrl = TextEditingController(text: user?['username']?.toString() ?? "");
    final phoneCtrl = TextEditingController(text: user?['phone']?.toString() ?? "");
    final passCtrl = TextEditingController(); 
    String selectedRole = (user?['role'] ?? 'user').toString().toLowerCase();

    showDialog(
      context: context,
      builder: (context) {
        double width = MediaQuery.of(context).size.width;
        return StatefulBuilder(
          builder: (context, setDialogState) => AlertDialog(
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
            title: Text(user == null ? "เพิ่มข้อมูลสมาชิก" : "แก้ไขข้อมูลสมาชิก"),
            content: SizedBox(
              width: width > 500 ? 400 : width * 0.9,
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    _buildTextField(nameCtrl, "ชื่อ-นามสกุล", Icons.person_outline),
                    const SizedBox(height: 15),
                    _buildTextField(userCtrl, "Username", Icons.alternate_email),
                    const SizedBox(height: 15),
                    _buildTextField(phoneCtrl, "เบอร์โทรศัพท์", Icons.phone_android_outlined, isNumber: true),
                    const SizedBox(height: 15),
                    _buildTextField(passCtrl, "รหัสผ่าน", Icons.lock_outline, isPassword: true),
                    const SizedBox(height: 20),
                    Row(
                      children: [
                        const Text("ระดับผู้ใช้: ", style: TextStyle(fontWeight: FontWeight.bold)),
                        _roleOption("User", selectedRole == "user", () => setDialogState(() => selectedRole = "user")),
                        const SizedBox(width: 10),
                        _roleOption("Admin", selectedRole == "admin", () => setDialogState(() => selectedRole = "admin")),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            actions: [
              TextButton(onPressed: () => Navigator.pop(context), child: const Text("ยกเลิก")),
              ElevatedButton(
                onPressed: () => _saveUser({
                  "customer_id": user?['customer_id']?.toString() ?? "",
                  "name": nameCtrl.text,
                  "username": userCtrl.text,
                  "phone": phoneCtrl.text,
                  "password": passCtrl.text,
                  "role": selectedRole,
                }),
                style: ElevatedButton.styleFrom(backgroundColor: primaryRed, foregroundColor: Colors.white),
                child: const Text("บันทึกข้อมูล"),
              ),
            ],
          ),
        );
      }
    );
  }

  Widget _buildTextField(TextEditingController ctrl, String label, IconData icon, {bool isNumber = false, bool isPassword = false}) {
    return TextField(
      controller: ctrl,
      obscureText: isPassword,
      keyboardType: isNumber ? TextInputType.number : TextInputType.text,
      decoration: InputDecoration(
        labelText: label,
        prefixIcon: Icon(icon, color: primaryRed),
        filled: true,
        fillColor: bgGrey,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(15), borderSide: BorderSide.none),
      ),
    );
  }

  Widget _roleOption(String label, bool isSelected, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 8),
        decoration: BoxDecoration(
          color: isSelected ? primaryRed : Colors.grey[200],
          borderRadius: BorderRadius.circular(10),
        ),
        child: Text(label, style: TextStyle(color: isSelected ? Colors.white : Colors.black87, fontWeight: FontWeight.bold)),
      ),
    );
  }
}