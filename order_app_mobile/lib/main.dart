import 'package:flutter/material.dart';
import 'package:order_app/Auth/login.dart';
import 'package:order_app/Card.dart';
import 'package:order_app/MainHomePage.dart';
import 'package:order_app/MainPage.dart';
import 'package:order_app/Orders.dart';
import 'package:order_app/SplashScreen.dart';
import 'package:order_app/const/drawer.dart';
import 'package:order_app/home1.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      home: SplashScreen(),
    );
  }
}