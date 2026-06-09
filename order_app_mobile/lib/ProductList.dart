import 'dart:convert'; // لتحويل JSON
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:order_app/const/URL.dart';
import 'package:order_app/const/color.dart';

class ProductList extends StatefulWidget {
  final int storeId;
  final String token;
  final String storename;

  ProductList(
      {required this.storeId, required this.token, required this.storename});

  @override
  _ProductListState createState() => _ProductListState();
}

class _ProductListState extends State<ProductList> {
  List<dynamic> products = [];
  List<bool> favorites = []; // قائمة لتتبع حالة المفضلات

  @override
  void initState() {
    super.initState();
    fetchProducts();
  }

  Future<void> fetchProducts() async {
    final String url =
        "$GETSTOREPRODUCTS/${widget.storeId}";
    const String token = "9|a29JJzllf6smWPbLpyiaT566gQlgCriuyCEuLseG5007228d";
    try {
      final response = await http.get(
        Uri.parse(url),
        headers: {"Authorization": "Bearer ${widget.token}"},
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        if (data != null && data['products'] != null) {
          setState(() {
            products = data['products']; // تخزين البيانات المستلمة
            favorites = List<bool>.filled(
                products.length, false); // إعداد قائمة المفضلات
          });
        } else {
          print("No products found in the response.");
        }
      } else {
        print("Failed to fetch products: ${response.statusCode}");
      }
    } catch (error) {
      print("Error fetching products: $error");
    }
  }

