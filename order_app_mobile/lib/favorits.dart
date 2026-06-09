import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:order_app/const/URL.dart';
import 'dart:convert';

import 'package:order_app/const/color.dart';
import 'package:shared_preferences/shared_preferences.dart';

class FavoritsPage extends StatefulWidget {
  const FavoritsPage({super.key});

  @override
  State<FavoritsPage> createState() => _FavoritsPageState();
}

class _FavoritsPageState extends State<FavoritsPage> {
  List<Map<String, dynamic>> favoriteProducts = [];
  bool isLoading = true;
  String? _token; // متغير لتخزين التوكن


  @override
  void initState() {
    super.initState();
    fetchFavoriteProducts();
    loadTokenAndFetchData(); // تحميل التوكن وجلب البيانات

  }



  Future<void> loadTokenAndFetchData() async {
    final prefs = await SharedPreferences.getInstance();
    _token = prefs.getString('token'); // جلب التوكن من SharedPreferences

    if (_token != null && _token!.isNotEmpty) {
      // إذا كانت التوكن موجودة، استدعِ دوال جلب البيانات
      await fetchFavoriteProducts();
    } else {
      print("Token is null or empty");
    }
  }





void _addToCart(int productId, int quantity) async {
  final url = Uri.parse(ADDTOCARD);

  try {
    final response = await http.post(
      url,
      headers: {
        'Authorization': 'Bearer $_token',
        'Content-Type': 'application/json',
      },
      body: jsonEncode({
        'product_id': productId,
        'quantity': quantity, // إرسال الكمية المدخلة
      }),
    );

    if (response.statusCode == 200) {
      print("Product $productId added to cart successfully!");

      // إغلاق BottomSheet
      Navigator.pop(context);

      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text("Product added to cart!"),
        backgroundColor: Colors.green,
      ));
    } else {
      print("Failed to add product $productId to cart: ${response.body}");
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text("Failed to add to cart"),
        backgroundColor: Colors.red,
      ));
    }
  } catch (e) {
    print("Error occurred while adding to cart: $e");
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Text("Error adding to cart"),
      backgroundColor: Colors.red,
    ));
  }
}

  List<Map<String, dynamic>> product = [];
  final String apiUrl =
      GETALLPRODUCTS; // URL الخاص بك


