import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

class OrderPage extends StatefulWidget {
  final Map menu;

  const OrderPage({super.key, required this.menu});

  @override
  State<OrderPage> createState() => _OrderPageState();
}

class _OrderPageState extends State<OrderPage> {

  int qty = 1;

  Future<void> order() async {
    var url = Uri.parse("http://localhost/flutter_project_food/php_api/create_order.php");

    await http.post(url, body: {
      "customer_id": "1",
      "total_price": (qty * int.parse(widget.menu['price'])).toString()
    });

    ScaffoldMessenger.of(context)
      .showSnackBar(const SnackBar(content: Text("Order Success")));
  }

  @override
  Widget build(BuildContext context) {

    int total = qty * int.parse(widget.menu['price']);

    return Scaffold(
      appBar: AppBar(title: const Text("Order"), backgroundColor: Colors.red),

      body: Column(
        children: [
          Text(widget.menu['menu_name']),
          Text("ราคา ${widget.menu['price']}"),

          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              IconButton(onPressed: (){
                if(qty>1) setState(()=>qty--);
              }, icon: const Icon(Icons.remove)),

              Text("$qty"),

              IconButton(onPressed: (){
                setState(()=>qty++);
              }, icon: const Icon(Icons.add)),
            ],
          ),

          Text("รวม $total บาท"),

          ElevatedButton(
            onPressed: order,
            child: const Text("ยืนยัน"),
          )
        ],
      ),
    );
  }
}