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
    double screenWidth = MediaQuery.of(context).size.width;
    bool isMobile = screenWidth < 900;

    return Scaffold(
      backgroundColor: bgGrey,
      // 1. Remove the drawer and appBar
      body: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // 2. Always render AdminSidebar. It handles showing the button on mobile or the full sidebar on desktop.
          const AdminSidebar(currentRoute: 'MenuOptions'), 
          
          Expanded(
            child: Flex(
              direction: isMobile ? Axis.vertical : Axis.horizontal,
              children: [
                // 3. Optional: Add a title area for mobile since we removed the AppBar
                if (isMobile)
                  const Padding(
                    padding: EdgeInsets.fromLTRB(20, 20, 20, 10),
                    child: Text("จัดการ Option เมนู", style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Colors.black87)),
                  ),
                  
                Container(
                  width: isMobile ? double.infinity : 350,
                  height: isMobile ? 250 : double.infinity,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    border: Border(
                      right: isMobile ? BorderSide.none : const BorderSide(color: Colors.black12, width: 0.5),
                      bottom: isMobile ? const BorderSide(color: Colors.black12, width: 0.5) : BorderSide.none,
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Padding(
                        padding: EdgeInsets.all(isMobile ? 15 : 30),
                        child: Text("เลือกเมนูอาหาร", style: TextStyle(fontSize: isMobile ? 18 : 24, fontWeight: FontWeight.bold, color: Colors.black87)),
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
                        padding: EdgeInsets.all(isMobile ? 20 : 50),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            isMobile 
                            ? Column(
                                children: [
                                  Text("เมนู: ${selectedMenuName ?? ''}", style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: primaryRed)),
                                  const SizedBox(height: 15),
                                  SizedBox(width: double.infinity, child: _buildSaveButton(isMobile)),
                                ],
                              )
                            : Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        const Text("ตั้งค่า Option ที่จะแสดง", style: TextStyle(fontSize: 32, fontWeight: FontWeight.bold, color: Colors.black87)),
                                        const SizedBox(height: 5),
                                        Text("เมนู: ${selectedMenuName ?? ''}", style: const TextStyle(fontSize: 18, color: Colors.grey, fontWeight: FontWeight.w500)),
                                      ],
                                    ),
                                  ),
                                  _buildSaveButton(isMobile),
                                ],
                              ),
                            const SizedBox(height: 30),
                            
                            Expanded(
                              child: Container(
                                padding: const EdgeInsets.all(10),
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
                                        itemBuilder: (c, i) => _buildOptionCheckItem(allOptions[i], isMobile),
                                      ),
                              ),
                            ),
                          ],
                        ),
                      ),
                ),
              ],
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
        contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 4),
        leading: Icon(Icons.fastfood_outlined, color: isSelected ? Colors.white : primaryRed),
        title: Text(menu['menu_name'], style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15, color: isSelected ? Colors.white : Colors.black87)),
        subtitle: Text("ID: ${menu['menu_id']}", style: TextStyle(color: isSelected ? Colors.white70 : Colors.grey, fontSize: 12)),
        onTap: () => fetchCurrentRelation(int.parse(menu['menu_id'].toString()), menu['menu_name']),
      ),
    );
  }

  Widget _buildOptionCheckItem(Map opt, bool isMobile) {
    int optId = int.parse(opt['option_id'].toString());
    return CheckboxListTile(
      activeColor: primaryRed,
      contentPadding: const EdgeInsets.symmetric(horizontal: 15, vertical: 5),
      title: Text(opt['option_name'], style: TextStyle(fontSize: isMobile ? 16 : 18, fontWeight: FontWeight.w500, color: Colors.black87)),
      value: checkedStatus[optId] ?? false,
      onChanged: (val) => setState(() => checkedStatus[optId] = val!),
    );
  }

  Widget _buildSaveButton(bool isMobile) {
    return ElevatedButton.icon(
      onPressed: _saveSettings,
      icon: Icon(Icons.save_outlined, size: isMobile ? 20 : 24),
      label: Text(isMobile ? "บันทึกข้อมูล" : "บันทึกการตั้งค่าทั้งหมด", style: TextStyle(fontSize: isMobile ? 16 : 18, fontWeight: FontWeight.bold)),
      style: ElevatedButton.styleFrom(
        backgroundColor: primaryRed,
        foregroundColor: Colors.white,
        padding: EdgeInsets.symmetric(horizontal: isMobile ? 20 : 35, vertical: isMobile ? 15 : 20),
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
          Icon(Icons.settings_suggest_outlined, size: 80, color: Colors.grey[300]),
          const SizedBox(height: 20),
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 30),
            child: Text("กรุณาเลือกเมนูเพื่อจัดการท็อปปิ้ง", textAlign: TextAlign.center, style: TextStyle(fontSize: 16, color: Colors.grey, fontWeight: FontWeight.w500)),
          ),
        ],
      ),
    );
  }
}