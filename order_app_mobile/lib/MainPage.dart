import 'package:flutter/material.dart';
import 'package:order_app/const/drawer.dart';
import 'package:order_app/home1.dart';

class Mainpage extends StatefulWidget {
  const Mainpage({super.key});

  @override
  State<Mainpage> createState() => _MainpageState();
}

class _MainpageState extends State<Mainpage> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          MainDrawer(),
           MainHomeContent(),
        ],
      ),
    );
  }
}