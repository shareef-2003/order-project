import 'package:flutter/material.dart';
import 'package:order_app/const/color.dart';

class PasswordTextField extends StatefulWidget {
  const PasswordTextField({
    super.key,
    required this.hint,
    required this.icon,
    required this.controller,
  });

  final String hint;
  final IconData icon;
  final TextEditingController controller;

  @override
  _PasswordTextFieldState createState() => _PasswordTextFieldState();
}

class _PasswordTextFieldState extends State<PasswordTextField> {
  bool _isObscured = true;

  String? _errorMessage(String str) {
    if (widget.hint == 'Password') {
      return 'Password is empty';
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsetsDirectional.symmetric(horizontal: 30),
      child: TextFormField(
        controller: widget.controller,
        obscureText: _isObscured,
        validator: (value) {
          if (value!.isEmpty) {
            return _errorMessage(widget.hint);
          }
          return null;
        },
        cursorColor: second,
        style: TextStyle(color: third, fontWeight: FontWeight.bold),
        decoration: InputDecoration(
          hintText: widget.hint,
          hintStyle: TextStyle(color: second),
          prefixIcon: Icon(widget.icon, color: second),
          suffixIcon: IconButton(
            icon: Icon(
              _isObscured ? Icons.visibility_off : Icons.visibility,
              color: second,
            ),
            onPressed: () {
              setState(() {
                _isObscured = !_isObscured;
              });
            },
          ),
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