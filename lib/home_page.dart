import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'cart_page.dart';
import 'history_page.dart';
import 'login_page.dart';

class MenuListPage extends StatefulWidget {
  final String userId;   
  final String userName; 
  const MenuListPage({super.key, required this.userId, required this.userName});

  @override
  State<MenuListPage> createState() => _MenuListPageState();
}

class _MenuListPageState extends State<MenuListPage> {
  List menus = [];
  List categories = [];
  List cart = []; 
  bool isLoading = true;
  String searchQuery = ""; 
  final ScrollController _scrollController = ScrollController();
  final Map<String, GlobalKey> _categoryKeys = {};

  static const Color appMainColor = Color(0xFFD32F2F); 
  static const Color appMainColorDark = Color(0xFFB71C1C); 

  @override
  void initState() {
    super.initState();
    fetchInitialData();
  }

  Future<void> fetchInitialData() async {
    try {
      var menuRes = await http.get(Uri.parse("http://localhost/flutter_project_food/php_api/get_menus.php"));
      var catRes = await http.get(Uri.parse("http://localhost/flutter_project_food/php_api/get_categories.php"));
      
      if (mounted) {
        setState(() {
          menus = json.decode(menuRes.body);
          categories = json.decode(catRes.body);
          for (var cat in categories) {
            _categoryKeys[cat['category_id'].toString()] = GlobalKey();
          }
          isLoading = false;
        });
      }
    } catch (e) {
      debugPrint("Error: $e");
      if (mounted) setState(() => isLoading = false);
    }
  }

