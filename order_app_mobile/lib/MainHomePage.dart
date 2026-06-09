import 'package:flutter/material.dart';
import 'package:order_app/Card.dart';
import 'package:order_app/MainPage.dart';
import 'package:order_app/Orders.dart';
import 'package:order_app/SearchPage.dart';
import 'package:order_app/const/color.dart';
import 'package:order_app/favorits.dart';

class Mainhomepage extends StatefulWidget {
  const Mainhomepage({super.key});

  @override
  State<Mainhomepage> createState() => _MainhomepageState();
}

class _MainhomepageState extends State<Mainhomepage> {
  int selectedindex = 0;

  // صفحات التطبيق
  final List<Widget> widgetpages = [
    const Mainpage(),
    const FavoritsPage(),
    const Searchpage(),
    const MainCard(),
    const Orders()
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: selectedindex,
        onTap: (index) {
          setState(() {
            selectedindex = index; // تأكد من أن الفهرس ضمن النطاق
          });
        },
        iconSize: 30,
        unselectedItemColor: Colors.grey,
        selectedItemColor: primary,
        backgroundColor: second,
        items: const [
          BottomNavigationBarItem(
            label: "",
            icon: Icon(Icons.home),
          ),
          BottomNavigationBarItem(
            label: "",
            icon: Icon(Icons.favorite),
          ),
          BottomNavigationBarItem(
            label: "",
            icon: Icon(Icons.search),
          ),
          BottomNavigationBarItem(
            label: "",
            icon: Icon(Icons.card_travel),
          ),
          BottomNavigationBarItem(
            label: "",
            icon: Icon(Icons.list_alt),
          ),
        ],
      ),
      body: (selectedindex >= 0 && selectedindex < widgetpages.length)
          ? widgetpages.elementAt(selectedindex)
          : const SizedBox.shrink(), // عرض مساحة فارغة إذا كان الفهرس غير صالح
    );
  }
}