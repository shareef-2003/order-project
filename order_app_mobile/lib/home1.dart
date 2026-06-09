import 'package:flutter/material.dart';
import 'dart:convert'; // لتحويل JSON
import 'package:http/http.dart' as http;
import 'package:order_app/MainPage.dart';
import 'package:order_app/ProductList.dart';
import 'package:order_app/SearchPage.dart';
import 'package:order_app/const/URL.dart';
import 'package:order_app/const/color.dart';
import 'package:order_app/favorits.dart';
import 'package:shared_preferences/shared_preferences.dart';

class MainHomeContent extends StatefulWidget {
  const MainHomeContent({super.key});

  @override
  State<MainHomeContent> createState() => _MainHomeContentState();
}

class _MainHomeContentState extends State<MainHomeContent> {
  late List<bool> isFavorite; // List to track favorite status
  String? _token; // متغير لتخزين التوكن
  List<dynamic> stores = [];
  List<Map<String, dynamic>> product = [];
  final String apiUrl = GETALLPRODUCTS; // URL الخاص بك

  @override
  void initState() {
    super.initState();
    loadTokenAndFetchData(); // تحميل التوكن وجلب البيانات
  }

  Future<void> loadTokenAndFetchData() async {
    final prefs = await SharedPreferences.getInstance();
    _token = prefs.getString('token'); // جلب التوكن من SharedPreferences

    if (_token != null && _token!.isNotEmpty) {
      // إذا كانت التوكن موجودة، استدعِ دوال جلب البيانات
      await fetchStores();
      await fetchProducts();
    } else {
      print("Token is null or empty");
    }
  }

  Future<void> fetchStores() async {
    const String url = SHOWALLSTORE;
    try {
      final response = await http.get(
        Uri.parse(url),
        headers: {"Authorization": "Bearer $_token"},
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        setState(() {
          stores = data['stores'] ?? []; // تخزين البيانات المستلمة
        });
      } else {
        print("Failed to fetch stores: ${response.statusCode}");
      }
    } catch (error) {
      print("Error fetching stores: $error");
    }
  }

  Future<void> fetchProducts() async {
    try {
      final response = await http.get(
        Uri.parse(apiUrl),
        headers: {'Authorization': 'Bearer $_token'},
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        if (data['products'] != null) {
          setState(() {
            product = List<Map<String, dynamic>>.from(data['products']);
            isFavorite = List<bool>.filled(product.length, false);
          });
        }
      } else {
        print("Failed to load products. Status code: ${response.statusCode}");
      }
    } catch (error) {
      print("Error fetching products: $error");
    }
  }