  Future<void> removeFromFavorites(int productId, int index) async {
    final String url =
        "$DELETEFROMEFAVOURATE/$productId";

    try {
      print("Attempting to remove product with ID: $productId");
      print("Request URL: $url");
      print("Authorization Token: ${widget.token}");

      final response = await http.get(
        Uri.parse(url),
        headers: {"Authorization": "Bearer ${widget.token}"},
      );

      print("Response status: ${response.statusCode}");
      print("Response body: ${response.body}");

      if (response.statusCode == 200) {
        setState(() {
          favorites[index] = false;
        });
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          content: Text("Product $productId removed from favorites!"),
          backgroundColor: Colors.green,
        ));
      } else {
        print("Failed to remove from favorites: ${response.body}");
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          content: Text("Failed to remove product from favorites."),
          backgroundColor: Colors.red,
        ));
      }
    } catch (error) {
      print("Error removing from favorites: $error");
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text("Error occurred while removing from favorites."),
        backgroundColor: Colors.red,
      ));
    }
  }

  Future<void> addToFavorites(int productId, int index) async {
    final String url =
        "$ADDTOFAVOURATE/$productId"; // رابط API الخاص بالمفضلات
    const String token = "9|a29JJzllf6smWPbLpyiaT566gQlgCriuyCEuLseG5007228d";
    try {
      final response = await http.get(
        Uri.parse(url),
        headers: {"Authorization": "Bearer ${widget.token}"},
      );

      if (response.statusCode == 200) {
        setState(() {
          favorites[index] = true; // تغيير حالة المنتج المحدد فقط
        });
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          content: Text("Product $productId added to favorites!"),
          backgroundColor: Colors.green,
        ));
      } else {
        print("Failed to add to favorites: ${response.body}");
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          content: Text("Failed to add product to favorites."),
          backgroundColor: Colors.red,
        ));
      }
    } catch (error) {
      print("Error adding to favorites: $error");
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text("Error occurred while adding to favorites."),
        backgroundColor: Colors.red,
      ));
    }
  }

  void _showBottomSheet(int index) {
    if (index < 0 || index >= products.length) {
      print("Invalid product index.");
      return;
    }

    final product = products[index];

    showModalBottomSheet(
      context: context,
      builder: (BuildContext context) {
        return Container(
          width: 300,
          height: 600,
          padding: EdgeInsets.only(top: 20),
          decoration: BoxDecoration(
              color: second,
              borderRadius: BorderRadius.only(
                  topLeft: Radius.circular(20), topRight: Radius.circular(20))),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              Container(
                child: Column(
                  children: [
                    Text(
                      "${product['name'] ?? 'Unknown Product'}",
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 28,
                      ),
                    ),
                    const SizedBox(height: 10),
                    Text(
                      "Available ${product['quantity'] ?? 0}",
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
                    "${product['price'] ?? 'N/A'}",
                    style: const TextStyle(
                      fontSize: 20,
                      color: Colors.black,
                    ),
                  ),
                  Container(
                      width: 100,
                      child: TextFormField(
                        keyboardType: TextInputType.numberWithOptions(),
                        decoration: InputDecoration(
                            hintText: "quantity:1",
                            hintStyle: TextStyle(color: Colors.black54)),
                      ))
                ],
              ),
              Text(
                product['description'] ?? 'No description available',
                style: TextStyle(fontSize: 20),
              ),
              const SizedBox(height: 30),
              Container(
                width: 200,
                height: 45,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(backgroundColor: primary),
                  onPressed: () {
                    _addToCart(product['id']); // استدعاء دالة الإضافة للسلة
                  },
                  child: Text(
                    "Add To Cart",
                    style: TextStyle(
                        color: second,
                        fontSize: 16,
                        fontWeight: FontWeight.bold),
                  ),
                ),
              ),
              SizedBox(
                height: 5,
              )
            ],
          ),
        );
      },
    );
  }

  void _addToCart(int productId) async {
    final url = Uri.parse(ADDTOCARD);

    try {
      final response = await http.post(
        url,
        headers: {
          'Authorization': 'Bearer ${widget.token}',
          'Content-Type': 'application/json',
        },
        body: jsonEncode({
          'product_id': productId,
          'quantity': 1,
        }),
      );

      if (response.statusCode == 200) {
        print("Product $productId added to cart successfully!");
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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: primary,
      appBar: AppBar(
        title: Text(
          'Products of store ${widget.storename}',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        backgroundColor: second,
      ),
      body: products.isEmpty
          ? Center(
              child: CircularProgressIndicator(
              color: second,
            ))
          : Padding(
              padding: const EdgeInsets.all(8.0),
              child: GridView.builder(
                itemCount: products.length,
                physics: const NeverScrollableScrollPhysics(),
                shrinkWrap: true,
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  crossAxisSpacing: 10,
                  mainAxisSpacing: 10,
                  childAspectRatio: 3 / 3,
                ),
                itemBuilder: (BuildContext context, int index) {
                  final product = products[index];
                  return GestureDetector(
                    onTap: () {
                      _showBottomSheet(index);
                    },
                    child: Card(
                      color: second,
                      child: Stack(
                        children: [
                          Padding(
                            padding: const EdgeInsets.all(8.0),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  product['name'] ?? "Unknown",
                                  style: const TextStyle(
                                    fontWeight: FontWeight.bold,
                                    fontSize: 20,
                                  ),
                                ),
                                const SizedBox(height: 10),
                                Text(
                                  "Price: ${product['price']} \$",
                                  style: const TextStyle(
                                    fontSize: 14,
                                    color: Colors.black,
                                  ),
                                ),
                                const SizedBox(height: 10),
                                Text(
                                  "Quantity: ${product['quantity'] ?? 0}",
                                  style: const TextStyle(
                                    fontSize: 14,
                                    color: Colors.black54,
                                  ),
                                ),
                                const SizedBox(height: 10),
                                Text(
                                  "Description: ${product['description'] ?? 'No description'}",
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
                                favorites[index]
                                    ? Icons.favorite
                                    : Icons
                                        .favorite_border_outlined, // تغيّر حسب حالة المفضلات
                                color:
                                    favorites[index] ? Colors.red : Colors.grey,
                              ),
                              onPressed: () {
                                if (favorites[index]) {
                                  // إذا كان المنتج مضافًا إلى المفضلات
                                  removeFromFavorites(
                                      products[index]['id'], index);
                                } else {
                                  // إذا لم يكن المنتج مضافًا إلى المفضلات
                                  addToFavorites(products[index]['id'], index);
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
    );
  }
}
