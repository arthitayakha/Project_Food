import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'admin_sidebar.dart'; 

class ManageMenuOptionsPage extends StatefulWidget {
  const ManageMenuOptionsPage({super.key});

  @override
  State<ManageMenuOptionsPage> createState() => _ManageMenuOptionsPageState();
}

class _ManageMenuOptionsPageState extends State<ManageMenuOptionsPage> {
  // --- กำหนดค่าสีและสไตล์กลาง ---
  static const Color primaryRed = Color(0xFFD32F2F);
  static const Color bgGrey = Color(0xFFF8F9FA);

  List menus = []; 
  List allOptions = []; 
  Map<int, bool> checkedStatus = {}; 
  int? selectedMenuId;
  String? selectedMenuName; 
  bool isInitialLoading = true; 
  bool isOptionsLoading = false; 

  @override
  void initState() {
    super.initState();
    fetchInitialData();
  }

  Future<void> fetchInitialData() async {
    try {
      final menuRes = await http.get(Uri.parse("http://localhost/flutter_project_food/php_api/get_menus.php"));
      final optRes = await http.get(Uri.parse("http://localhost/flutter_project_food/php_api/get_toppings.php"));
      
      if (mounted) {
        setState(() {
          menus = json.decode(menuRes.body);
          allOptions = json.decode(optRes.body);
          isInitialLoading = false;
        });
      }
    } catch (e) {
      debugPrint("Fetch Data Error: $e");
      if (mounted) setState(() => isInitialLoading = false);
    }
  }

  Future<void> fetchCurrentRelation(int menuId, String menuName) async {
    setState(() {
      selectedMenuId = menuId;
      selectedMenuName = menuName;
      isOptionsLoading = true;
      checkedStatus = {};
    });

    try {
      final res = await http.get(Uri.parse("http://localhost/flutter_project_food/php_api/get_menu_options.php?menu_id=$menuId"));
      List currentOpts = json.decode(res.body);
      
      Map<int, bool> tempStatus = {};
      for (var opt in allOptions) {
        int id = int.parse(opt['option_id'].toString());
        tempStatus[id] = currentOpts.any((item) => int.parse(item['option_id'].toString()) == id);
      }

      if (mounted) {
        setState(() {
          checkedStatus = tempStatus;
          isOptionsLoading = false;
        });
      }
    } catch (e) {
      debugPrint("Fetch Relation Error: $e");
      if (mounted) setState(() => isOptionsLoading = false);
    }
  }

  Future<void> _saveSettings() async {
    if (selectedMenuId == null) return;

    List<int> selectedIds = [];
    checkedStatus.forEach((id, isChecked) {
      if (isChecked) selectedIds.add(id);
    });

    try {
      final res = await http.post(
        Uri.parse("http://localhost/flutter_project_food/php_api/save_menu_options.php"),
        body: {
          "menu_id": selectedMenuId.toString(),
          "option_ids": json.encode(selectedIds), 
        },
      );

      if (res.statusCode == 200 && mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text("อัปเดตตัวเลือกเมนูสำเร็จ!", style: TextStyle(color: Colors.white)),
            backgroundColor: Colors.green,
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    } catch (e) {
      debugPrint("Save Error: $e");
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: bgGrey,

      body: Row(
        children: [
          const AdminSidebar(currentRoute: 'MenuOptions'), 
          

          Container(
            width: 350,
            decoration: const BoxDecoration(
              color: Colors.white,
              border: Border(right: BorderSide(color: Colors.black12, width: 0.5)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Padding(
                  padding: EdgeInsets.all(30),
                  child: Text("เลือกเมนูอาหาร", style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Colors.black87)),
                ),
                Expanded(
                  child: isInitialLoading
                      ? const Center(child: CircularProgressIndicator(color: primaryRed))
                      : ListView.builder(
                          padding: const EdgeInsets.symmetric(horizontal: 15),
                          itemCount: menus.length,
                          itemBuilder: (c, i) => _buildMenuCard(menus[i]),
                        ),
                ),
              ],
            ),
          ),

          Expanded(
            child: selectedMenuId == null 
              ? _buildEmptyState()
              : Padding(
                  padding: const EdgeInsets.all(50),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // หัวข้อหน้า
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text("ตั้งค่า Option ที่จะแสดงในเมนูนี้", style: const TextStyle(fontSize: 32, fontWeight: FontWeight.bold, color: Colors.black87)),
                              const SizedBox(height: 5),
                              Text("เมนู: ${selectedMenuName ?? ''}", style: const TextStyle(fontSize: 18, color: Colors.grey, fontWeight: FontWeight.w500)),
                            ],
                          ),
                          _buildSaveButton(),
                        ],
                      ),
                      const SizedBox(height: 40),
                      
                      Expanded(
                        child: Container(
                          padding: const EdgeInsets.all(20),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(20),
                            boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.02), blurRadius: 15, offset: const Offset(0, 5))],
                          ),
                          child: isOptionsLoading 
                            ? const Center(child: CircularProgressIndicator(color: primaryRed))
                            : allOptions.isEmpty
                              ? const Center(child: Text("ไม่พบหัวข้อท็อปปิ้งในระบบ"))
                              : ListView.separated(
                                  separatorBuilder: (c, i) => const Divider(color: Colors.black12, height: 1),
                                  itemCount: allOptions.length,
                                  itemBuilder: (c, i) => _buildOptionCheckItem(allOptions[i]),
                                ),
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

  Widget _buildMenuCard(Map menu) {
    bool isSelected = selectedMenuId == int.parse(menu['menu_id'].toString());
    return Card(
      elevation: isSelected ? 3 : 0,
      color: isSelected ? primaryRed : Colors.white,
      margin: const EdgeInsets.only(bottom: 10),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
        leading: Icon(Icons.fastfood_outlined, color: isSelected ? Colors.white : primaryRed),
        title: Text(menu['menu_name'], style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: isSelected ? Colors.white : Colors.black87)),
        subtitle: Text("ID: ${menu['menu_id']}", style: TextStyle(color: isSelected ? Colors.white70 : Colors.grey)),
        onTap: () => fetchCurrentRelation(int.parse(menu['menu_id'].toString()), menu['menu_name']),
      ),
    );
  }

  Widget _buildOptionCheckItem(Map opt) {
    int optId = int.parse(opt['option_id'].toString());
    return CheckboxListTile(
      activeColor: primaryRed,
      contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
      title: Text(opt['option_name'], style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w500, color: Colors.black87)),
      value: checkedStatus[optId] ?? false,
      onChanged: (val) => setState(() => checkedStatus[optId] = val!),
    );
  }

  Widget _buildSaveButton() {
    return ElevatedButton.icon(
      onPressed: _saveSettings,
      icon: const Icon(Icons.save_outlined, size: 24),
      label: const Text("บันทึกการตั้งค่าทั้งหมด", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
      style: ElevatedButton.styleFrom(
        backgroundColor: primaryRed,
        foregroundColor: Colors.white,
        padding: const EdgeInsets.symmetric(horizontal: 35, vertical: 20),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
        elevation: 5,
        shadowColor: primaryRed.withOpacity(0.3),
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.settings_suggest_outlined, size: 100, color: Colors.grey[300]),
          const SizedBox(height: 20),
          const Text("กรุณาเลือกเมนูจากด้านซ้าย เพื่อจัดการท็อปปิ้ง", style: TextStyle(fontSize: 18, color: Colors.grey, fontWeight: FontWeight.w500)),
        ],
      ),
    );
  }
}