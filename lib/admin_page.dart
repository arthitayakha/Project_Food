import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'admin_sidebar.dart';
import 'manage_order_page.dart';

class AdminPage extends StatefulWidget {
  final String adminName; 
  const AdminPage({super.key, required this.adminName}); 

  @override
  State<AdminPage> createState() => _AdminPageState();
}

class _AdminPageState extends State<AdminPage> {
  static const Color primaryRed = Color(0xFFD32F2F);
  static const Color bgGrey = Color(0xFFF8F9FA);

  bool isLoading = true;
  Map stats = {
    "customers": 0, "menus": 0, "total_sales": 0, "total_orders": 0,
    "status_counts": {"pending": 0, "preparing": 0, "shipping": 0, "success": 0, "canceled": 0}
  };
  
  List weeklySales = [
    {"day": "M", "total": 0.0}, {"day": "T", "total": 0.0}, {"day": "W", "total": 0.0},
    {"day": "T", "total": 0.0}, {"day": "F", "total": 0.0}, {"day": "S", "total": 0.0}, {"day": "S", "total": 0.0},
  ];

  @override
  void initState() {
    super.initState();
    fetchDashboardData();
  }

  Future<void> fetchDashboardData() async {
    try {
      final res = await http.get(Uri.parse("http://localhost/flutter_project_food/php_api/get_dashboard_stats.php"));
      if (res.statusCode == 200) {
        if (mounted) {
          setState(() {
            var data = json.decode(res.body);
            stats = data;
            if (data['weekly_sales'] != null) {
              weeklySales = data['weekly_sales'];
            }
            isLoading = false;
          });
        }
      }
    } catch (e) {
      if (mounted) setState(() => isLoading = false);
    }
  }

  Future<void> generateReport(String type, String title) async {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (c) => const Center(child: CircularProgressIndicator(color: primaryRed)),
    );