void _showBottomSheet(int index) {
  final TextEditingController _quantityController = TextEditingController();
  bool _isInvalidQuantity = false; // لمراقبة صحة الكمية المدخلة

  showModalBottomSheet(
    context: context,
    builder: (BuildContext context) {
      return StatefulBuilder(
        builder: (BuildContext context, StateSetter setState) {
          return Container(
            width: 300,
            height: 600,
            padding: EdgeInsets.only(top: 20),
            decoration: BoxDecoration(
              color: second,
              borderRadius: BorderRadius.only(
                topLeft: Radius.circular(20),
                topRight: Radius.circular(20),
              ),
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                Container(
                  child: Column(
                    children: [
                      Text(
                        product[index]['name']!,
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 28,
                        ),
                      ),
                      const SizedBox(height: 10),
                      Text(
                        "Available ${product[index]['quantity']}",
                        style: const TextStyle(
                          fontSize: 18,
                          color: Colors.black54,
                        ),
                      ),
                    ],
                  ),
                ),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [
                    Text(
                      "${product[index]['price']!}",
                      style: const TextStyle(
                        fontSize: 20,
                        color: Colors.black,
                      ),
                    ),
                    Container(
                      width: 100,
                      child: TextFormField(
                        controller: _quantityController,
                        keyboardType: TextInputType.number,
                        decoration: InputDecoration(
                          hintText: "quantity:1",
                          hintStyle: TextStyle(color: Colors.black54),
                          focusedBorder: OutlineInputBorder(
                            borderSide: BorderSide(
                              color: _isInvalidQuantity
                                  ? Colors.red
                                  : primary, // تغيير اللون حسب صحة الكمية

),
                          ),
                          enabledBorder: OutlineInputBorder(
                            borderSide: BorderSide(
                              color: _isInvalidQuantity
                                  ? Colors.red
                                  : Colors.black54, // تغيير اللون حسب الحالة
                            ),
                          ),
                        ),
                        onChanged: (value) {
                          setState(() {
                            final enteredQuantity = int.tryParse(value) ?? 0;
                            final availableQuantity =
                                product[index]['quantity'] as int; // الكمية المتوفرة
                            _isInvalidQuantity =
                                enteredQuantity > availableQuantity;
                          });
                        },
                      ),
                    ),
                  ],
                ),
                if (_isInvalidQuantity)
                  Text(
                    "Quantity exceeds available stock.",
                    style: TextStyle(color: Colors.red, fontSize: 14),
                  ),
                Text(
                  product[index]['description']!,
                  style: TextStyle(fontSize: 20),
                ),
                const SizedBox(height: 30),
                Container(
                  width: 200,
                  height: 45,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(backgroundColor: primary),
                    onPressed: _isInvalidQuantity
                        ? null // تعطيل الزر إذا كانت الكمية غير صحيحة
                        : () {
                            final enteredQuantity =
                                int.tryParse(_quantityController.text) ??
                                    1; // الكمية المدخلة أو القيمة الافتراضية
                            _addToCart(product[index]['id'], enteredQuantity);
                          },
                    child: Text(
                      "Add To Cart",
                      style: TextStyle(
                        color: second,
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
                SizedBox(
                  height: 5,
                ),
              ],
            ),
          );
        },
      );
    },
  );
}




  Future<void> fetchFavoriteProducts() async {
    final url = Uri.parse(SHOWFAVOURITE);

    try {
      final response = await http.get(
        url,
        headers: {
          'Authorization': 'Bearer $_token',
        },
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        setState(() {
          favoriteProducts = List<Map<String, dynamic>>.from(data['products']);
          isLoading = false;
        });
      } else {
        throw Exception('Failed to load favorites');
      }
    } 
    catch (error) {
    //   setState(() {
    //     isLoading = false;
    //   });
    //   print("Error fetching favorite products: $error");
    }
  }

  Future<void> deleteFromFavourite(int productId) async {
    final url = Uri.parse(
        "$DELETEFROMFAVOURTE/$productId");
  
    try {
      final response = await http.get(
        url,
        headers: {
          'Authorization': 'Bearer $_token',
        },
      );

      if (response.statusCode == 200) {
        setState(() {
          favoriteProducts.removeWhere((product) => product['id'] == productId);
        });
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text("Product removed from favorites successfully!"),
            backgroundColor: Colors.green,
          ),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text("Failed to remove product from favorites."),
            backgroundColor: Colors.red,
          ),
        );
      }
    } catch (error) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text("Error removing product from favorites."),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: primary,
      appBar: AppBar(
        backgroundColor: second,
        title: const Text("Favorite Products"),
      ),
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : favoriteProducts.isEmpty
              ? Center(
                  child: Text(
                  "No favorite products found.",
                  style: TextStyle(color: second),
                ))
              : GridView.builder(
                  itemCount: favoriteProducts.length,
                  physics: const NeverScrollableScrollPhysics(),
                  shrinkWrap: true,
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2, // عدد الأعمدة في الشبكة
                    mainAxisSpacing: 0, // المسافة بين الصفوف
                    crossAxisSpacing:0, // المسافة بين الأعمدة
                    childAspectRatio: 1, // النسبة بين العرض والارتفاع
                  ),
                  itemBuilder: (BuildContext context, int index) {
                    final product = favoriteProducts[index];
                    return Padding(
                      padding: const EdgeInsets.all(8),
                      child: GestureDetector(
                        onTap: () {
                          _showBottomSheet(
                              index); // عرض تفاصيل المنتج في مربع حوار
                        },
                        child: Container(
                          child: Card(
                            color: const Color(0xff80ED99),
                            child: Stack(
                              children: [
                                Padding(
                                  padding: const EdgeInsets.all(5.0),
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Text(
                                        product['name'],
                                        style: const TextStyle(
                                          fontWeight: FontWeight.bold,
                                          fontSize: 20,
                                        ),
                                      ),
                                      const SizedBox(height: 10),
                                      Text(
                                        "Price: \$${product['price']}",
                                        style: const TextStyle(
                                          fontSize: 14,
                                          color: Colors.black,
                                        ),
                                      ),
                                      const SizedBox(height: 10),
                                      Text(
                                        "Quantity: ${product['quantity']}",
                                        style: const TextStyle(
                                          fontSize: 14,
                                          color: Colors.black54,
                                        ),
                                      ),
                                      const SizedBox(height: 10),
                                      Text(
                                        "Description: ${product['description']}",
                                        style: const TextStyle(
                                          fontSize: 14,
                                          color: Colors.black54,
                                        ),
                                        maxLines: 2, // عدد السطور المسموح بها
                                        overflow: TextOverflow
                                            .ellipsis, // ثلاث نقاط عند تجاوز النص
                                      ),
                                    ],
                                  ),
                                ),
                                Positioned(
                                  right: 8,
                                  top: 8,
                                  child: IconButton(
                                    icon: const Icon(
                                      Icons.favorite,
                                      color: Colors.red,
                                    ),
                                    onPressed: () {
                                      deleteFromFavourite(product['id']);
                                    },
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    );
                  },
                ),
    );
  }
}
