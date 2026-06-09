import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:order_app/ProductList.dart';
import 'package:order_app/const/URL.dart';
import 'package:order_app/const/color.dart';
import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';


class Searchpage extends StatefulWidget {
  const Searchpage({super.key});

  @override
  State<Searchpage> createState() => _SearchpageState();
}

class _SearchpageState extends State<Searchpage> {
  List<Map<String, dynamic>> favoriteProducts = [];
  TextEditingController _controller = TextEditingController();
  List<dynamic> stores = [];
  List<dynamic> products = [];
  List<dynamic> searchResults = [];
  List<bool> favorites = []; // List to track favorite items
  bool isSearchingStores = true;
  String? _token; // متغير لتخزين التوكن


  @override
  void initState() {
    super.initState();
    fetchStores();
    fetchProducts();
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






  Future<void> _addToFavorites(int productId) async {
    final url =
        Uri.parse("$ADDTOFAVOURATE/$productId");
  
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

  Future<void> deleteFromFavourite(int productId) async {
    final url = Uri.parse(
        "$DELETEFROMEFAVOURATE/$productId");
    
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

  Future<void> fetchStores() async {
    final url = Uri.parse(SHOWALLSTORE);
    try {
      final response = await http.get(url, headers: {
        'Authorization': 'Bearer $_token',
      });

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        setState(() {
          stores = data['stores'];
          favorites = List<bool>.filled(stores.length, false);
        });
      } else {
        throw Exception("Failed to load stores");
      }
    } catch (error) {
      print("Error fetching stores: $error");
    }
  }

  Future<void> fetchProducts() async {
    final url = Uri.parse(GETALLPRODUCTS);
    try {
      final response = await http.get(url, headers: {
        'Authorization': 'Bearer $_token',
      });

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        setState(() {
          products = data['products'];
          favorites = List<bool>.filled(products.length, false);
        });
      } else {
        throw Exception("Failed to load products");
      }
    } catch (error) {
      print("Error fetching products: $error");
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



  void performSearch(String query) {
    if (query.isEmpty) {
      setState(() {
        searchResults = [];
        favorites = []; // Clear favorites as well
      });
      return;
    }

    setState(() {
      searchResults = isSearchingStores
          ? stores
              .where((store) =>
                  store['name'].toLowerCase().contains(query.toLowerCase()))
              .toList()
          : products
              .where((product) =>
                  product['name'].toLowerCase().contains(query.toLowerCase()))
              .toList();

      // Update favorites to match searchResults length
      favorites = List<bool>.filled(searchResults.length, false);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          "Search",
          style: TextStyle(color: second),
        ),
        backgroundColor: primary,
        actions: [
          Switch(
            value: isSearchingStores,
            onChanged: (value) {
              setState(() {
                isSearchingStores = value;
                _controller.clear();
                searchResults = [];
              });
            },
            activeColor: second,
            inactiveThumbColor: Colors.red,
            inactiveTrackColor: Colors.redAccent,
          ),
          Padding(
            padding: const EdgeInsets.only(right: 16.0),
            child: Center(
              child: Text(
                isSearchingStores ? "Stores" : "Products",
                style: const TextStyle(color: Colors.white),
              ),
            ),
          ),
        ],
      ),
      body: Container(
        color: primary,
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.all(16.0),
              child: TextField(
                controller: _controller,
                cursorColor: second,
                keyboardType: TextInputType.text,
                style: TextStyle(color: second),
                onChanged: performSearch,
                decoration: InputDecoration(
                  hintText:
                      isSearchingStores ? "Search Stores" : "Search Products",
                  hintStyle: TextStyle(color: second),
                  border: OutlineInputBorder(),
                  focusedBorder: OutlineInputBorder(
                    borderSide: BorderSide(color: Color(0xff80ED99), width: 3),
                    borderRadius: BorderRadius.circular(50),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(50),
                    borderSide: BorderSide(color: Color(0xff80ED99)),
                  ),
                  suffixIcon: Icon(Icons.search, size: 40, color: second),
                  filled: true,
                  fillColor: primary,
                ),
              ),
            ),
            Expanded(
              child: searchResults.isEmpty
                  ? Center(
                      child: Text(
                      "No results found",
                      style: TextStyle(color: second),
                    ))
                  : Padding(
                      padding: const EdgeInsets.all(8.0),
                      child: GridView.builder(
                        gridDelegate:
                            const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 2,
                          mainAxisSpacing: 8.0,
                          crossAxisSpacing: 8.0,
                          childAspectRatio: 1,
                        ),
                        itemCount: searchResults.length,
                        itemBuilder: (context, index) {
                          final item = searchResults[index];
                          final isFavorite = favorites[index];
                          return GestureDetector(
                            onTap: () {
                              if (isSearchingStores) {
                                // الانتقال إلى واجهة ProductList وتمرير معرف المتجر
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (context) => ProductList(
                                      storeId: searchResults[index]['id'],
                                      token:"$_token",
                                      storename: stores[index]['name'],
                                    ),
                                  ),
                                );
                              } else {
                                print(
                                    "Product clicked: ${searchResults[index]['name']}");

                                _showBottomSheet(index);
                              }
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
                                          isSearchingStores
                                              ? item['name']
                                              : item['name'],
                                          style: const TextStyle(
                                            fontWeight: FontWeight.bold,
                                            fontSize: 17,
                                          ),
                                        ),
                                        Text(
                                          "pr ${searchResults[index]['price']}",
                                          style: const TextStyle(
                                            fontSize: 14,
                                            color: Color.fromARGB(255, 0, 0, 0),
                                          ),
                                        ),
                                        const SizedBox(height: 10),
                                        Text(
                                          "Quantity: ${searchResults[index]['quantity']}",
                                          style: const TextStyle(
                                            fontSize: 14,
                                            color: Colors.black54,
                                          ),
                                        ),
                                        const SizedBox(height: 10),
                                        Text(
                                          "Description: ${searchResults[index]['description']}",
                                          style: const TextStyle(
                                            fontSize: 14,
                                            color: Colors.black54,
                                          ),
                                        ),
                                        const SizedBox(height: 10),
                                        if (isSearchingStores)
                                          Text(
                                            "Location: ${item['location']}",
                                            style: const TextStyle(
                                              fontSize: 14,
                                              color: Colors.black,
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
                                        favorites[index]
                                            ? Icons.favorite
                                            : Icons.favorite_border_outlined,
                                        color: favorites[index]
                                            ? Colors.red
                                            : Colors.grey,
                                      ),
                                      onPressed: () {
                                        setState(() {
                                          favorites[index] = !favorites[index];
                                        });

                                        if (favorites[index]) {
                                          // Call the API to add to favorites
                                          _addToFavorites(
                                              searchResults[index]['id']);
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
                    ),
            ),
          ],
        ),
      ),
    );
  }
}
