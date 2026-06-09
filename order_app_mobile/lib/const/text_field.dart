import 'package:flutter/material.dart';
import 'package:order_app/const/color.dart';

class MainTextField extends StatelessWidget {
  const MainTextField({
    super.key,
    required this.hint,
    required this.icon,
    required this.controller, // Add controller parameter
  });

  final String hint;
  final IconData icon;
  final TextEditingController controller;

  String? _errorMessage(String str) {
    switch (hint) {
      case 'Enter your name':
        return 'Name is Empty';
      case 'Phone':
        return 'Phone number is empty';
      default:
        return null;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsetsDirectional.symmetric(horizontal: 30),
      child: TextFormField(
        controller: controller,
        validator: (value) {
          if (value!.isEmpty) {
            return _errorMessage(hint);
          }
          return null;
        },
        cursorColor: second,
        style: TextStyle(color: third, fontWeight: FontWeight.bold),
        decoration: InputDecoration(
          hintText: hint,
          hintStyle: TextStyle(color: second),
          prefixIcon: Icon(icon, color: second),
          filled: true,
          fillColor: primaryk,
          contentPadding:
              const EdgeInsets.symmetric(vertical: 20, horizontal: 25),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(15),
            borderSide: BorderSide(color: second),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(15),
            borderSide: BorderSide(color: second),
          ),
          errorBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(15),
            borderSide: BorderSide(color: Colors.red),
          ),
          focusedErrorBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(15),
            borderSide: BorderSide(color: Colors.red),
          ),
        ),
      ),
    );
  }
}