import 'package:flutter/material.dart';
import 'checkout_page.dart';

class CartPage extends StatefulWidget {
  final List cartItems;
  final String userId;
  final String userName;

  const CartPage({
    super.key, 
    required this.cartItems, 
    required this.userId, 
    required this.userName
  });

  @override
  State<CartPage> createState() => _CartPageState();
}

class _CartPageState extends State<CartPage> {
  
  double getTotalPrice() {
    double total = 0;
    for (var item in widget.cartItems) {
      double itemPrice = double.parse(item['price'].toString());
      if (item['selected_options'] != null) {
        for (var opt in item['selected_options']) {
          itemPrice += double.parse(opt['extra_price'].toString());
        }
      }
      total += itemPrice;
    }
    return total;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFBFBFB),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        centerTitle: true,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios, color: Colors.black, size: 20),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text("My Cart", 
          style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold, fontSize: 18)),
      ),
      body: widget.cartItems.isEmpty
          ? _buildEmptyCart()
          : Column(
              children: [
                Expanded(
                  child: ListView.builder(
                    padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                    itemCount: widget.cartItems.length,
                    itemBuilder: (context, index) {
                      var item = widget.cartItems[index];
                      List opts = item['selected_options'] ?? [];

                      return Container(
                        margin: const EdgeInsets.only(bottom: 15),
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(20),
                          boxShadow: [
                            BoxShadow(color: Colors.black.withOpacity(0.03), blurRadius: 10, offset: const Offset(0, 4))
                          ],
                        ),
                        child: Row(
                          children: [
                            Container(
                              width: 70, height: 70,
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(15),
                                image: DecorationImage(
                                  image: NetworkImage("http://localhost/flutter_project_food/php_api/images/${item['image']}"),
                                  fit: BoxFit.cover,
                                ),
                              ),
                            ),
                            const SizedBox(width: 15),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(item['menu_name'], 
                                    style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
                                  if (opts.isNotEmpty)
                                    Padding(
                                      padding: const EdgeInsets.only(top: 4),
                                      // แก้ไข Type Error ตรงนี้โดยการแปลง (e as Map)
                                      child: Text("Topping: ${opts.map((e) => (e as Map)['value_name']).join(', ')}", 
                                        style: const TextStyle(fontSize: 11, color: Colors.grey)),
                                    ),
                                  const SizedBox(height: 8),
                                  Text("฿${item['price']}", 
                                    style: const TextStyle(color: Colors.red, fontWeight: FontWeight.bold)),
                                ],
                              ),
                            ),
                            IconButton(
                              icon: const Icon(Icons.delete_outline, color: Colors.red, size: 22),
                              onPressed: () => setState(() => widget.cartItems.removeAt(index)),
                            ),
                          ],
                        ),
                      );
                    },
                  ),
                ),
                _buildSummarySection(),
              ],
            ),
    );
  }

  Widget _buildEmptyCart() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.shopping_basket_outlined, size: 80, color: Colors.grey[300]),
          const SizedBox(height: 20),
          const Text("ตะกร้าของคุณว่างเปล่า", style: TextStyle(color: Colors.grey, fontSize: 16)),
        ],
      ),
    );
  }

  Widget _buildSummarySection() {
    return Container(
      padding: const EdgeInsets.all(25),
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(30)),
        boxShadow: [BoxShadow(color: Colors.black12, blurRadius: 15)],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text("Total Amount", style: TextStyle(fontSize: 16, color: Colors.grey)),
              Text("฿${getTotalPrice().toStringAsFixed(2)}", 
                style: const TextStyle(fontSize: 22, color: Colors.red, fontWeight: FontWeight.bold)),
            ],
          ),
          const SizedBox(height: 20),
          SizedBox(
            width: double.infinity,
            height: 55,
            child: ElevatedButton(
              onPressed: () async {
                if (widget.cartItems.isNotEmpty) {
                  // รอรับค่าจากการไปหน้า Checkout
                  final bool? isOrderSuccess = await Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => CheckoutPage(
                        totalPrice: getTotalPrice(),
                        cartItems: widget.cartItems,
                        userId: widget.userId,
                        userName: widget.userName,
                      ),
                    ),
                  );

                  // ถ้าชำระเงินสำเร็จ ให้เคลียร์ตะกร้า
                  if (isOrderSuccess == true) {
                    setState(() {
                      widget.cartItems.clear();
                    });
                  }
                }
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.red,
                elevation: 0,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
              ),
              child: const Text("Confirm Order", 
                style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold)),
            ),
          ),
        ],
      ),
    );
  }
}