    try {
      final res = await http.get(Uri.parse("http://localhost/flutter_project_food/php_api/get_reports.php?type=$type"));
      if (!mounted) return;
      Navigator.pop(context); 

      if (res.statusCode == 200) {
        List data = json.decode(res.body);
        _showReportModal(title, data, type); 
      }
    } catch (e) {
      if (!mounted) return;
      Navigator.pop(context);
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("เกิดข้อผิดพลาดในการดึงรายงาน")));
    }
  }

  void _showReportModal(String title, List data, String type) {
    showDialog(
      context: context,
      builder: (c) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text("📊 $title", style: const TextStyle(fontWeight: FontWeight.bold, color: primaryRed)),
        content: SizedBox(
          width: double.maxFinite,
          height: 400, 
          child: data.isEmpty 
            ? const Center(child: Text("ไม่มีข้อมูลในรายงานนี้", style: TextStyle(color: Colors.grey))) 
            : ListView.builder(
                itemCount: data.length,
                itemBuilder: (ctx, i) {
                  final item = data[i];
                  if (type == 'order_summary') {
                    return Container(
                      margin: const EdgeInsets.only(bottom: 10),
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(color: bgGrey, borderRadius: BorderRadius.circular(15)),
                      child: Row(
                        children: [
                          const CircleAvatar(backgroundColor: Colors.white, child: Icon(Icons.date_range, color: Colors.blue)),
                          const SizedBox(width: 15),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text("วันที่: ${item['order_date'] ?? '-'}", style: const TextStyle(fontWeight: FontWeight.bold)),
                                Text("จำนวน: ${item['qty']} ออเดอร์", style: const TextStyle(color: Colors.grey, fontSize: 13)),
                              ],
                            ),
                          ),
                          Text("฿${item['total']}", style: const TextStyle(color: Colors.green, fontWeight: FontWeight.bold, fontSize: 16)),
                        ],
                      ),
                    );
                  } else if (type == 'top_seller') {
                    return Container(
                      margin: const EdgeInsets.only(bottom: 10),
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(color: bgGrey, borderRadius: BorderRadius.circular(15)),
                      child: Row(
                        children: [
                          CircleAvatar(backgroundColor: Colors.orange.withOpacity(0.2), child: Text("${i+1}", style: const TextStyle(color: Colors.orange, fontWeight: FontWeight.bold))),
                          const SizedBox(width: 15),
                          Expanded(
                            child: Text("${item['menu_name']}", style: const TextStyle(fontWeight: FontWeight.bold)),
                          ),
                          Text("ขายได้ ${item['total_qty']} ชิ้น", style: const TextStyle(color: Colors.grey, fontSize: 13)),
                        ],
                      ),
                    );
                  } else {
                    return Container(
                      margin: const EdgeInsets.only(bottom: 10),
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(color: bgGrey, borderRadius: BorderRadius.circular(15)),
                      child: Row(
                        children: [
                          const CircleAvatar(backgroundColor: Colors.white, child: Icon(Icons.person, color: Colors.purple)),
                          const SizedBox(width: 15),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text("ลูกค้า: ${item['name']}", style: const TextStyle(fontWeight: FontWeight.bold)),
                                Text("เมนูโปรด: ${item['menu_name']}", style: const TextStyle(color: Colors.grey, fontSize: 13)),
                              ],
                            ),
                          ),
                          Text("สั่ง ${item['buy_count']} ครั้ง", style: const TextStyle(color: primaryRed, fontWeight: FontWeight.bold, fontSize: 14)),
                        ],
                      ),
                    );
                  }
                }
              ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(c), 
            child: const Text("ปิด", style: TextStyle(color: Colors.grey, fontSize: 16))
          )
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    double screenWidth = MediaQuery.of(context).size.width;
    bool isMobile = screenWidth < 800;

    return Scaffold(
      backgroundColor: bgGrey,
      body: Flex(
        direction: isMobile ? Axis.vertical : Axis.horizontal,
        children: [
          isMobile 
            ? SizedBox(height: 100, child: AdminSidebar(currentRoute: 'Dashboard', adminName: widget.adminName))
            : AdminSidebar(currentRoute: 'Dashboard', adminName: widget.adminName),
          
          Expanded(
            child: SingleChildScrollView(
              padding: EdgeInsets.all(isMobile ? 15 : 30),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildHeader(),
                  const SizedBox(height: 30),
                  
                  Wrap(
                    spacing: 15,
                    runSpacing: 15,
                    children: [
                      _buildStatCard("Customers", stats['customers'].toString(), Icons.people, Colors.blue, isMobile),
                      _buildStatCard("Total Food", stats['menus'].toString(), Icons.restaurant_menu, Colors.orange, isMobile),
                      _buildStatCard("Total Sales", "฿${stats['total_sales']}", Icons.monetization_on, Colors.green, isMobile),
                      _buildStatCard("Orders", stats['total_orders'].toString(), Icons.shopping_cart, primaryRed, isMobile),
                    ],
                  ),

                  const SizedBox(height: 30),
                  
                  Flex(
                    direction: isMobile ? Axis.vertical : Axis.horizontal,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        flex: isMobile ? 0 : 2,
                        child: Column(
                          children: [
                            _buildRealSellerChart(),
                            const SizedBox(height: 25),
                            _buildStatusGrid(isMobile),
                          ],
                        ),
                      ),
                      if (!isMobile) const SizedBox(width: 25),
                      if (isMobile) const SizedBox(height: 25),
                      Expanded(
                        flex: isMobile ? 0 : 1, 
                        child: _buildReportSection()
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRealSellerChart() {
    List<double> chartData = weeklySales.map<double>((e) => double.parse(e['total'].toString())).toList();

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(25),
      decoration: BoxDecoration(
        gradient: const LinearGradient(colors: [primaryRed, Color(0xFFE57373)]),
        borderRadius: BorderRadius.circular(30),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text("7 Days Sales Performance", style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)),
          const SizedBox(height: 30),
          SizedBox(
            height: 120, 
            width: double.infinity, 
            child: CustomPaint(painter: RealChartPainter(data: chartData))
          ),
          const SizedBox(height: 10),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: weeklySales.map<Widget>((dayData) {
              return Text(dayData['day'], style: const TextStyle(color: Colors.white70, fontSize: 12, fontWeight: FontWeight.bold));
            }).toList(),
          )
        ],
      ),
    );
  }

  Widget _buildStatusGrid(bool isMobile) {
    return Wrap(
      spacing: 15,
      runSpacing: 15,
      children: [
        _statusBox("Pending", "pending", stats['status_counts']['pending'].toString(), Colors.purple, isMobile),
        _statusBox("Preparing", "preparing", stats['status_counts']['preparing'].toString(), Colors.orange, isMobile),
        _statusBox("Shipping", "shipping", stats['status_counts']['shipping'].toString(), Colors.blue, isMobile),
      ],
    );
  }

  Widget _statusBox(String title, String filterKey, String count, Color color, bool isMobile) {
    return SizedBox(
      width: isMobile ? (MediaQuery.of(context).size.width - 60) / 2 : 150,
      child: InkWell(
        onTap: () => Navigator.push(context, MaterialPageRoute(builder: (c) => ManageOrderPage(initialFilter: filterKey))),
        borderRadius: BorderRadius.circular(25),
        child: Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: Colors.white, 
            borderRadius: BorderRadius.circular(25),
            border: Border.all(color: color.withOpacity(0.3), width: 1.5),
            boxShadow: [BoxShadow(color: color.withOpacity(0.1), blurRadius: 10, offset: const Offset(0, 5))]
          ),
          child: Column(
            children: [
              Text(count, style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: color)),
              Text(title, style: const TextStyle(color: Colors.grey, fontSize: 12, fontWeight: FontWeight.bold)),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildReportSection() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(25),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(30), boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.02), blurRadius: 10)]),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text("📄 Reports", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          const SizedBox(height: 20),
          _reportButton("รายงานสรุปยอดสั่งซื้อ", Icons.summarize, Colors.blue, "order_summary"),
          _reportButton("รายงานอาหารขายดี", Icons.auto_graph, Colors.orange, "top_seller"),
          _reportButton("รายงานพฤติกรรมลูกค้า", Icons.person_search, Colors.purple, "user_behavior"),
        ],
      ),
    );
  }

  Widget _reportButton(String title, IconData icon, Color color, String reportType) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: InkWell(
        onTap: () => generateReport(reportType, title),
        borderRadius: BorderRadius.circular(15),
        child: Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: bgGrey,
            borderRadius: BorderRadius.circular(15),
          ),
          child: Row(
            children: [
              CircleAvatar(backgroundColor: color.withOpacity(0.1), child: Icon(icon, color: color, size: 20)),
              const SizedBox(width: 15),
              Expanded(
                child: Text(title, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold)),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildStatCard(String title, String value, IconData icon, Color color, bool isMobile) {
    return Container(
      width: isMobile ? (MediaQuery.of(context).size.width - 60) / 2 : 200,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(25)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          CircleAvatar(backgroundColor: color.withOpacity(0.1), child: Icon(icon, color: color)),
          const SizedBox(height: 15),
          Text(title, style: const TextStyle(color: Colors.grey, fontSize: 13)),
          Text(value, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }

  Widget _buildHeader() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text("Admin Dashboard", style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold)),
        Text("Welcome, Admin  ${widget.adminName} ", style: const TextStyle(color: Colors.grey)),
      ],
    );
  }
}

class RealChartPainter extends CustomPainter {
  final List<double> data;
  RealChartPainter({required this.data});

  @override
  void paint(Canvas canvas, Size size) {
    if (data.isEmpty) return;
    var paint = Paint()..color = Colors.white..style = PaintingStyle.stroke..strokeWidth = 3;
    var path = Path();

    double maxVal = data.reduce((a, b) => a > b ? a : b);
    if (maxVal == 0) maxVal = 1; 

    double stepX = size.width / (data.length - 1 > 0 ? data.length - 1 : 1);

    for (int i = 0; i < data.length; i++) {
      double x = i * stepX;
      double y = size.height - ((data[i] / maxVal) * size.height * 0.7) - (size.height * 0.15); 

      if (i == 0) {
        path.moveTo(x, y);
      } else {
        double prevX = (i - 1) * stepX;
        double prevY = size.height - ((data[i - 1] / maxVal) * size.height * 0.7) - (size.height * 0.15); 
        double controlX = (prevX + x) / 2;
        path.cubicTo(controlX, prevY, controlX, y, x, y);
      }
    }
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true; 
}