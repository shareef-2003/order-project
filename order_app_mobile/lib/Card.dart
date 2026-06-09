import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:order_app/Orders.dart';
import 'package:order_app/const/URL.dart';
import 'package:order_app/const/color.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';

class MainCard extends StatefulWidget {
  const MainCard({super.key});

  @override
  State<MainCard> createState() => _MainCardState();
}

class _MainCardState extends State<MainCard> {
  String? _token; // متغير لتخزين التوكن
  List<dynamic>? _cartContent; // متغير لتخزين محتوى السلة

  @override
  void initState() {
    super.initState();
    loadTokenAndFetchCartContent(); // استدعاء الدالة لتحميل التوكن وجلب محتوى السلة
  }

  Future<void> loadTokenAndFetchCartContent() async {
    final prefs = await SharedPreferences.getInstance();
    _token = prefs.getString('token'); // جلب التوكن من SharedPreferences

    if (_token != null) {
      await fetchCartContent(); // جلب محتوى السلة إذا كان التوكن موجودًا
    }
  }

  Future<void> fetchCartContent() async {
    final url = Uri.parse(SHOWCARDCONTENT); // URL لجلب محتوى السلة
    final response = await http.get(
      url,
      headers: {
        'Authorization': 'Bearer $_token', // إضافة التوكن في رأس الطلب
      },
    );

    if (response.statusCode == 200) {
      setState(() {
        _cartContent = jsonDecode(response.body)['Cart_content']; // تخزين محتوى السلة
      });
    } else {
      // معالجة الأخطاء
      print('Failed to fetch cart content: ${response.statusCode}');
    }
  }

  Future<void> deleteCartItem(int id) async {
    final url = Uri.parse('$DELETEFROMCARD/$id'); // URL لحذف الكارد
    final response = await http.get(
      url,
      headers: {
        'Authorization': 'Bearer $_token', // إضافة التوكن في رأس الطلب
      },
    );

    if (response.statusCode == 200) {
      // إعادة تحميل محتوى السلة بعد الحذف
      await fetchCartContent();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Item deleted successfully!')),
      );
    } else {
      // معالجة الأخطاء
      print('Failed to delete item: ${response.statusCode}');
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed to delete item!')),
      );
    }
  }

  Future<void> navigateToHome() async {
    final url = Uri.parse(CREATEORDER); // ضع هنا URL المطلوب
    final response = await http.get(
      url,
      headers: {
        'Authorization': 'Bearer $_token', // إضافة التوكن في رأس الطلب
      },
    );

    if (response.statusCode == 200) {
        ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Created succes')),
      );
      // بعد نجاح الطلب، انتقل إلى صفحة الهوم بيج
      Navigator.of(context).push(
        MaterialPageRoute(builder: (context) => Orders()), // تعديل هنا للإنتقال إلى صفحة الهوم
      );
    } else {
      // معالجة الأخطاء
      print('Failed to navigate to home: ${response.statusCode}');
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed to navigate to home!')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: primary,
      appBar: AppBar(
        backgroundColor: primary,
        title: Text("Cart Content",style: TextStyle(fontWeight: FontWeight.bold,color: second),)),
      body: Column(
        children: [
          Expanded(
            child: _cartContent != null
                ? ListView.builder(
                    itemCount: _cartContent!.length,
                    itemBuilder: (context, index) {
                      final item = _cartContent![index];
                      return Card(
                        color: sixth,
                          shape: RoundedRectangleBorder(
                    side: BorderSide(
                        color:second,
                        width: 1.0), // Red border with 2.0 width
                    borderRadius: BorderRadius.circular(
                        8.0), // Optional: Add border radius
                  ),
                        margin: EdgeInsets.all(10),
                        child: ListTile(
                          title: Text(item['name'],style: TextStyle(color: primary),),
                          subtitle: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [

Text('Quantity: ${item['quantity']}',style: TextStyle(color: third),),
                              Text('Description: ${item['description']}',style: TextStyle(color: fifth)),
                              Text('Price: \$${item['price']}',style: TextStyle(color: forth)),
                            ],
                          ),
                          trailing: IconButton(
                            icon: Icon(Icons.delete, color: Colors.red), // أيقونة الحذف
                            onPressed: () {
                              deleteCartItem(item['id']); // استدعاء دالة الحذف
                            },
                          ),
                        ),
                      );
                    },
                  )
                : Center(child: CircularProgressIndicator()), // عرض مؤشر التحميل أثناء جلب البيانات
          ),
          Container(
            width: 200,
            height: 50,
            child: ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: third,
                shape:RoundedRectangleBorder(borderRadius: BorderRadius.circular(15))
              ),
              onPressed: navigateToHome, // استدعاء دالة الانتقال إلى الهوم بيج
              child: Text("Create Order",style: TextStyle(fontSize: 19,fontWeight: FontWeight.bold,color: primary),),
            ),
          ),
          SizedBox(height: 30,)
        ],
      ),
    );
  }
}