  Future<void> _addToFavorites(int productId) async {
    final url = Uri.parse("$ADDTOFAVOURTE/$productId");

    try {
      final response = await http.get(
        url,
        headers: {
          'Authorization': 'Bearer $_token',
        },
      );

      if (response.statusCode == 200) {
        print("Product $productId added to favorites successfully!");
      } else {
        print(
            "Failed to add product $productId to favorites: ${response.body}");
      }
    } catch (e) {
      print("Error occurred while adding to favorites: $e");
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


  double xoffset = 0;
  double yoffset = 0;

  bool isDrawerOpen = false;

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      transform: Matrix4.translationValues(xoffset, yoffset, 0)
        ..scale(isDrawerOpen ? 0.85 : 1.00)
        ..rotateZ(isDrawerOpen ? -50 : 0),
      duration: Duration(milliseconds: 200),
      color: primary,
      height: double.infinity,
      child: SingleChildScrollView(
        child: Column(
        
          children: <Widget>[
            SizedBox(height: 50),
            Container(
              margin: EdgeInsets.symmetric(horizontal: 20),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: <Widget>[
                  isDrawerOpen
                      ? GestureDetector(
                          child: Icon(Icons.arrow_back_ios, color: second),
                          onTap: () {
                            setState(() {
                              xoffset = 0;
                              yoffset = 0;
                              isDrawerOpen = false;
                            });
                          },
                        )
                      : GestureDetector(
                          child: Icon(Icons.menu, color: second),
                          onTap: () {
                            setState(() {
                              xoffset = 290;
                              yoffset = 80;
                              isDrawerOpen = true;
                            });
                          },
                        ),
                ],
              ),
            ),
            // SizedBox(height: 10),
            Container(
              color: primary,
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const SizedBox(height: 40),
                    const Text(
                      "Shop Name",
                      style: TextStyle(
                        color: Color(0xff80ED99),
                        fontWeight: FontWeight.bold,
                        fontSize: 30,
                        decoration: TextDecoration.none
                      ),
                    ),
                    const SizedBox(height: 20),
                    Container(
                      height: 100,
                      child: stores.isEmpty
                          ? Center(
                              child: CircularProgressIndicator(
                              color: second,
                            ))
                          : ListView.builder(
                              itemCount: stores.length,
                              scrollDirection: Axis.horizontal,
                              itemBuilder: (context, index) {
                                return GestureDetector(
                                  onTap: () {
                                    Navigator.of(context)
                                        .push(MaterialPageRoute(
                                      builder: (context) => ProductList(
                                          storeId: stores[index]['id'],
                                          token: "$_token",
                                          storename: stores[index]['name']),
                                    ));
                                  },
                                  child: Container(
                                    margin: const EdgeInsets.only(right: 10),
                                    child: Column(children: [
                                      Container(
                                        margin:
                                            const EdgeInsets.only(bottom: 8),
                                        decoration: BoxDecoration(
                                          color: const Color(0xff80ED99),
                                          borderRadius:
                                              BorderRadius.circular(100),
                                        ),
                                        height: 40,
                                        width: 70,
                                        child: Center(child: Icon(Icons.shop)),
                                        padding: const EdgeInsets.all(2),
                                      ),
                                      Text(
                                        stores[index]['name'],
                                        style: const TextStyle(
                                          fontWeight: FontWeight.bold,
                                          fontSize: 18,
                                          color: Color(0xff80ED99),
                        decoration: TextDecoration.none

                                        ),
                                      )
                                    ]),
                                  ),
                                );
                              },
                            ),
                    ),
                    const SizedBox(height: 20),
                    const Text(
                      "Products",
                      style: TextStyle(
                          color: Color(0xff80ED99),
                          fontWeight: FontWeight.bold,
                          fontSize: 30,
                        decoration: TextDecoration.none
                          
                          ),
                          
                    ),
                    const SizedBox(height: 10),
                    GridView.builder(
                      itemCount: product.length,
                      physics: const NeverScrollableScrollPhysics(),
                      shrinkWrap: true,
                      gridDelegate:
                          const SliverGridDelegateWithFixedCrossAxisCount(
                              crossAxisCount: 2),
                      itemBuilder: (BuildContext context, int index) {
                        return GestureDetector(
                          onTap: () {
                            _showBottomSheet(index);
                          },
                          child: Card(
                            color: const Color(0xff80ED99),
                            child: Stack(
                              children: [
                                Padding(
                                  padding: const EdgeInsets.all(8.0),
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        product[index]['name'] ?? 'No Name',
                                        style: const TextStyle(
                                          fontWeight: FontWeight.bold,
                                          fontSize: 20,
                                        ),
                                      ),
                                      const SizedBox(height: 10),
                                      Text(
                                        "${product[index]['price'] ?? 'No Price'} \$",
                                        style: const TextStyle(
                                          fontSize: 14,
                                          color: Color.fromARGB(255, 0, 0, 0),
                                        ),
                                      ),
                                      const SizedBox(height: 10),
                                      Text(
                                        "Quantity: ${product[index]['quantity']}",
                                        style: const TextStyle(
                                          fontSize: 14,
                                          color: Colors.black54,
                                        ),
                                      ),
                                      const SizedBox(height: 10),
                                      Text(
                                        "Description: ${product[index]['description']}",
                                        style: const TextStyle(
                                          fontSize: 14,
                                          color: Colors.black54,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                Positioned(
                                  right: 8,
                                  top: 8,
                                  child: IconButton(
                                    icon: Icon(
                                      isFavorite[index]
                                          ? Icons.favorite
                                          : Icons.favorite_border_outlined,
                                      color: isFavorite[index]
                                          ? Colors.red
                                          : Colors.grey,
                                    ),
                                    onPressed: () {
                                      setState(() {
                                        isFavorite[index] = !isFavorite[index];
                                      });

                                      if (isFavorite[index]) {
                                        _addToFavorites(product[index]['id']);
                                      }
                                    },
                                  ),
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
                  ],
                ),
              ),
            )
          ],
        ),
      ),
    );
  }
}
