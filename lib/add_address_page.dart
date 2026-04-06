import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

class AddAddressPage extends StatefulWidget {
  final String userId; // ✅ 1. เพิ่มตัวแปรรับค่า ID ของคนที่ล็อกอินอยู่
  
  // ✅ 2. บังคับให้ตอนเปิดหน้านี้ ต้องส่ง userId มาด้วย
  const AddAddressPage({super.key, required this.userId}); 

  @override
  State<AddAddressPage> createState() => _AddAddressPageState();
}

class _AddAddressPageState extends State<AddAddressPage> {
  final TextEditingController _addressController = TextEditingController();
  final TextEditingController _phoneController = TextEditingController();

  Future<void> saveAddress() async {
    // เช็คว่ากรอกข้อมูลครบรึยัง
    if (_addressController.text.isEmpty || _phoneController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("กรุณากรอกข้อมูลให้ครบ"), backgroundColor: Colors.red)
      );
      return;
    }

    try {
      print("🚀 กำลังส่งที่อยู่ไปเซฟ... (User ID: ${widget.userId})");
      
      var url = Uri.parse("http://localhost/flutter_project_food/php_api/save_address.php");
      
      // ✅ 3. แก้ไขการส่งข้อมูลให้ถูกต้อง และเปลี่ยน ID ให้ใช้ตัวแปร
      var res = await http.post(url, body: {
        "customer_id": widget.userId, // เลิกล็อคเลข 1 แล้วเว้ย!
        "address": _addressController.text,
        "phone": _phoneController.text,
      });

      print("🔥 คำตอบจาก PHP (Save Address): ${res.body}"); // แฉ Error

      var data = json.decode(res.body);
      
      if (data['status'] == 'success') {
        if (mounted) {
          // ถ้าเซฟสำเร็จ ให้ปิดหน้านี้และส่งค่า true กลับไปหน้า Checkout
          Navigator.pop(context, true); 
        }
      } else {
        // ถ้า PHP ตอบมาว่า Error ให้โชว์แถบสีแดงด่าเลย
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text("เซฟไม่สำเร็จ: ${data['message']}"), backgroundColor: Colors.red)
          );
        }
      }
    } catch (e) {
      print("❌ แครชพังยับ (Save Address): $e");
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Error เซิร์ฟเวอร์: $e"), backgroundColor: Colors.red)
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFFFDE7), // 🟡 พื้นหลังเหลืองนวลเข้าเซ็ต
      appBar: AppBar(
        title: const Text("เพิ่มที่อยู่ใหม่", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
        backgroundColor: Colors.red, 
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios, color: Colors.white), 
          onPressed: () => Navigator.pop(context)
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(25),
        child: Column(
          children: [
            const SizedBox(height: 20),
            const Icon(Icons.location_on, size: 80, color: Colors.red),
            const SizedBox(height: 20),
            TextField(
              controller: _addressController,
              maxLines: 3,
              decoration: InputDecoration(
                labelText: "รายละเอียดที่อยู่จัดส่ง",
                hintText: "บ้านเลขที่, ถนน, แขวง, เขต...",
                filled: true,
                fillColor: Colors.white,
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(15)),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(15),
                  borderSide: const BorderSide(color: Colors.red, width: 2)
                ),
              ),
            ),
            const SizedBox(height: 20),
            TextField(
              controller: _phoneController,
              keyboardType: TextInputType.phone,
              decoration: InputDecoration(
                labelText: "เบอร์โทรศัพท์ผู้รับ",
                prefixIcon: const Icon(Icons.phone),
                filled: true,
                fillColor: Colors.white,
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(15)),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(15),
                  borderSide: const BorderSide(color: Colors.red, width: 2)
                ),
              ),
            ),
            const SizedBox(height: 40),
            SizedBox(
              width: double.infinity,
              height: 55,
              child: ElevatedButton(
                onPressed: saveAddress,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.orange, 
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                  elevation: 5,
                ),
                child: const Text("บันทึกที่อยู่", style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)),
              ),
            )
          ],
        ),
      ),
    );
  }
}