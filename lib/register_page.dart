import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

class RegisterPage extends StatefulWidget {
  const RegisterPage({super.key});

  @override
  State<RegisterPage> createState() => _RegisterPageState();
}

class _RegisterPageState extends State<RegisterPage> {
  final nameController = TextEditingController();
  final phoneController = TextEditingController(); // ✅ เพิ่มตัวแปรเบอร์โทร
  final userController = TextEditingController();
  final passController = TextEditingController();

  void _showStatusDialog(String title, String message, bool isSuccess) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(isSuccess ? Icons.check_circle : Icons.error, color: isSuccess ? Colors.green : Colors.red, size: 60),
            const SizedBox(height: 15),
            Text(title, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
            const SizedBox(height: 10),
            Text(message, textAlign: TextAlign.center),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              if (isSuccess) Navigator.pop(context);
            },
            child: Text("ตกลง", style: TextStyle(color: isSuccess ? Colors.green : Colors.red, fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }

  Future<void> register() async {
    // ✅ เช็คข้อมูลให้ครบ 4 ช่อง
    if (nameController.text.isEmpty || phoneController.text.isEmpty || userController.text.isEmpty || passController.text.isEmpty) {
      _showStatusDialog("ข้อมูลไม่ครบ", "กรุณากรอกข้อมูลให้ครบทุกช่อง", false);
      return;
    }
    try {
      var url = Uri.parse("http://localhost/flutter_project_food/php_api/register.php");
      var res = await http.post(url, body: {
        "name": nameController.text,
        "phone": phoneController.text, 
        "username": userController.text,
        "password": passController.text,
      });
      var data = jsonDecode(res.body);
      if (data['status'] == "success") {
        _showStatusDialog("สำเร็จ!", "สมัครสมาชิกเรียบร้อยแล้ว", true);
      } else {
        _showStatusDialog("สมัครไม่สำเร็จ", data['message'] ?? "เกิดข้อผิดพลาด", false);
      }
    } catch (e) {
      _showStatusDialog("ผิดพลาด", "เชื่อมต่อเซิร์ฟเวอร์ไม่ได้: $e", false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFFB74D),
      body: Center(
        child: SingleChildScrollView(
          child: Container(
            constraints: const BoxConstraints(maxWidth: 400),
            margin: const EdgeInsets.symmetric(horizontal: 30, vertical: 20),
            decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(30)),
            child: Padding(
              padding: const EdgeInsets.all(30),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text("สมัครสมาชิก", style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 10),
                  const Text("สร้างบัญชีใหม่เพื่อเริ่มใช้งาน", style: TextStyle(color: Colors.grey)),
                  const SizedBox(height: 30), 
                  _buildInput(nameController, "ชื่อ-นามสกุล", Icons.person_outline),
                  const SizedBox(height: 15),
                  // ✅ เพิ่มช่องกรอกเบอร์โทรตรงนี้
                  _buildInput(phoneController, "เบอร์โทรศัพท์", Icons.phone),
                  const SizedBox(height: 15),
                  _buildInput(userController, "Username", Icons.account_circle_outlined),
                  const SizedBox(height: 15),
                  _buildInput(passController, "Password", Icons.lock_outline, isPass: true),
                  const SizedBox(height: 30),
                  ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.red,
                      minimumSize: const Size(double.infinity, 55),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                    ),
                    onPressed: register,
                    child: const Text("ยืนยันการสมัคร", style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)),
                  ),
                  TextButton(
                    onPressed: () => Navigator.pop(context),
                    child: const Text("มีบัญชีแล้ว? เข้าสู่ระบบ", style: TextStyle(color: Colors.red)),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildInput(TextEditingController ctrl, String hint, IconData icon, {bool isPass = false}) {
    return TextField(
      controller: ctrl,
      obscureText: isPass,
      decoration: InputDecoration(
        prefixIcon: Icon(icon, color: Colors.red),
        hintText: hint,
        filled: true,
        fillColor: Colors.grey[50],
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(15), borderSide: BorderSide.none),
      ),
    );
  }
}