import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'dart:io'; // สำหรับมือถือ
import 'package:flutter/foundation.dart' show kIsWeb; // ✅ เพิ่มตัวนี้สำหรับเช็คว่าเป็น Web หรือไม่
import 'package:image_picker/image_picker.dart';
import 'history_page.dart';

class CheckoutPage extends StatefulWidget {
  final double totalPrice;
  final String userId;
  final String userName;
  final List cartItems;

  const CheckoutPage({
    super.key,
    required this.totalPrice,
    required this.userId,
    required this.userName,
    required this.cartItems,
  });

  @override
  State<CheckoutPage> createState() => _CheckoutPageState();
}

class _CheckoutPageState extends State<CheckoutPage> {
  List addresses = [];
  String? selectedAddressId;
  String selectedPayment = "เงินสด";
  bool isLoading = true;

  static const Color appMainColor = Color(0xFFD32F2F);
  static const Color appBgColor = Color(0xFFFBFBFB);

  // --- ตัวแปรสำหรับสลิป ---
  XFile? _slipFile; // ✅ เปลี่ยนจาก File เป็น XFile เพื่อให้รองรับ Web
  final ImagePicker _picker = ImagePicker();

  @override
  void initState() {
    super.initState();
    fetchAddresses();
  }

  Future<void> fetchAddresses() async {
    try {
      final url = "http://localhost/flutter_project_food/php_api/get_addresses.php?customer_id=${widget.userId}";
      final res = await http.get(Uri.parse(url));
      if (res.statusCode == 200) {
        if (mounted) {
          setState(() {
            addresses = json.decode(res.body);
            if (addresses.isNotEmpty) selectedAddressId = addresses[0]['address_id'].toString();
            isLoading = false;
          });
        }
      }
    } catch (e) {
      if (mounted) setState(() => isLoading = false);
    }
  }

  // --- ฟังก์ชันเลือกรูปสลิป ---
  Future<void> _pickImage() async {
    try {
      final XFile? pickedFile = await _picker.pickImage(source: ImageSource.gallery);
      if (pickedFile != null) {
        setState(() {
          _slipFile = pickedFile; // ✅ เก็บเป็น XFile
        });
        Navigator.pop(context);
        _showPromptPayDialog();
      }
    } catch (e) {
      debugPrint("Error picking image: $e");
    }
  }

