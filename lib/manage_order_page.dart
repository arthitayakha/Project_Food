import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'admin_sidebar.dart';

class ManageOrderPage extends StatefulWidget {
  final String initialFilter; 
  const ManageOrderPage({super.key, this.initialFilter = 'All'}); 

  @override
  State<ManageOrderPage> createState() => _ManageOrderPageState();
}

class _ManageOrderPageState extends State<ManageOrderPage> {
  static const Color bgGrey = Color(0xFFF8F9FA);
  static const Color primaryRed = Color(0xFFD32F2F);

  List allOrders = [];
  late String currentStatus; 
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    currentStatus = widget.initialFilter; 
    fetchOrders();
  }

  Future<void> fetchOrders() async {
    try {
      final res = await http.get(Uri.parse("http://localhost/flutter_project_food/php_api/get_all_orders.php"));
      if (mounted) {
        setState(() {
          allOrders = json.decode(res.body);
          isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) setState(() => isLoading = false);
    }
  }

  Future<void> updateStatus(String orderId, String nextStatus) async {
    await http.post(
      Uri.parse("http://localhost/flutter_project_food/php_api/update_order_status.php"),
      body: {"order_id": orderId, "status": nextStatus},
    );
    fetchOrders();
  }

  void _showSlipDialog(String? slipImage) {
    if (slipImage == null || slipImage.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("ไม่พบรูปสลิป")));
      return;
    }
    showDialog(
      context: context,
      builder: (c) {
        double width = MediaQuery.of(context).size.width;
        return AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          title: const Text("สลิปการโอนเงิน", textAlign: TextAlign.center, style: TextStyle(fontWeight: FontWeight.bold)),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(15),
                child: Image.network(
                  "http://localhost/flutter_project_food/php_api/images/$slipImage",
                  width: width > 500 ? 300 : width * 0.8,
                  fit: BoxFit.contain,
                  errorBuilder: (c, e, s) => const Padding(
                    padding: EdgeInsets.all(20),
                    child: Column(
                      children: [
                        Icon(Icons.broken_image, size: 50, color: Colors.grey),
                        Text("ไม่สามารถโหลดรูปสลิปได้", style: TextStyle(color: Colors.grey)),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
          actions: [
            Center(
              child: TextButton(
                onPressed: () => Navigator.pop(c),
                child: const Text("ปิดหน้าต่าง", style: TextStyle(color: primaryRed, fontSize: 16)),
              ),
            )
          ],
        );
      }
    );
  }

  @override
  Widget build(BuildContext context) {
    List filteredOrders = currentStatus == 'All' 
        ? allOrders 
        : allOrders.where((o) => o['status'].toString().toLowerCase() == currentStatus.toLowerCase()).toList();

    // ✅ เช็คขนาดหน้าจอ
    double screenWidth = MediaQuery.of(context).size.width;
    bool isMobile = screenWidth < 800;

    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FA),
      body: Flex(
        // ✅ บนมือถือเรียงบนลงล่าง บนคอมเรียงซ้ายไปขวา
        direction: isMobile ? Axis.vertical : Axis.horizontal,
        children: [
          isMobile 
            ? SizedBox(height: 100, child: AdminSidebar(currentRoute: 'Order'))
            : const AdminSidebar(currentRoute: 'Order'),
          
          Expanded(
            child: Padding(
              padding: EdgeInsets.all(isMobile ? 15 : 30),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text("Order Management", style: TextStyle(fontSize: isMobile ? 24 : 32, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 25),
                  
                  // ✅ ปรับส่วน Tab ให้เลื่อนได้ในมือถือ
                  isMobile 
                    ? SingleChildScrollView(
                        scrollDirection: Axis.horizontal,
                        child: _buildStatusTabs(),
                      )
                    : Center(child: _buildStatusTabs()),
                    
                  const SizedBox(height: 30),
                  Expanded(
                    child: isLoading 
                      ? const Center(child: CircularProgressIndicator(color: primaryRed))
                      : filteredOrders.isEmpty 
                        ? const Center(child: Text("ไม่มีออเดอร์ในสถานะนี้"))
                        : ListView.builder(
                            itemCount: filteredOrders.length,
                            itemBuilder: (context, i) => _buildOrderCard(filteredOrders[i], isMobile),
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

  Widget _buildStatusTabs() {
    List<String> tabs = ['All', 'Pending', 'Preparing', 'Shipping', 'Success', 'Canceled'];
    return Container(
      padding: const EdgeInsets.all(5),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(35),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10)],
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min, 
        children: tabs.map((tab) {
          bool isSel = currentStatus == tab;
          return GestureDetector(
            onTap: () => setState(() => currentStatus = tab),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
              decoration: BoxDecoration(
                color: isSel ? primaryRed : Colors.transparent,
                borderRadius: BorderRadius.circular(30),
              ),
              child: Text(
                tab,
                style: TextStyle(color: isSel ? Colors.white : Colors.grey, fontWeight: FontWeight.bold),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }

  Widget _buildOrderCard(Map order, bool isMobile) {
    String status = order['status'].toString().toLowerCase();

    return Container(
      margin: const EdgeInsets.only(bottom: 20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(25),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.03), blurRadius: 15, offset: const Offset(0, 5))],
      ),
      child: Column(
        children: [
          ListTile(
            contentPadding: EdgeInsets.all(isMobile ? 15 : 20),
            title: Wrap(
              children: [
                Text("Order #${order['order_id']}", style: TextStyle(fontWeight: FontWeight.bold, fontSize: isMobile ? 16 : 18)),
                const SizedBox(width: 10),
                Text("(${order['name'] ?? 'Guest'})", style: const TextStyle(color: Colors.grey, fontSize: 14)),
              ],
            ),
            subtitle: Text("วันที่สั่ง: ${order['order_date']}", style: const TextStyle(fontSize: 12)),
            trailing: Text("฿${order['total_price']}", style: TextStyle(color: primaryRed, fontWeight: FontWeight.bold, fontSize: isMobile ? 18 : 20)),
            onTap: () => _showOrderDetailDialog(order), 
          ),
        
          Padding(
            padding: EdgeInsets.only(left: 20, right: 20, bottom: 20),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                _buildStatusBadge(status),
                _buildActionButton(order['order_id'].toString(), status, isMobile),
              ],
            ),
          )
        ],
      ),
    );
  }

  void _showOrderDetailDialog(Map order) async {
    showDialog(
      context: context,
      builder: (context) {
        double width = MediaQuery.of(context).size.width;
        return FutureBuilder(
          future: http.get(Uri.parse("http://localhost/flutter_project_food/php_api/get_order_details.php?order_id=${order['order_id']}")),
          builder: (context, snapshot) {
            if (!snapshot.hasData) return const Center(child: CircularProgressIndicator());
            List details = json.decode(snapshot.data!.body);

            String paymentMethod = order['method'] ?? 'เงินสด'; 
            String? slipImage = order['slip_image']; 

            return AlertDialog(
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
              title: Text("รายละเอียดออเดอร์ #${order['order_id']}", style: const TextStyle(fontWeight: FontWeight.bold)),
              content: SizedBox(
                width: width > 500 ? 400 : width * 0.9,
                child: SingleChildScrollView(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      ...details.map((item) => ListTile(
                        contentPadding: EdgeInsets.zero,
                        leading: CircleAvatar(backgroundColor: bgGrey, child: Text(item['quantity'].toString())),
                        title: Text(item['menu_name'], style: const TextStyle(fontSize: 14)),
                        trailing: Text("฿${item['price']}"),
                      )).toList(),
                      const Divider(),
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 5),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Text("รวมทั้งหมด:", style: TextStyle(fontWeight: FontWeight.bold)),
                            Text("฿${order['total_price']}", style: const TextStyle(color: primaryRed, fontWeight: FontWeight.bold, fontSize: 18)),
                          ],
                        ),
                      ),
                      const Divider(),
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 5),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Text("วิธีชำระเงิน:", style: TextStyle(fontWeight: FontWeight.bold, color: Colors.grey, fontSize: 13)),
                            Text(paymentMethod, style: const TextStyle(color: Colors.blue, fontWeight: FontWeight.bold, fontSize: 14)),
                          ],
                        ),
                      ),
                      if ((paymentMethod == 'พร้อมเพย์' || paymentMethod == 'โอนเงิน') && slipImage != null && slipImage.isNotEmpty)
                        Padding(
                          padding: const EdgeInsets.only(top: 15),
                          child: SizedBox(
                            width: double.infinity,
                            child: ElevatedButton.icon(
                              onPressed: () => _showSlipDialog(slipImage),
                              icon: const Icon(Icons.receipt_long),
                              label: const Text("ดูรูปสลิปโอนเงิน", style: TextStyle(fontWeight: FontWeight.bold)),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.blueGrey,
                                foregroundColor: Colors.white,
                                padding: const EdgeInsets.symmetric(vertical: 12),
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15))
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              ),
              actions: [
                TextButton(onPressed: () => Navigator.pop(context), child: const Text("ปิดหน้าต่าง"))
              ],
            );
          }
        );
      }
    );
  }

  Widget _buildStatusBadge(String status) {
    Color color = Colors.grey;
    if (status == 'pending') color = Colors.orange;
    if (status == 'preparing') color = Colors.blue;
    if (status == 'shipping') color = Colors.purple;
    if (status == 'success') color = Colors.green;
    if (status == 'canceled') color = Colors.red;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
      decoration: BoxDecoration(color: color.withOpacity(0.1), borderRadius: BorderRadius.circular(10)),
      child: Text(status.toUpperCase(), style: TextStyle(color: color, fontSize: 10, fontWeight: FontWeight.bold)),
    );
  }

  Widget _buildActionButton(String orderId, String status, bool isMobile) {
    if (status == 'success' || status == 'canceled') {
      return const Icon(Icons.check_circle, color: Colors.green);
    }

    String nextText = "";
    String nextStatus = "";
    Color btnColor = Colors.blue;

    if (status == 'pending') { nextText = isMobile ? "รับ" : "รับออเดอร์"; nextStatus = "preparing"; btnColor = Colors.orange; }
    else if (status == 'preparing') { nextText = isMobile ? "เสร็จ" : "เตรียมอาหารเสร็จ"; nextStatus = "shipping"; btnColor = Colors.blue; }
    else if (status == 'shipping') { nextText = isMobile ? "ส่ง" : "ส่งถึงมือลูกค้า"; nextStatus = "success"; btnColor = Colors.green; }

    return ElevatedButton(
      onPressed: () => updateStatus(orderId, nextStatus),
      style: ElevatedButton.styleFrom(
        backgroundColor: btnColor,
        foregroundColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
        padding: EdgeInsets.symmetric(horizontal: isMobile ? 12 : 20),
      ),
      child: Text(nextText, style: TextStyle(fontSize: isMobile ? 12 : 14)),
    );
  }
}