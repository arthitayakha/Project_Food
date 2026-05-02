import 'package:flutter/material.dart';

class MenuDetailPage extends StatelessWidget {
  final Map menu;
  const MenuDetailPage({super.key, required this.menu});

  @override
  Widget build(BuildContext context) {
    // ✅ เช็คขนาดหน้าจอ
    double screenWidth = MediaQuery.of(context).size.width;
    bool isMobile = screenWidth < 800;

    return Scaffold(
      backgroundColor: Colors.white,
      // บน Desktop จะไม่ใช้ CustomScrollView แบบ Sliver เพราะเราจะแบ่งหน้าจอซ้าย-ขวา
      body: isMobile ? _buildMobileLayout(context) : _buildWebLayout(context),
      
      // ปุ่มด้านล่างสำหรับ Mobile หรือ Web (Web จะโชว์ปุ่มในหน้า Layout เลย)
      bottomSheet: isMobile ? _buildAddToCartButton(context) : null,
    );
  }

  // --- ส่วนหน้าจอโทรศัพท์ (Mobile) ---
  Widget _buildMobileLayout(BuildContext context) {
    return CustomScrollView(
      slivers: [
        SliverAppBar(
          expandedHeight: 350,
          pinned: true,
          leading: Padding(
            padding: const EdgeInsets.all(8.0),
            child: CircleAvatar(
              backgroundColor: Colors.black26,
              child: IconButton(
                icon: const Icon(Icons.arrow_back_ios_new, color: Colors.white, size: 20),
                onPressed: () => Navigator.pop(context),
              ),
            ),
          ),
          backgroundColor: Colors.red,
          flexibleSpace: FlexibleSpaceBar(
            background: Image.network(
              "http://localhost/flutter_project_food/php_api/images/${menu['image']}",
              fit: BoxFit.cover,
              errorBuilder: (c, e, s) => const Icon(Icons.fastfood, size: 100, color: Colors.white),
            ),
          ),
        ),
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.all(25),
            child: _buildMenuDetails(),
          ),
        ),
      ],
    );
  }

  // --- ส่วนหน้าจอคอมพิวเตอร์ (Web/Desktop) ---
  Widget _buildWebLayout(BuildContext context) {
    return Stack(
      children: [
        Row(
          children: [
            // ฝั่งซ้าย: รูปภาพ
            Expanded(
              flex: 1,
              child: Image.network(
                "http://localhost/flutter_project_food/php_api/images/${menu['image']}",
                height: double.infinity,
                fit: BoxFit.cover,
                errorBuilder: (c, e, s) => Container(
                  color: Colors.grey[200],
                  child: const Icon(Icons.fastfood, size: 100, color: Colors.grey),
                ),
              ),
            ),
            // ฝั่งขวา: รายละเอียดและการสั่งซื้อ
            Expanded(
              flex: 1,
              child: Padding(
                padding: const EdgeInsets.all(60),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildMenuDetails(isWeb: true),
                    const SizedBox(height: 50),
                    _buildAddToCartButton(context, isWeb: true),
                  ],
                ),
              ),
            ),
          ],
        ),
        // ปุ่มย้อนกลับสำหรับ Web
        Positioned(
          top: 30,
          left: 30,
          child: CircleAvatar(
            backgroundColor: Colors.black26,
            radius: 25,
            child: IconButton(
              icon: const Icon(Icons.arrow_back_ios_new, color: Colors.white, size: 25),
              onPressed: () => Navigator.pop(context),
            ),
          ),
        ),
      ],
    );
  }

  // --- Widget รายละเอียดเมนู (แชร์โค้ดร่วมกัน) ---
  Widget _buildMenuDetails({bool isWeb = false}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Expanded(
              child: Text(
                menu['menu_name'] ?? "",
                style: TextStyle(fontSize: isWeb ? 42 : 26, fontWeight: FontWeight.bold),
              ),
            ),
            Text(
              "฿${menu['price']}",
              style: TextStyle(fontSize: isWeb ? 42 : 26, color: Colors.red, fontWeight: FontWeight.w900),
            ),
          ],
        ),
        const SizedBox(height: 15),
        const Row(
          children: [
            Icon(Icons.star, color: Colors.orange, size: 20),
            SizedBox(width: 5),
            Text("4.5 (100+ reviews)", style: TextStyle(color: Colors.grey, fontSize: 16)),
          ],
        ),
        const SizedBox(height: 40),
        const Text(
          "Description",
          style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 15),
        Text(
          menu['description'] ?? "No description available for this delicious item. Order now to taste it!",
          style: TextStyle(color: Colors.grey[700], fontSize: 17, height: 1.6),
        ),
        if (!isWeb) const SizedBox(height: 100), // เว้นที่ให้ bottomSheet ของมือถือ
      ],
    );
  }

  // --- Widget ปุ่มเพิ่มลงตะกร้า ---
  Widget _buildAddToCartButton(BuildContext context, {bool isWeb = false}) {
    return Container(
      padding: isWeb ? EdgeInsets.zero : const EdgeInsets.all(25),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: isWeb ? BorderRadius.zero : const BorderRadius.vertical(top: Radius.circular(30)),
        boxShadow: isWeb ? [] : [const BoxShadow(color: Colors.black12, blurRadius: 10)],
      ),
      child: ElevatedButton(
        style: ElevatedButton.styleFrom(
          backgroundColor: Colors.red,
          minimumSize: const Size(double.infinity, 65),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          elevation: 5,
        ),
        onPressed: () {
          Navigator.pop(context);
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text("Added to cart!"), backgroundColor: Colors.red, behavior: SnackBarBehavior.floating),
          );
        },
        child: const Text("Add to Cart", style: TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold)),
      ),
    );
  }
}