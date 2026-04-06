import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

class HistoryPage extends StatefulWidget {
  final String userId;
  const HistoryPage({super.key, required this.userId});

  @override
  State<HistoryPage> createState() => _HistoryPageState();
}

class _HistoryPageState extends State<HistoryPage> {
  static const Color appMainColor = Color(0xFFD32F2F);
  static const Color appBgColor = Color(0xFFFBFBFB);

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 5,
      child: Scaffold(
        backgroundColor: appBgColor,
        appBar: AppBar(
          backgroundColor: Colors.white,
          elevation: 0,
          centerTitle: true,
          // แก้ไขปุ่มย้อนกลับให้ปลอดภัย ป้องกันหน้าขาว
          leading: IconButton(
            icon: const Icon(Icons.arrow_back_ios_new, color: Colors.black87, size: 20),
            onPressed: () {
              if (Navigator.canPop(context)) {
                Navigator.pop(context);
              } else {
                // หากไม่มี Stack ให้ย้อนกลับ (เช่น หลังสั่งอาหารแล้วล้าง Stack ทิ้ง)
                // ให้ส่งกลับไปหน้า Route หลักของแอป (ปกติคือ '/')
                Navigator.of(context).pushNamedAndRemoveUntil('/', (route) => false);
              }
            },
          ),
          title: const Text(
            "Order History",
            style: TextStyle(color: Colors.black87, fontWeight: FontWeight.bold, fontSize: 20),
          ),
          bottom: PreferredSize(
            preferredSize: const Size.fromHeight(60),
            child: Container(
              margin: const EdgeInsets.only(bottom: 10),
              child: TabBar(
                isScrollable: true,
                indicatorColor: Colors.transparent,
                labelColor: Colors.white,
                unselectedLabelColor: Colors.grey,
                labelStyle: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
                indicator: BoxDecoration(
                  borderRadius: BorderRadius.circular(25),
                  color: appMainColor,
                ),
                tabs: const [
                  Tab(child: Padding(padding: EdgeInsets.symmetric(horizontal: 15), child: Text("Pending"))),
                  Tab(child: Padding(padding: EdgeInsets.symmetric(horizontal: 15), child: Text("Preparing"))),
                  Tab(child: Padding(padding: EdgeInsets.symmetric(horizontal: 15), child: Text("Shipping"))),
                  Tab(child: Padding(padding: EdgeInsets.symmetric(horizontal: 15), child: Text("Success"))),
                  Tab(child: Padding(padding: EdgeInsets.symmetric(horizontal: 15), child: Text("Canceled"))),
                ],
              ),
            ),
          ),
        ),
        body: TabBarView(
          children: [
            OrderList(status: "Pending", userId: widget.userId),
            OrderList(status: "Preparing", userId: widget.userId),
            OrderList(status: "Shipping", userId: widget.userId),
            OrderList(status: "Success", userId: widget.userId),
            OrderList(status: "Canceled", userId: widget.userId),
          ],
        ),
      ),
    );
  }
}

class OrderList extends StatefulWidget {
  final String status;
  final String userId;

  const OrderList({super.key, required this.status, required this.userId});

  @override
  State<OrderList> createState() => _OrderListState();
}

class _OrderListState extends State<OrderList> {
  List orders = [];
  bool isLoading = true;
  bool isError = false;

  @override
  void initState() {
    super.initState();
    fetchOrders();
  }

  Future<void> fetchOrders() async {
    if (!mounted) return;
    setState(() {
      isLoading = true;
      isError = false;
    });

    try {
      // หมายเหตุ: สำหรับ Emulator Android ใช้ 10.0.2.2 แทน localhost
      final url = Uri.parse(
          "http://localhost/flutter_project_food/php_api/get_orders.php?status=${widget.status}&customer_id=${widget.userId}");
      
      final res = await http.get(url).timeout(const Duration(seconds: 10));

      if (res.statusCode == 200) {
        final data = json.decode(res.body);
        if (mounted) {
          setState(() {
            orders = data is List ? data : [];
            isLoading = false;
          });
        }
      } else {
        throw Exception("Server Error");
      }
    } catch (e) {
      debugPrint("Fetch Error: $e");
      if (mounted) {
        setState(() {
          isLoading = false;
          isError = true;
        });
      }
    }
  }

