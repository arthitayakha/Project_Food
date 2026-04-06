import 'package:flutter/material.dart';
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:lottie/lottie.dart'; // ✅ อนิเมชั่นมาครบ
import 'home_page.dart';
import 'admin_page.dart';
import 'register_page.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final userController = TextEditingController();
  final passController = TextEditingController();
  final PageController _pageController = PageController();
  
  int _currentPage = 0; 
  bool _isObscure = true;

  final List<Map<String, String>> onboardingData = [
    {
      "title": "ค้นหาเมนูสุดโปรด",
      "desc": "สัมผัสความอร่อยที่หลากหลาย คัดสรรมาเพื่อคุณโดยเฉพาะ", 
      "lottie": "assets/lottie/Food.json",
    },
    {
      "title": "จัดส่ง ไวทันใจ",
      "desc": "เราพร้อมส่งความอร่อยถึงมือคุณอย่างรวดเร็วและปลอดภัย", 
      "lottie": "assets/lottie/Delivery Riding.json",
    },
    {
      "title": "จ่ายง่าย ปลอดภัย",
      "desc": "รองรับการชำระเงินหลายรูปแบบ มั่นใจได้ในทุกออเดอร์", 
      "lottie": "assets/lottie/success confetti.json",
    },
  ];


  void _showStatusDialog(String title, String message, bool isSuccess) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              isSuccess ? Icons.check_circle : Icons.error,
              color: isSuccess ? Colors.green : Colors.red,
              size: 60,
            ),
            const SizedBox(height: 15),
            Text(title, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
            const SizedBox(height: 10),
            Text(message, textAlign: TextAlign.center),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("ตกลง", style: TextStyle(color: Colors.red, fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }

  Future<void> login() async {
    try {
      var url = Uri.parse("http://localhost/flutter_project_food/php_api/login.php");
      var res = await http.post(url, body: {
        "username": userController.text,
        "password": passController.text
      });
      
      var data = jsonDecode(res.body);

      if (data["status"] == "success") {
        String realUserId = data["customer_id"]?.toString() ?? data["id"]?.toString() ?? "";
        
        if (data["role"] == "admin") {
          Navigator.pushReplacement(context, MaterialPageRoute(
            builder: (_) => AdminPage(adminName: data["name"] ?? "Admin")
          ));
        } else {
          Navigator.pushReplacement(context, MaterialPageRoute(
            builder: (_) => MenuListPage(userId: realUserId, userName: data["name"] ?? "User")
          ));
        }
      } else {
        _showStatusDialog("ล้มเหลว", "ชื่อผู้ใช้หรือรหัสผ่านไม่ถูกต้อง", false);
      }
    } catch (e) {
      _showStatusDialog("ผิดพลาด", "การเชื่อมต่อล้มเหลว: $e", false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFFFFB74D), Color(0xFFFF8A65)],
          ),
        ),
        child: PageView.builder(
          controller: _pageController,
          itemCount: 4, // 3 หน้า Onboarding + 1 หน้า Login
          onPageChanged: (index) => setState(() { _currentPage = index; }),
          itemBuilder: (context, index) {
            if (index < 3) return _buildOnboardingPage(index);
            return _buildLoginForm();
          },
        ),
      ),
    );
  }

  // ส่วนของหน้าสไลด์ Onboarding
  Widget _buildOnboardingPage(int index) {
    return Center(
      child: Container(
        constraints: const BoxConstraints(maxWidth: 400),
        margin: const EdgeInsets.all(30),
        padding: const EdgeInsets.all(30),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(30),
          boxShadow: const [BoxShadow(color: Colors.black12, blurRadius: 20)],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Lottie.asset(onboardingData[index]['lottie']!, height: 220, fit: BoxFit.contain),
            const SizedBox(height: 20),
            Text(onboardingData[index]['title']!, style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
            const SizedBox(height: 10),
            Text(onboardingData[index]['desc']!, textAlign: TextAlign.center, style: const TextStyle(color: Colors.grey)),
            const SizedBox(height: 30),
            _buildNavigationRow(),
          ],
        ),
      ),
    );
  }


  Widget _buildLoginForm() {
    return Center(
      child: Container(
        constraints: const BoxConstraints(maxWidth: 400),
        margin: const EdgeInsets.symmetric(horizontal: 30),
        padding: const EdgeInsets.all(35),
        decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(30)),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text("FastFood Hub", style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold)),
            const SizedBox(height: 25),
            _buildInput(userController, "Username", Icons.person_outline),
            const SizedBox(height: 15),
            _buildInput(passController, "Password", Icons.lock_outline, isPass: true),
            const SizedBox(height: 30),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.red,
                minimumSize: const Size(double.infinity, 55),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
              ),
              onPressed: login,
              child: const Text("Log In", style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)),
            ),
            TextButton(
              onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (c) => const RegisterPage())),
              child: const Text("สมัครสมาชิก", style: TextStyle(color: Colors.red)),
            )
          ],
        ),
      ),
    );
  }

  Widget _buildNavigationRow() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        _currentPage > 0 ? IconButton(
          icon: const Icon(Icons.arrow_back_ios),
          onPressed: () => _pageController.previousPage(duration: const Duration(milliseconds: 500), curve: Curves.ease),
        ) : const SizedBox(width: 48),
        ElevatedButton(
          style: ElevatedButton.styleFrom(backgroundColor: Colors.red, shape: const CircleBorder(), padding: const EdgeInsets.all(15)),
          onPressed: () => _pageController.nextPage(duration: const Duration(milliseconds: 500), curve: Curves.ease),
          child: const Icon(Icons.arrow_forward_ios, color: Colors.white, size: 20),
        ),
      ],
    );
  }

  Widget _buildInput(TextEditingController ctrl, String hint, IconData icon, {bool isPass = false}) {
    return TextField(
      controller: ctrl,
      obscureText: isPass && _isObscure,
      decoration: InputDecoration(
        prefixIcon: Icon(icon, color: Colors.red),
        suffixIcon: isPass ? IconButton(
          icon: Icon(_isObscure ? Icons.visibility_off : Icons.visibility),
          onPressed: () => setState(() => _isObscure = !_isObscure),
        ) : null,
        hintText: hint,
        filled: true,
        fillColor: const Color(0xFFF8F9FA),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(15), borderSide: BorderSide.none),
      ),
    );
  }
}