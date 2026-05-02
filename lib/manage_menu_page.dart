import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'dart:typed_data'; 
import 'package:image_picker/image_picker.dart'; 
import 'admin_sidebar.dart';

class ManageMenuPage extends StatefulWidget {
  const ManageMenuPage({super.key});

  @override
  State<ManageMenuPage> createState() => _ManageMenuPageState();
}

class _ManageMenuPageState extends State<ManageMenuPage> {
  static const Color primaryRed = Color(0xFFD32F2F);
  static const Color bgGrey = Color(0xFFF8F9FA);

  List categories = [];
  List menus = [];
  int? selectedCatId;
  bool isLoading = true;
  final ImagePicker _picker = ImagePicker();

  @override
  void initState() {
    super.initState();
    fetchData();
  }

  Future<void> fetchData() async {
    try {
      final catRes = await http.get(Uri.parse("http://localhost/flutter_project_food/php_api/get_categories.php"));
      final menuRes = await http.get(Uri.parse("http://localhost/flutter_project_food/php_api/get_menus.php"));
      if (mounted) {
        setState(() {
          categories = json.decode(catRes.body);
          menus = json.decode(menuRes.body);
          if (categories.isNotEmpty && selectedCatId == null) {
            selectedCatId = int.parse(categories[0]['category_id'].toString());
          }
          isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) setState(() => isLoading = false);
    }
  }

  Future<void> _saveMenu(dynamic menuId, String name, String price, XFile? imageFile) async {
    var request = http.MultipartRequest('POST', Uri.parse("http://localhost/flutter_project_food/php_api/save_menu.php"));
    request.fields['menu_id'] = menuId?.toString() ?? "";
    request.fields['menu_name'] = name;
    request.fields['price'] = price;
    request.fields['category_id'] = selectedCatId.toString();

    if (imageFile != null) {
      var bytes = await imageFile.readAsBytes();
      request.files.add(http.MultipartFile.fromBytes('image', bytes, filename: imageFile.name));
    }

    var response = await request.send();
    if (response.statusCode == 200) {
      fetchData();
    }
  }

  Future<void> _deleteMenu(String menuId) async {
    bool confirm = await showDialog(
      context: context,
      builder: (c) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text("ยืนยันการลบข้อมูล", style: TextStyle(fontWeight: FontWeight.bold)),
        content: const Text("คุณต้องการลบเมนูอาหารนี้ออกจากระบบใช่หรือไม่?"),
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
          Uri.parse("http://localhost/flutter_project_food/php_api/delete_menu.php"),
          body: {"id": menuId}, 
        );
        if (res.statusCode == 200) {
          fetchData();
          ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("ลบข้อมูลเมนูอาหารเรียบร้อยแล้ว")));
        }
      } catch (e) {
        debugPrint("Delete Error: $e");
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    List filteredMenus = menus.where((m) => int.parse(m['category_id'].toString()) == selectedCatId).toList();
    
    // ✅ เช็คขนาดหน้าจอ
    double screenWidth = MediaQuery.of(context).size.width;
    bool isMobile = screenWidth < 800;

    return Scaffold(
      backgroundColor: bgGrey,
      body: Flex(
        // ✅ บนมือถือเรียงบนลงล่าง บนคอมเรียงซ้ายไปขวา
        direction: isMobile ? Axis.vertical : Axis.horizontal,
        children: [
          isMobile 
            ? SizedBox(height: 100, child: AdminSidebar(currentRoute: 'Menu'))
            : const AdminSidebar(currentRoute: 'Menu'),
          
          Expanded(
            child: Padding(
              padding: EdgeInsets.all(isMobile ? 15 : 30),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text("Menu Management", style: TextStyle(fontSize: isMobile ? 24 : 32, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 30),
                  _buildCategoryList(),
                  const SizedBox(height: 40),
                  _buildHeader(filteredMenus.length, isMobile),
                  const SizedBox(height: 20),
                  _buildFoodGrid(filteredMenus, screenWidth),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCategoryList() {
    return SizedBox(
      height: 55,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        itemCount: categories.length,
        itemBuilder: (context, i) {
          var cat = categories[i];
          bool isSelected = selectedCatId == int.parse(cat['category_id'].toString());
          return GestureDetector(
            onTap: () => setState(() => selectedCatId = int.parse(cat['category_id'].toString())),
            child: Container(
              margin: const EdgeInsets.only(right: 12),
              padding: const EdgeInsets.symmetric(horizontal: 25),
              decoration: BoxDecoration(
                color: isSelected ? primaryRed : Colors.white,
                borderRadius: BorderRadius.circular(30),
                border: Border.all(color: isSelected ? Colors.transparent : Colors.grey.shade300),
              ),
              child: Center(child: Text(cat['category_name'], style: TextStyle(color: isSelected ? Colors.white : Colors.black87, fontWeight: FontWeight.bold))),
            ),
          );
        },
      ),
    );
  }

  Widget _buildHeader(int count, bool isMobile) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(isMobile ? "Items ($count)" : "Food Items ($count)", style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
        ElevatedButton.icon(
          onPressed: () => _showFoodDialog(null),
          icon: const Icon(Icons.add),
          label: Text(isMobile ? "เพิ่ม" : "เพิ่มเมนูใหม่"),
          style: ElevatedButton.styleFrom(backgroundColor: Colors.green, foregroundColor: Colors.white, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15))),
        ),
      ],
    );
  }

  Widget _buildFoodGrid(List filteredMenus, double screenWidth) {
    // ✅ คำนวณจำนวนคอลัมน์อัตโนมัติ (Responsive)
    int crossAxisCount = screenWidth > 1200 ? 4 : (screenWidth > 800 ? 3 : 2);

    return Expanded(
      child: isLoading
          ? const Center(child: CircularProgressIndicator(color: primaryRed))
          : GridView.builder(
              gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: crossAxisCount, 
                crossAxisSpacing: 15, 
                mainAxisSpacing: 15, 
                childAspectRatio: 0.72,
              ),
              itemCount: filteredMenus.length,
              itemBuilder: (context, i) => _buildFoodCard(filteredMenus[i]),
            ),
    );
  }

  Widget _buildFoodCard(Map menu) {
    return Container(
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(30), boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10)]),
      child: Column(
        children: [
          Expanded(
            child: ClipRRect(
              borderRadius: const BorderRadius.vertical(top: Radius.circular(30)),
              child: Image.network(
                "http://localhost/flutter_project_food/php_api/images/${menu['image']}",
                width: double.infinity, fit: BoxFit.cover,
                errorBuilder: (c, e, s) => const Icon(Icons.fastfood, size: 50, color: Colors.grey),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(menu['menu_name'], style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14), maxLines: 1, overflow: TextOverflow.ellipsis),
                const SizedBox(height: 5),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text("฿${menu['price']}", style: const TextStyle(color: primaryRed, fontWeight: FontWeight.bold, fontSize: 16)),
                    Row(
                      children: [
                        _circleIconBtn(Icons.edit, Colors.blue, () => _showFoodDialog(menu)),
                        const SizedBox(width: 5),
                        _circleIconBtn(Icons.delete_outline, Colors.red, () => _deleteMenu(menu['menu_id'].toString())),
                      ],
                    )
                  ],
                ),
              ],
            ),
          )
        ],
      ),
    );
  }

  Widget _circleIconBtn(IconData icon, Color color, VoidCallback onTap) {
    return InkWell(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(6),
        decoration: BoxDecoration(color: color.withOpacity(0.1), shape: BoxShape.circle),
        child: Icon(icon, color: color, size: 18),
      ),
    );
  }

  void _showFoodDialog(Map? menu) {
    final nameCtrl = TextEditingController(text: menu?['menu_name'] ?? "");
    final priceCtrl = TextEditingController(text: menu?['price']?.toString() ?? "");
    XFile? pickedFile;
    Uint8List? webImage;

    showDialog(
      context: context,
      builder: (context) {
        double width = MediaQuery.of(context).size.width;
        return StatefulBuilder(
          builder: (context, setDialogState) => AlertDialog(
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
            title: Text(menu == null ? "เพิ่มเมนูอาหาร" : "แก้ไขเมนูอาหาร"),
            content: SizedBox(
              width: width > 500 ? 400 : width * 0.9,
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    GestureDetector(
                      onTap: () async {
                        final XFile? image = await _picker.pickImage(source: ImageSource.gallery);
                        if (image != null) {
                          var f = await image.readAsBytes();
                          setDialogState(() { pickedFile = image; webImage = f; });
                        }
                      },
                      child: Container(
                        height: 150, width: double.infinity,
                        decoration: BoxDecoration(color: Colors.grey[200], borderRadius: BorderRadius.circular(20)),
                        child: webImage != null
                            ? ClipRRect(borderRadius: BorderRadius.circular(20), child: Image.memory(webImage!, fit: BoxFit.cover))
                            : (menu != null 
                                ? Image.network("http://localhost/flutter_project_food/php_api/images/${menu['image']}", fit: BoxFit.cover)
                                : const Icon(Icons.add_a_photo, size: 50, color: Colors.grey)),
                      ),
                    ),
                    const SizedBox(height: 20),
                    TextField(controller: nameCtrl, decoration: const InputDecoration(labelText: "ชื่ออาหาร")),
                    TextField(controller: priceCtrl, decoration: const InputDecoration(labelText: "ราคา"), keyboardType: TextInputType.number),
                  ],
                ),
              ),
            ),
            actions: [
              TextButton(onPressed: () => Navigator.pop(context), child: const Text("ยกเลิก")),
              ElevatedButton(
                onPressed: () async {
                  await _saveMenu(menu?['menu_id'], nameCtrl.text, priceCtrl.text, pickedFile);
                  if (mounted) Navigator.pop(context);
                },
                child: const Text("บันทึกข้อมูล"),
              ),
            ],
          ),
        );
      }
    );
  }
}