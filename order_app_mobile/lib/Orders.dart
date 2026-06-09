import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:order_app/const/URL.dart';
import 'package:order_app/const/color.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';

class Orders extends StatefulWidget {
  const Orders({super.key});

  @override
  State<Orders> createState() => _OrdersState();
}

class _OrdersState extends State<Orders> {
  List<dynamic>? _orders; // متغير لتخزين الأوردرات
  String? _token; // متغير لتخزين التوكن
  List<bool> _expandedOrders = []; // قائمة لتتبع حالة التوسيع لكل طلب

  @override
  void initState() {
    super.initState();
    loadTokenAndFetchOrders(); // استدعاء الدالة لتحميل التوكن وجلب الأوردرات
  }

  Future<void> loadTokenAndFetchOrders() async {
    final prefs = await SharedPreferences.getInstance();
    _token = prefs.getString('token'); // جلب التوكن من SharedPreferences

    if (_token != null) {
      await fetchOrders(); // جلب الأوردرات إذا كان التوكن موجودًا
    }
  }

  Future<void> fetchOrders() async {
    final url = Uri.parse(GETORDERS); // URL لجلب الأوردرات
    final response = await http.get(
      url,
      headers: {
        'Authorization': 'Bearer $_token', // إضافة التوكن في رأس الطلب
      },
    );

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      setState(() {
        _orders = data['orders']; // تخزين الأوردرات
        _expandedOrders = List.filled(_orders!.length, false); // إعداد حالة التوسيع
      });
    } else {
      print('Failed to fetch orders: ${response.statusCode}');
    }
  }

  Future<void> confirmOrder(int orderId) async {
    final url = Uri.parse('$CONFURMORDER/$orderId'); // URL لتأكيد الطلب
    final response = await http.get(
      url,
      headers: {
        'Authorization': 'Bearer $_token', // إضافة التوكن في رأس الطلب
        'Content-Type': 'application/json',
      },
    );

    if (response.statusCode == 200) {
      print('Order confirmed successfully');
      setState(() {
        for (var order in _orders!) {
          if (order['id'] == orderId) {
            order['status'] = 'sent';
          }
        }
      });
    } else {
      print('Failed to confirm order: ${response.statusCode}');
    }
  }

  Future<void> deleteOrder(int orderId) async {
    final url = Uri.parse('$DELETEORDER/$orderId'); // URL لتأكيد الطلب
    final response = await http.get(
      url,
      headers: {
        'Authorization': 'Bearer $_token', // إضافة التوكن في رأس الطلب
        'Content-Type': 'application/json',
      },
    );

    if (response.statusCode == 200) {
      print('Order deleted successfully');
      await fetchOrders(); // Refresh the orders list
    } else {
      print('Failed to delete order: ${response.statusCode}');
    }
  }

  Future<void> updateProductQuantity(
      int orderId, int productId, int quantity) async {
    final url = Uri.parse('$EDITEORDER/$orderId'); // URL لتحديث الكمية
    final response = await http.post(
      url,
      headers: {
        'Authorization': 'Bearer $_token', // إضافة التوكن في رأس الطلب
        'Content-Type': 'application/json',
      },
      body: jsonEncode({
        'product_id': productId,
        'quantity': quantity,
      }),
    );

    if (response.statusCode == 200) {
      print('Product quantity updated successfully');
      setState(() {
        for (var order in _orders!) {
          if (order['id'] == orderId) {
            for (var product in order['products']) {
              if (product['id'] == productId) {
                product['quantity'] = quantity;
              }
            }
          }
        }
      });
    } else {
      print('Failed to update product quantity: ${response.statusCode}');
    }
  }

  void showEditProductDialog(int orderId, List<dynamic> products) {

showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Text('Edit Products'),
          content: SingleChildScrollView(
            child: Column(
              children: products.map<Widget>((product) {
                final int productId = product['id'];
                final TextEditingController quantityController =
                    TextEditingController(
                  text: product['quantity'].toString(),
                );

                return Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(product['name']),
                    Row(
                      children: [
                        SizedBox(
                          width: 50,
                          child: TextField(
                            controller: quantityController,
                            keyboardType: TextInputType.number,
                            decoration: InputDecoration(
                              hintText: 'Qty',
                            ),
                          ),
                        ),
                        IconButton(
                          icon: Icon(Icons.check, color: Colors.green),
                          onPressed: () {
                            int quantity =
                                int.tryParse(quantityController.text) ?? 0;
                            updateProductQuantity(orderId, productId, quantity);
                            Navigator.of(context).pop();
                          },
                        ),
                      ],
                    ),
                  ],
                );
              }).toList(),
            ),
          ),
          actions: [
            TextButton(
              child: Text('Close'),
              onPressed: () {
                Navigator.of(context).pop();
              },
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: primary,
      appBar: AppBar(
        backgroundColor: primary,
        title: Text(
          'My Orders',
          style: TextStyle(fontWeight: FontWeight.bold, color: second),
        ),
      ),
      body: _orders != null
          ? ListView.builder(
              itemCount: _orders!.length,
              itemBuilder: (context, index) {
                final order = _orders![index];
                bool isExpanded = _expandedOrders[index];
                bool isConfirmed = order['status'] == 'sent';

                return GestureDetector(
                  onTap: () {
                    setState(() {
                      _expandedOrders[index] = !_expandedOrders[index];
                    });
                  },
                  child: Card(
                    color: sixth,
                    margin: EdgeInsets.all(10),
                    shape: RoundedRectangleBorder(
                      side: BorderSide(color: second, width: 1.0),
                      borderRadius: BorderRadius.circular(8.0),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(8.0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text('Order ID: ${order['id']}',
                                  style: TextStyle(
                                      fontWeight: FontWeight.bold,
                                      color: primary)),
                              if (!isConfirmed)

Row(
                                  children: [
                                    IconButton(
                                      icon: Icon(Icons.check,
                                          color: Colors.green),
                                      onPressed: () {
                                        confirmOrder(order['id']);
                                      },
                                    ),
                                    IconButton(
                                      icon: Icon(Icons.edit),
                                      onPressed: () {
                                        showEditProductDialog(
                                            order['id'], order['products']);
                                      },
                                    ),
                                    IconButton(
                                      icon: Icon(Icons.delete,
                                          color: Colors.red),
                                      onPressed: () {
                                        deleteOrder(order['id']);
                                      },
                                    ),
                                  ],
                                ),
                            ],
                          ),
                          Text('Status: ${order['status']}',
                              style: TextStyle(color: Colors.green)),
                          Text(
                            'Created At: ${order['created_at']}',
                            style: TextStyle(color: fifth),
                          ),
                          if (isExpanded) ...[
                            SizedBox(height: 10),
                            Divider(color: second),
                            Text('Products:',
                                style: TextStyle(
                                    fontWeight: FontWeight.bold, color: forth)),
                            ...order['products'].map<Widget>((product) {
                              return Padding(
                                padding: const EdgeInsets.only(left: 8.0),
                                child: Text(
                                  ' - ${product['name']} (Qty: ${product['quantity']}, Price: \$${product['price']})',
                                  style: TextStyle(color: fifth),
                                ),
                              );
                            }).toList(),
                          ],
                        ],
                      ),
                    ),
                  ),
                );
              },
            )
          : Center(
              child: CircularProgressIndicator(),
            ),
    );
  }
}