  Future<void> cancelOrder(String orderId) async {
    try {
      final url = Uri.parse("http://localhost/flutter_project_food/php_api/update_order_status.php");
      final res = await http.post(url, body: {
        "order_id": orderId,
        "status": "Canceled"
      });

      if (res.statusCode == 200) {
        final result = json.decode(res.body);
        if (result['status'] == 'success') {
          _showSnackBar("ยกเลิกออเดอร์ #$orderId เรียบร้อยแล้ว");
          fetchOrders();
        }
      }
    } catch (e) {
      debugPrint("Cancel Error: $e");
      _showSnackBar("เกิดข้อผิดพลาดในการยกเลิก");
    }
  }

  void _showSnackBar(String msg) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(msg), backgroundColor: Colors.black87)
    );
  }

  Color _getStatusColor() {
    switch (widget.status) {
      case "Pending": return Colors.grey;
      case "Preparing": return const Color(0xFFFF9800);
      case "Shipping": return const Color(0xFF2196F3);
      case "Success": return const Color(0xFF4CAF50);
      case "Canceled": return const Color(0xFFD32F2F);
      default: return Colors.grey[300]!;
    }
  }

  @override
  Widget build(BuildContext context) {
    if (isLoading) {
      return const Center(child: CircularProgressIndicator(color: Color(0xFFD32F2F)));
    }

    if (isError) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.error_outline, size: 50, color: Colors.red),
            const SizedBox(height: 10),
            const Text("การเชื่อมต่อผิดพลาด"),
            TextButton(onPressed: fetchOrders, child: const Text("ลองใหม่"))
          ],
        ),
      );
    }

    if (orders.isEmpty) {
      return RefreshIndicator(
        onRefresh: fetchOrders,
        child: ListView(
          children: [
            SizedBox(height: MediaQuery.of(context).size.height * 0.3),
            const Center(
              child: Column(
                children: [
                  Icon(Icons.shopping_bag_outlined, size: 70, color: Colors.grey),
                  SizedBox(height: 15),
                  Text("No orders found", style: TextStyle(color: Colors.grey, fontSize: 16)),
                ],
              ),
            ),
          ],
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: fetchOrders,
      child: ListView.builder(
        padding: const EdgeInsets.all(20),
        itemCount: orders.length,
        itemBuilder: (context, index) {
          final order = orders[index];
          final List items = order['items'] ?? [];

          return Container(
            margin: const EdgeInsets.only(bottom: 15),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(20),
              boxShadow: [
                BoxShadow(color: Colors.black.withOpacity(0.03), blurRadius: 10, offset: const Offset(0, 4))
              ],
            ),
            child: ExpansionTile(
              shape: const Border(), // ลบเส้นขอบตอนขยายออก
              tilePadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
              title: Row(
                children: [
                  Container(width: 12, height: 12, decoration: BoxDecoration(color: _getStatusColor(), shape: BoxShape.circle)),
                  const SizedBox(width: 15),
                  Text("Order #${order['order_id']}", style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                ],
              ),
              subtitle: Padding(
                padding: const EdgeInsets.only(left: 27, top: 5),
                child: Text("Total: ฿${order['total_price']}",
                    style: const TextStyle(color: Color(0xFFD32F2F), fontWeight: FontWeight.bold)),
              ),
              children: [
                const Divider(indent: 20, endIndent: 20, height: 1),
                
                // 📍 ส่วนที่ 1: ที่อยู่จัดส่ง (ดึงค่าจาก order['address'] ถ้ามี)
                if (order['address'] != null && order['address'].toString().isNotEmpty)
                  ListTile(
                    leading: const Icon(Icons.location_on, color: Colors.green),
                    title: Text(order['address'].toString(), style: const TextStyle(fontSize: 13, color: Colors.black87)),
                  ),
                const Divider(indent: 20, endIndent: 20, height: 1),
                
                // 🍔 ส่วนที่ 2: รายการอาหาร และ ท็อปปิ้ง
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                  child: Align(
                    alignment: Alignment.centerLeft,
                    child: Text("เมนู", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: Colors.grey[800])),
                  ),
                ),
                ...items.map((item) {
                  // ถ้า PHP ส่งท็อปปิ้งมาในชื่อ 'toppings' จะนำมาแสดงตรงนี้
                  String toppings = item['toppings'] ?? ""; 
                  String qty = item['quantity']?.toString() ?? "1";

                  return Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 5),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text("$qty ", style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text("${item['menu_name']}", style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold)),
                              if (toppings.isNotEmpty)
                                Text(toppings, style: const TextStyle(fontSize: 12, color: Colors.grey)),
                            ],
                          ),
                        ),
                        Text("฿${item['price']}", style: const TextStyle(color: Colors.grey)),
                      ],
                    ),
                  );
                }).toList(),

                const SizedBox(height: 10),
                const Divider(indent: 20, endIndent: 20, height: 1),

                // 💰 ส่วนที่ 3: สรุปยอดเงิน
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 15),
                  child: Column(
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text("ค่าอาหาร", style: TextStyle(color: Colors.grey)),
                          Text("฿${order['total_price']}", style: const TextStyle(color: Colors.grey)),
                        ],
                      ),
                      const SizedBox(height: 5),
                      // ตัวอย่างคูปองส่วนลด (ถ้าในอนาคตมีระบบส่วนลด)
                      // Row(
                      //   mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      //   children: const [
                      //     Text("คูปอง", style: TextStyle(color: Colors.grey)),
                      //     Text("-฿0.00", style: TextStyle(color: Colors.red)),
                      //   ],
                      // ),
                      const SizedBox(height: 10),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text("ทั้งหมด", style: TextStyle(fontWeight: FontWeight.bold, color: Colors.green, fontSize: 16)),
                          Text("฿${order['total_price']}", style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.green, fontSize: 16)),
                        ],
                      ),
                    ],
                  ),
                ),
                
                const Divider(indent: 20, endIndent: 20, height: 1),

                // 💳 ส่วนที่ 4: วิธีการชำระเงิน
                ListTile(
                  leading: const Icon(Icons.payment, color: Colors.green),
                  title: const Text("วิธีการชำระเงิน", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                  trailing: Text(order['payment_method'] ?? "ไม่ระบุ", style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                ),

                // ❌ ส่วนที่ 5: ปุ่ม Cancel Order (โชว์เฉพาะหน้า Pending)
                if (widget.status == "Pending")
                  Padding(
                    padding: const EdgeInsets.all(15),
                    child: SizedBox(
                      width: double.infinity,
                      child: OutlinedButton(
                        style: OutlinedButton.styleFrom(
                          side: const BorderSide(color: Color(0xFFD32F2F)),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                        ),
                        onPressed: () {
                          showDialog(
                            context: context,
                            builder: (c) => AlertDialog(
                              title: const Text("ยืนยันการยกเลิก"),
                              content: const Text("คุณต้องการยกเลิกออเดอร์นี้ใช่หรือไม่?"),
                              actions: [
                                TextButton(onPressed: () => Navigator.pop(c), child: const Text("ไม่ใช่")),
                                TextButton(
                                    onPressed: () {
                                      Navigator.pop(c);
                                      cancelOrder(order['order_id'].toString());
                                    },
                                    child: const Text("ใช่, ยกเลิกเลย", style: TextStyle(color: Colors.red))
                                ),
                              ],
                            ),
                          );
                        },
                        child: const Text("Cancel Order", style: TextStyle(color: Color(0xFFD32F2F))),
                      ),
                    ),
                  ),
              ],
            ),
          );
        },
      ),
    );
  }
}