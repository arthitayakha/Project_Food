import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'admin_sidebar.dart';

class ManageExtraPage extends StatefulWidget {
  const ManageExtraPage({super.key});

  @override
  State<ManageExtraPage> createState() => _ManageExtraPageState();
}

class _ManageExtraPageState extends State<ManageExtraPage> {
  static const Color primaryRed = Color(0xFFD32F2F);
  static const Color bgGrey = Color(0xFFF8F9FA);

  String currentTab = "Category"; 
  List dataList = [];
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    fetchData();
  }

  Future<void> fetchData() async {
    setState(() => isLoading = true);
    String url = currentTab == "Category" 
        ? "http://localhost/flutter_project_food/php_api/get_categories.php"
        : "http://localhost/flutter_project_food/php_api/get_toppings.php";

    try {
      final res = await http.get(Uri.parse(url));
      if (res.statusCode == 200 && mounted) {
        setState(() {
          dataList = json.decode(res.body);
          isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) setState(() { dataList = []; isLoading = false; });
    }
  }

  Future<void> _saveData(String? id, String name) async {
    String url = currentTab == "Category"
        ? "http://localhost/flutter_project_food/php_api/save_category.php"
        : "http://localhost/flutter_project_food/php_api/save_topping.php";

    Map<String, String> body = currentTab == "Category"
        ? {"category_id": id ?? "", "category_name": name}
        : {"option_id": id ?? "", "option_name": name};

    try {
      await http.post(Uri.parse(url), body: body);
      fetchData();
    } catch (e) {
      debugPrint("Save Error: $e");
    }
  }

  // ✅ แก้ไขส่วนนี้: เพิ่มการเช็ค Response จาก PHP และแสดงแจ้งเตือน (SnackBar)
  Future<void> _deleteData(String id) async {
    String url = currentTab == "Category"
        ? "http://localhost/flutter_project_food/php_api/delete_category.php"
        : "http://localhost/flutter_project_food/php_api/delete_topping.php";

    Map<String, String> body = currentTab == "Category"
        ? {"category_id": id} : {"option_id": id};

    try {
      final res = await http.post(Uri.parse(url), body: body);
      final data = json.decode(res.body);

      if (data['status'] == 'success') {
        // ถ้าลบสำเร็จ แจ้งสีเขียว และดึงข้อมูลใหม่
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text("ลบข้อมูลสำเร็จ!"), backgroundColor: Colors.green),
          );
        }
        fetchData();
      } else {
        // ❌ ถ้าลบไม่สำเร็จ (เช่น ติดเมนูค้างอยู่) แจ้งสีแดง พร้อมข้อความจาก PHP
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(data['message'] ?? "เกิดข้อผิดพลาดในการลบ"), backgroundColor: Colors.red),
          );
        }
      }
    } catch (e) {
      debugPrint("Delete Error: $e");
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("เชื่อมต่อเซิร์ฟเวอร์ล้มเหลว"), backgroundColor: Colors.red),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: bgGrey,
      body: Row(
        children: [
          const AdminSidebar(currentRoute: 'Extra'),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.all(30),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text("จัดการ${currentTab == "Category" ? "หมวดหมู่" : "ท็อปปิ้ง"}", 
                  style: const TextStyle(fontSize: 32, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 25),
                  Center(child: _buildToggleButtons()),
                  const SizedBox(height: 30),
                  _buildHeader(),
                  const SizedBox(height: 20),
                  Expanded(
                    child: isLoading
                        ? const Center(child: CircularProgressIndicator(color: primaryRed))
                        : dataList.isEmpty 
                          ? const Center(child: Text("ไม่พบข้อมูลในระบบ"))
                          : ListView.builder(
                              itemCount: dataList.length,
                              itemBuilder: (context, i) => _buildItemCard(dataList[i]),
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

  Widget _buildToggleButtons() {
    return Container(
      padding: const EdgeInsets.all(5),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(35)),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          _navBtn("Category", "หมวดหมู่สินค้า"),
          _navBtn("Topping", "ท็อปปิ้ง / ตัวเลือกเสริม"),
        ],
      ),
    );
  }

  Widget _navBtn(String id, String label) {
    bool isSel = currentTab == id;
    return GestureDetector(
      onTap: () { setState(() => currentTab = id); fetchData(); },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 25, vertical: 12),
        decoration: BoxDecoration(color: isSel ? primaryRed : Colors.transparent, borderRadius: BorderRadius.circular(30)),
        child: Text(label, style: TextStyle(color: isSel ? Colors.white : Colors.grey, fontWeight: FontWeight.bold)),
      ),
    );
  }

  Widget _buildHeader() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text("จำนวนทั้งหมด (${dataList.length})", style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
        ElevatedButton.icon(
          onPressed: () => _showEditDialog(null),
          icon: const Icon(Icons.add),
          label: Text("เพิ่ม${currentTab == "Category" ? "หมวดหมู่" : "หัวข้อท็อปปิ้ง"}"),
          style: ElevatedButton.styleFrom(backgroundColor: Colors.green, foregroundColor: Colors.white),
        ),
      ],
    );
  }

  Widget _buildItemCard(Map item) {
    String idKey = currentTab == "Category" ? 'category_id' : 'option_id';
    String nameKey = currentTab == "Category" ? 'category_name' : 'option_name';
    
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(15)),
      child: ListTile(
        title: Text(item[nameKey]?.toString() ?? "ไม่มีชื่อ", style: const TextStyle(fontWeight: FontWeight.bold)),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [

            if (currentTab == "Topping")
              IconButton(
                icon: const Icon(Icons.settings_input_component_rounded, color: Colors.orange),
                onPressed: () => _showValuesDialog(item),
                tooltip: "จัดการค่าตัวเลือกย่อย",
              ),
            IconButton(icon: const Icon(Icons.edit, color: Colors.blue), onPressed: () => _showEditDialog(item)),
            IconButton(icon: const Icon(Icons.delete_outline, color: Colors.red), onPressed: () => _deleteData(item[idKey].toString())),
          ],
        ),
      ),
    );
  }

  void _showValuesDialog(Map option) {
    List values = [];
    bool isValLoading = true;
    final valNameCtrl = TextEditingController();
    final priceCtrl = TextEditingController(text: "0");

    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setST) {
          if (isValLoading) {
            http.get(Uri.parse("http://localhost/flutter_project_food/php_api/get_option_values.php?option_id=${option['option_id']}"))
                .then((res) => setST(() { values = json.decode(res.body); isValLoading = false; }));
          }

          return AlertDialog(
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
            title: Text("ตัวเลือกของ: ${option['option_name']}"),
            content: SizedBox(
              width: 450,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Row(
                    children: [
                      Expanded(child: TextField(controller: valNameCtrl, decoration: const InputDecoration(labelText: "ชื่อตัวเลือก (เช่น เผ็ดมาก)"))),
                      const SizedBox(width: 10),
                      SizedBox(width: 70, child: TextField(controller: priceCtrl, decoration: const InputDecoration(labelText: "ราคา"), keyboardType: TextInputType.number)),
                      IconButton(
                        icon: const Icon(Icons.add_circle, color: Colors.green, size: 30),
                        onPressed: () async {
                          if (valNameCtrl.text.isEmpty) return;
                          await http.post(Uri.parse("http://localhost/flutter_project_food/php_api/save_option_value.php"), body: {
                            "option_id": option['option_id'].toString(),
                            "value_name": valNameCtrl.text,
                            "extra_price": priceCtrl.text,
                          });
                          valNameCtrl.clear(); priceCtrl.text = "0";
                          setST(() => isValLoading = true); 
                        },
                      )
                    ],
                  ),
                  const Divider(height: 30),
                  SizedBox(
                    height: 250,
                    child: values.isEmpty && !isValLoading
                      ? const Center(child: Text("ยังไม่มีตัวเลือกย่อย"))
                      : ListView.builder(
                          itemCount: values.length,
                          itemBuilder: (c, i) => ListTile(
                            title: Text(values[i]['value_name']),
                            trailing: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text("+ ฿${values[i]['extra_price']}", style: const TextStyle(color: Colors.green, fontWeight: FontWeight.bold)),
                                IconButton(
                                  icon: const Icon(Icons.remove_circle_outline, color: Colors.red),
                                  onPressed: () async {
                                    await http.post(Uri.parse("http://localhost/flutter_project_food/php_api/delete_option_value.php"), body: {"value_id": values[i]['value_id'].toString()});
                                    setST(() => isValLoading = true);
                                  },
                                ),
                              ],
                            ),
                          ),
                        ),
                  ),
                ],
              ),
            ),
            actions: [TextButton(onPressed: () => Navigator.pop(context), child: const Text("ปิดหน้าต่าง"))],
          );
        },
      ),
    );
  }

  void _showEditDialog(Map? item) {
    String nameKey = currentTab == "Category" ? 'category_name' : 'option_name';
    String idKey = currentTab == "Category" ? 'category_id' : 'option_id';
    final ctrl = TextEditingController(text: item != null ? item[nameKey].toString() : "");

    showDialog(
      context: context,
      builder: (c) => AlertDialog(
        title: Text(item == null ? "เพิ่มข้อมูล" : "แก้ไขข้อมูล"),
        content: TextField(controller: ctrl, decoration: InputDecoration(labelText: "ชื่อ$currentTab")),
        actions: [
          TextButton(onPressed: () => Navigator.pop(c), child: const Text("ยกเลิก")),
          ElevatedButton(onPressed: () { _saveData(item?[idKey]?.toString(), ctrl.text); Navigator.pop(c); }, child: const Text("บันทึก")),
        ],
      ),
    );
  }
}