  void _showSuccessDialog(String itemName) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.check_circle, color: Colors.green, size: 60),
              const SizedBox(height: 15),
              const Text("สำเร็จ!", style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
              const SizedBox(height: 10),
              Text("เพิ่ม $itemName ลงตะกร้าเรียบร้อยแล้ว", textAlign: TextAlign.center),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text("ตกลง", style: TextStyle(color: appMainColor, fontWeight: FontWeight.bold)),
            ),
          ],
        );
      },
    );
  }

  void _handleOrder(Map menu) async {
    try {
      final res = await http.get(Uri.parse("http://localhost/flutter_project_food/php_api/get_menu_options.php?menu_id=${menu['menu_id']}"));
      final List options = json.decode(res.body);

      if (options.isNotEmpty) {
        _showToppingSheet(menu, options);
      } else {
        setState(() => cart.add(Map.from(menu)));
        _showSuccessDialog(menu['menu_name']);
      }
    } catch (e) {
      debugPrint("Error handleOrder: $e");
    }
  }

  void _showToppingSheet(Map menu, List options) {
    List selectedOptions = [];
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => StatefulBuilder(builder: (context, setST) {
        return Container(
          padding: const EdgeInsets.all(25),
          height: MediaQuery.of(context).size.height * 0.75,
          decoration: const BoxDecoration(
            color: Colors.white, 
            borderRadius: BorderRadius.vertical(top: Radius.circular(30))
          ),
          child: Column(
            children: [
              Container(
                width: 40, height: 4, 
                decoration: BoxDecoration(color: Colors.grey[300], borderRadius: BorderRadius.circular(10))
              ),
              const SizedBox(height: 20),
              Text(menu['menu_name'] ?? "", style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
              const Text("ปรับแต่งเมนูของคุณ", style: TextStyle(color: Colors.grey)),
              const Divider(height: 30),
              Expanded(
                child: ListView.builder(
                  itemCount: options.length,
                  itemBuilder: (context, i) {
                    final opt = options[i];
                    final List values = opt['values'] ?? [];
                    if (values.isEmpty) return const SizedBox.shrink();
                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Padding(
                          padding: const EdgeInsets.symmetric(vertical: 10),
                          child: Text(opt['option_name'] ?? "", 
                            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: appMainColorDark)),
                        ),
                        ...values.map((v) => CheckboxListTile(
                          title: Text(v['value_name'] ?? ""),
                          secondary: Text("+฿${v['extra_price'] ?? '0'}"),
                          activeColor: appMainColor,
                          value: selectedOptions.contains(v),
                          onChanged: (val) => setST(() => val! ? selectedOptions.add(v) : selectedOptions.remove(v)),
                        )).toList(),
                      ],
                    );
                  },
                ),
              ),
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: appMainColor, 
                  minimumSize: const Size(double.infinity, 55), 
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15))
                ),
                onPressed: () {
                  setState(() {
                    final item = Map.from(menu);
                    item['selected_options'] = selectedOptions;
                    cart.add(item);
                  });
                  Navigator.pop(context);
                  _showSuccessDialog(menu['menu_name']);
                },
                child: const Text("เพิ่มลงตะกร้า", style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)),
              )
            ],
          ),
        );
      }),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFBFBFB),
      appBar: AppBar(
        backgroundColor: appMainColor,
        elevation: 0,
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text("FastFood Hub🍔", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 24)),
            Text("Welcome, ${widget.userName}", style: const TextStyle(color: Colors.white70, fontSize: 14)),
          ],
        ),
        actions: [
          Container(
            width: 250, 
            height: 40, 
            margin: const EdgeInsets.symmetric(vertical: 8, horizontal: 10),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.9), 
              borderRadius: BorderRadius.circular(25)
            ),
            child: TextField(
              onChanged: (value) => setState(() => searchQuery = value),
              decoration: const InputDecoration(
                hintText: "ค้นหาเมนูอร่อย...", 
                prefixIcon: Icon(Icons.search, color: appMainColor), 
                border: InputBorder.none, 
                contentPadding: EdgeInsets.only(top: 5)
              ),
            ),
          ),
          GestureDetector(
            onTap: () async {
              // แก้ไข: ใช้ await เพื่อรับผลลัพธ์จากหน้า CartPage
              await Navigator.push(context, MaterialPageRoute(builder: (c) => CartPage(
                cartItems: cart, 
                userId: widget.userId,    
                userName: widget.userName, 
              )));
              
              // หลังจากกลับมาจากหน้า CartPage ให้รีเฟรชหน้า Home (เพื่อให้เลขตะกร้าอัปเดต)
              setState(() {});
            },            
            child: Stack(
              alignment: Alignment.center,
              children: [
                const Padding(padding: EdgeInsets.symmetric(horizontal: 10), child: Icon(Icons.shopping_basket_outlined, color: Colors.white, size: 28)),
                if (cart.isNotEmpty)
                  Positioned(right: 6, top: 10, child: CircleAvatar(radius: 8, backgroundColor: Colors.yellow, child: Text("${cart.length}", style: const TextStyle(fontSize: 9, color: Colors.black, fontWeight: FontWeight.bold)))),
              ],
            ),
          ),
          IconButton(icon: const Icon(Icons.history, color: Colors.white), onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (c) => HistoryPage(userId: widget.userId)))),
          IconButton(icon: const Icon(Icons.logout, color: Colors.white), onPressed: () => Navigator.pushReplacement(context, MaterialPageRoute(builder: (c) => const LoginPage()))),
        ],
      ),
      body: isLoading ? const Center(child: CircularProgressIndicator(color: appMainColor)) : CustomScrollView(
        controller: _scrollController,
        slivers: [
          SliverToBoxAdapter(
            child: Column(
              children: [
                const SizedBox(height: 15), 
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 15),
                  child: Center(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 1000), 
                      child: Container(
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(15),
                          boxShadow: [
                            BoxShadow(color: Colors.black.withOpacity(0.1), blurRadius: 10, offset: const Offset(0, 5))
                          ],
                        ),
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(15),
                          child: Image.asset(
                            'assets/images/banner.png', 
                            fit: BoxFit.fitWidth, 
                            width: double.infinity,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 15),
              ],
            ),
          ),
          SliverPersistentHeader(
            pinned: true,
            delegate: _StickyCategoryDelegate(
              minHeight: 140,
              maxHeight: 140,
              child: Container(
                color: const Color(0xFFFBFBFB),
                padding: const EdgeInsets.symmetric(vertical: 10),
                child: SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: 10),
                  child: Row(
                    children: categories.map((cat) {
                      return Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 10),
                        child: InkWell(
                          onTap: () {
                            final targetContext = _categoryKeys[cat['category_id'].toString()]?.currentContext;
                            if (targetContext != null) {
                              Scrollable.ensureVisible(targetContext, duration: const Duration(milliseconds: 500));
                            }
                          },
                          child: SizedBox(
                            width: 80,
                            child: Column(
                              children: [
                                Container(
                                  padding: const EdgeInsets.all(2),
                                  decoration: BoxDecoration(shape: BoxShape.circle, border: Border.all(color: appMainColor.withOpacity(0.2), width: 2)),
                                  child: CircleAvatar(radius: 35, backgroundColor: Colors.white, backgroundImage: NetworkImage("http://localhost/flutter_project_food/php_api/images/${cat['image']}")),
                                ),
                                const SizedBox(height: 8),
                                Text(cat['category_name'] ?? "", 
                                  style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold),
                                  textAlign: TextAlign.center, maxLines: 1, overflow: TextOverflow.ellipsis
                                ),
                              ],
                            ),
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                ),
              ),
            ),
          ),
          SliverToBoxAdapter(
            child: Column(
              children: [
                ...categories.map((cat) {
                  final String catId = cat['category_id'].toString();
                  final List filteredItems = menus.where((m) {
                    final name = (m['menu_name'] ?? "").toString().toLowerCase();
                    final query = searchQuery.toLowerCase();
                    return name.contains(query) && m['category_id'].toString() == catId;
                  }).toList();

                  if (filteredItems.isEmpty) return const SizedBox.shrink();

                  return Column(
                    key: _categoryKeys[catId],
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Padding(padding: const EdgeInsets.fromLTRB(20, 30, 20, 15), child: Text(cat['category_name'] ?? "", style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold))),
                      GridView.builder(
                        shrinkWrap: true, 
                        physics: const NeverScrollableScrollPhysics(),
                        padding: const EdgeInsets.symmetric(horizontal: 15),
                        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 5, 
                          childAspectRatio: 0.75, 
                          crossAxisSpacing: 15, 
                          mainAxisSpacing: 15
                        ),
                        itemCount: filteredItems.length,
                        itemBuilder: (context, index) {
                          final menu = filteredItems[index];
                          return FoodCardWidget(
                            menu: menu, 
                            onOrder: () => _handleOrder(menu),
                            mainColor: appMainColor,
                          );
                        },
                      ),
                    ],
                  );
                }).toList(),
                const SizedBox(height: 50),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class FoodCardWidget extends StatefulWidget {
  final Map menu;
  final VoidCallback onOrder;
  final Color mainColor;

  const FoodCardWidget({super.key, required this.menu, required this.onOrder, required this.mainColor});

  @override
  State<FoodCardWidget> createState() => _FoodCardWidgetState();
}

class _FoodCardWidgetState extends State<FoodCardWidget> {
  bool _isHover = false;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      onEnter: (_) => setState(() => _isHover = true),
      onExit: (_) => setState(() => _isHover = false),
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white, 
          borderRadius: BorderRadius.circular(20), 
          boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.04), blurRadius: 10, offset: const Offset(0, 4))]
        ),
        child: Column(
          children: [
            Expanded(
              child: Padding(
                padding: const EdgeInsets.all(10), 
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(15), 
                  child: Image.network(
                    "http://localhost/flutter_project_food/php_api/images/${widget.menu['image']}", 
                    fit: BoxFit.cover, width: double.infinity, 
                    errorBuilder: (c, e, s) => const Icon(Icons.fastfood, color: Colors.grey)
                  )
                )
              )
            ),
            Text(widget.menu['menu_name'] ?? "", style: const TextStyle(fontSize: 13, fontWeight: FontWeight.bold), maxLines: 1, overflow: TextOverflow.ellipsis),
            Padding(
              padding: const EdgeInsets.all(10),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text("฿${widget.menu['price'] ?? '0'}", style: TextStyle(fontSize: 14, color: widget.mainColor, fontWeight: FontWeight.bold)),
                  AnimatedContainer(
                    duration: const Duration(milliseconds: 150),
                    width: 35, height: 35,
                    decoration: BoxDecoration(
                      color: _isHover ? widget.mainColor : Colors.white, 
                      shape: BoxShape.circle, 
                      border: Border.all(color: widget.mainColor, width: 1.5)
                    ),
                    child: Center(
                      child: IconButton(
                        padding: EdgeInsets.zero, 
                        icon: Icon(Icons.add, size: 20, color: _isHover ? Colors.white : widget.mainColor), 
                        onPressed: widget.onOrder
                      )
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _StickyCategoryDelegate extends SliverPersistentHeaderDelegate {
  final double minHeight;
  final double maxHeight;
  final Widget child;

  _StickyCategoryDelegate({
    required this.minHeight,
    required this.maxHeight,
    required this.child,
  });

  @override
  double get minExtent => minHeight;

  @override
  double get maxExtent => maxHeight;

  @override
  Widget build(BuildContext context, double shrinkOffset, bool overlapsContent) {
    return SizedBox.expand(child: child);
  }

  @override
  bool shouldRebuild(_StickyCategoryDelegate oldDelegate) {
    return maxHeight != oldDelegate.maxHeight ||
        minHeight != oldDelegate.minHeight ||
        child != oldDelegate.child;
  }
}