  // --- Dialog ชำระเงิน ---
  void _showPromptPayDialog() {
    const String myQrImage = "1.png";
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.qr_code_scanner, size: 50, color: Colors.blue),
              const SizedBox(height: 10),
              const Text("ชำระเงินผ่าน PromptPay", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
              const SizedBox(height: 20),
              ClipRRect(
                borderRadius: BorderRadius.circular(20),
                child: Image.network(
                  "http://localhost/flutter_project_food/php_api/images/$myQrImage",
                  width: 200,
                  height: 200,
                  fit: BoxFit.cover,
                  errorBuilder: (context, error, stackTrace) => const Icon(Icons.broken_image, size: 100, color: Colors.grey),
                ),
              ),
              const SizedBox(height: 20),
              Text("ยอดชำระ: ฿${widget.totalPrice.toStringAsFixed(2)}",
                  style: const TextStyle(fontSize: 24, color: Colors.red, fontWeight: FontWeight.bold)),
              const Divider(height: 30),
              
              // ✅ ดักการโชว์รูปบน Web และ Mobile
              _slipFile != null
                  ? Column(
                      children: [
                        const Text("สลิปที่เลือก:", style: TextStyle(fontWeight: FontWeight.bold)),
                        const SizedBox(height: 5),
                        ClipRRect(
                          borderRadius: BorderRadius.circular(10),
                          child: kIsWeb 
                              // ถ้าเปิดบนเว็บ ให้โชว์ด้วย Image.network (เพราะ picker จะแปลงเป็น Blob URL ให้)
                              ? Image.network(_slipFile!.path, width: 120, height: 120, fit: BoxFit.cover)
                              // ถ้าเปิดบนมือถือ ค่อยใช้ Image.file ตามปกติ
                              : Image.file(File(_slipFile!.path), width: 120, height: 120, fit: BoxFit.cover),
                        ),
                      ],
                    )
                  : const Text("ยังไม่ได้แนบสลิปโอนเงิน", style: TextStyle(color: Colors.red)),
              
              const SizedBox(height: 10),
              OutlinedButton.icon(
                onPressed: _pickImage,
                icon: const Icon(Icons.upload_file),
                label: const Text("เลือกรูปสลิป"),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text("ยกเลิก")),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
                backgroundColor: Colors.blue, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10))),
            onPressed: () {
              if (_slipFile == null) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text("กรุณาแนบรูปสลิปก่อนกดยืนยัน"), backgroundColor: Colors.red),
                );
                return;
              }
              Navigator.pop(context);
              placeOrder();
            },
            child: const Text("ฉันโอนเงินแล้ว", style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  void _showSuccessDialog() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(25)),
        content: const Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.check_circle, color: Colors.green, size: 80),
            SizedBox(height: 20),
            Text("สั่งซื้อสำเร็จ!", style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
            SizedBox(height: 10),
            Text("รายการถูกส่งไปที่ครัวเรียบร้อยแล้ว", style: TextStyle(color: Colors.grey)),
          ],
        ),
        actions: [
          Center(
            child: ElevatedButton(
              style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.green, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15))),
              onPressed: () {
                Navigator.pushAndRemoveUntil(
                  context,
                  MaterialPageRoute(builder: (c) => HistoryPage(userId: widget.userId)),
                  (route) => route.isFirst, 
                );
              },
              child: const Padding(
                  padding: EdgeInsets.symmetric(horizontal: 30),
                  child: Text("ตกลง", style: TextStyle(color: Colors.white))),
            ),
          ),
        ],
      ),
    );
  }

  // --- แก้ไขการอัปโหลดไฟล์ให้รองรับ Web ด้วย MultipartRequest ---
  Future<void> placeOrder() async {
    if (selectedAddressId == null && addresses.isEmpty) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text("กรุณาเพิ่มที่อยู่จัดส่ง"), backgroundColor: Colors.red));
      }
      return;
    }

    setState(() => isLoading = true);

    try {
      final url = Uri.parse("http://localhost/flutter_project_food/php_api/create_order.php");
      var request = http.MultipartRequest("POST", url);

      request.fields['customer_id'] = widget.userId;
      request.fields['address_id'] = selectedAddressId ?? "";
      request.fields['total_price'] = widget.totalPrice.toString();
      request.fields['payment_method'] = selectedPayment;
      request.fields['status'] = "Pending";
      request.fields['items'] = jsonEncode(widget.cartItems);

      // ✅ อัปโหลดรูปสลิป
      if (selectedPayment == "พร้อมเพย์" && _slipFile != null) {
        if (kIsWeb) {
          // กรณีรันบนเว็บ (ต้องอ่านไฟล์เป็น bytes)
          var bytes = await _slipFile!.readAsBytes();
          var pic = http.MultipartFile.fromBytes('slip_image', bytes, filename: _slipFile!.name);
          request.files.add(pic);
        } else {
          // กรณีรันบนมือถือ (ใช้ Path ได้ตามปกติ)
          var pic = await http.MultipartFile.fromPath('slip_image', _slipFile!.path);
          request.files.add(pic);
        }
      }

      var streamedResponse = await request.send();
      var response = await http.Response.fromStream(streamedResponse);
      var data = jsonDecode(response.body);

      if (data['status'] == 'success') {
        _showSuccessDialog();
      } else {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text("Error: ${data['message']}"), backgroundColor: Colors.red));
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text("การเชื่อมต่อล้มเหลว: $e"), backgroundColor: Colors.red));
      }
    } finally {
      if (mounted) setState(() => isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: appBgColor,
      appBar: AppBar(
        backgroundColor: appMainColor,
        elevation: 0,
        centerTitle: true,
        leading: IconButton(
            icon: const Icon(Icons.arrow_back_ios_new, color: Colors.white, size: 20),
            onPressed: () => Navigator.pop(context)),
        title: const Text("Confirm Order", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
      ),
      body: isLoading
          ? const Center(child: CircularProgressIndicator(color: appMainColor))
          : SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildSectionHeader("Delivery Address", onAdd: () async {
                    final res = await Navigator.push(
                        context, MaterialPageRoute(builder: (c) => AddAddressPage(userId: widget.userId)));
                    if (res == true) fetchAddresses();
                  }),
                  const SizedBox(height: 10),
                  if (addresses.isEmpty)
                    const Text("ยังไม่มีที่อยู่จัดส่ง กรุณาเพิ่มที่อยู่ใหม่",
                        style: TextStyle(color: Colors.red, fontStyle: FontStyle.italic))
                  else
                    ...addresses.map((addr) => _buildAddressCard(addr)),
                  const SizedBox(height: 30),
                  _buildSectionHeader("Payment Method"),
                  const SizedBox(height: 10),
                  _buildPaymentOption("Cash", Icons.money_rounded),
                  _buildPaymentOption("PromptPay", Icons.qr_code_rounded),
                  const SizedBox(height: 40),
                  _buildSummaryCard(),
                  const SizedBox(height: 40),
                  _buildOrderButton(),
                ],
              ),
            ),
    );
  }

  Widget _buildSectionHeader(String title, {VoidCallback? onAdd}) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(title, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.black87)),
        if (onAdd != null)
          TextButton(
              onPressed: onAdd,
              child: const Text("Add New +", style: TextStyle(color: appMainColor, fontWeight: FontWeight.bold))),
      ],
    );
  }

  Widget _buildAddressCard(Map addr) {
    bool isSelected = selectedAddressId == addr['address_id'].toString();
    return GestureDetector(
      onTap: () => setState(() => selectedAddressId = addr['address_id'].toString()),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        margin: const EdgeInsets.only(bottom: 15),
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: isSelected ? appMainColor : Colors.transparent, width: 2),
          boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.04), blurRadius: 10, offset: const Offset(0, 4))],
        ),
        child: Row(
          children: [
            Icon(isSelected ? Icons.location_on : Icons.location_on_outlined,
                color: isSelected ? appMainColor : Colors.grey),
            const SizedBox(width: 15),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(addr['address'],
                      style: TextStyle(fontWeight: isSelected ? FontWeight.bold : FontWeight.normal, fontSize: 15)),
                  const SizedBox(height: 4),
                  Text("Tel: ${addr['phone']}", style: const TextStyle(fontSize: 12, color: Colors.grey)),
                ],
              ),
            ),
            if (isSelected) const Icon(Icons.check_circle, color: appMainColor, size: 22),
          ],
        ),
      ),
    );
  }

  Widget _buildPaymentOption(String title, IconData icon) {
    bool isSelected = selectedPayment == (title == "Cash" ? "เงินสด" : "พร้อมเพย์");
    String value = title == "Cash" ? "เงินสด" : "พร้อมเพย์";
    return GestureDetector(
      onTap: () => setState(() {
        selectedPayment = value;
        if (selectedPayment != "พร้อมเพย์") _slipFile = null;
      }),
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 15),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(15),
          boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.02), blurRadius: 5)],
        ),
        child: Row(
          children: [
            Icon(icon, color: isSelected ? appMainColor : Colors.grey),
            const SizedBox(width: 15),
            Text(title, style: TextStyle(fontWeight: isSelected ? FontWeight.bold : FontWeight.normal, fontSize: 16)),
            const Spacer(),
            Radio(
              value: value,
              groupValue: selectedPayment,
              activeColor: appMainColor,
              onChanged: (v) {
                setState(() {
                  selectedPayment = v.toString();
                  if (selectedPayment != "พร้อมเพย์") _slipFile = null;
                });
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSummaryCard() {
    return Container(
      padding: const EdgeInsets.all(25),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(25),
        border: Border.all(color: Colors.orange.withOpacity(0.1)),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.03), blurRadius: 15)],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          const Text("Total Payment", style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.grey)),
          Text("฿${widget.totalPrice.toStringAsFixed(2)}",
              style: const TextStyle(fontSize: 28, color: appMainColor, fontWeight: FontWeight.w900)),
        ],
      ),
    );
  }

  Widget _buildOrderButton() {
    return SizedBox(
      width: double.infinity,
      height: 60,
      child: ElevatedButton(
        style: ElevatedButton.styleFrom(
          backgroundColor: Colors.orange[600],
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          elevation: 0,
        ),
        onPressed: () => selectedPayment == "พร้อมเพย์" ? _showPromptPayDialog() : placeOrder(),
        child:
            const Text("Place Order Now", style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)),
      ),
    );
  }
}

// ส่วนของ AddAddressPage คงเดิมไม่เปลี่ยนแปลง...
class AddAddressPage extends StatefulWidget {
  final String userId;
  const AddAddressPage({super.key, required this.userId});

  @override
  State<AddAddressPage> createState() => _AddAddressPageState();
}

class _AddAddressPageState extends State<AddAddressPage> {
  final TextEditingController _addressController = TextEditingController();
  final TextEditingController _phoneController = TextEditingController();

  Future<void> saveAddress() async {
    if (_addressController.text.isEmpty || _phoneController.text.isEmpty) {
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text("กรุณากรอกข้อมูลให้ครบถ้วน!"), backgroundColor: Colors.red));
      return;
    }

    try {
      var res = await http.post(Uri.parse("http://localhost/flutter_project_food/php_api/save_address.php"), body: {
        "customer_id": widget.userId,
        "address": _addressController.text,
        "phone": _phoneController.text
      });
      var data = json.decode(res.body);
      if (data['status'] == 'success') {
        if (mounted) Navigator.pop(context, true);
      }
    } catch (e) {
      debugPrint("Error Save Address: $e");
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFFFDE7),
      appBar: AppBar(
        title: const Text("เพิ่มที่อยู่ใหม่", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
        backgroundColor: Colors.red,
        elevation: 0,
        leading: IconButton(
            icon: const Icon(Icons.arrow_back_ios, color: Colors.white), onPressed: () => Navigator.pop(context)),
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
                filled: true,
                fillColor: Colors.white,
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(15)),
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
                ),
                child: const Text("บันทึกที่อยู่",
                    style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)),
              ),
            )
          ],
        ),
      ),
    );
  }
}