import 'package:flutter/material.dart';
import 'package:order_app/Auth/register.dart';
import 'package:order_app/MainHomePage.dart';
import 'package:order_app/MainPage.dart';
import 'package:order_app/const/PasswordTextField.dart';
import 'package:order_app/const/URL.dart';
import 'package:order_app/const/color.dart';
import 'package:order_app/const/text_field.dart';
import 'package:http/http.dart' as http;
import 'package:order_app/home1.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';

class Login extends StatefulWidget {
  const Login({super.key});

  @override
  _LoginState createState() => _LoginState();
}

class _LoginState extends State<Login> {
  final _formKey = GlobalKey<FormState>(); // Form key for validation
  final TextEditingController _phoneController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
Future<void> login() async {
  showDialog(
    context: context,
    barrierDismissible: false,
    builder: (BuildContext context) {
      return Center(
        child: CircularProgressIndicator(),
      );
    },
  );

  try {
    if (_formKey.currentState!.validate()) {
      final url = Uri.parse(LoginURL);
      final response = await http.post(
        url,
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'phone_number': _phoneController.text,
          'password': _passwordController.text,
        }),
      );

      Navigator.of(context).pop(); // Close the loading indicator

      if (response.statusCode == 200) {
        if (response.headers['content-type']?.contains('application/json') ?? false) {
          final data = jsonDecode(response.body);

          final String username = data['user']['first_name'] ?? 'User';
          final String token = data['token'];

          final prefs = await SharedPreferences.getInstance();
          await prefs.setString('token', token);

          ScaffoldMessenger.of(context).showSnackBar(SnackBar(
            content: Text('Welcome $username!'),
            backgroundColor: Colors.green,
          ));

          Navigator.of(context).pushReplacement(MaterialPageRoute(
            builder: (context) {
              return const Mainhomepage();
            },
          ));
        } else {
          ScaffoldMessenger.of(context).showSnackBar(SnackBar(
            content: Text('Unexpected response from server.'),
            backgroundColor: Colors.red,
          ));
        }
      } else {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          content: Text('Login Failed: ${response.reasonPhrase}'),
          backgroundColor: Colors.red,
        ));
      }
    }
  } catch (e) {
    Navigator.of(context).pop(); // Close the loading indicator

    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Text('An unexpected error occurred: $e'),
      backgroundColor: Colors.red,
    ));
  } finally {
    // Ensure the loading indicator is closed in any case
    if (Navigator.of(context).canPop()) {
      Navigator.of(context).pop();
    }
  }
}

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        width: double.infinity,
        color: primary,
        child: SingleChildScrollView(
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                SizedBox(height: 50),
                Image(image: AssetImage("images/logo.png")),
                SizedBox(height: 30),
                MainTextField(
                  hint: "Phone",
                  icon: Icons.phone,
                  controller: _phoneController,
                ),
                SizedBox(height: 30),
                PasswordTextField(
                  hint: "Password",
                  icon: Icons.lock,
                  controller: _passwordController,
                ),
                SizedBox(height: 15),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(padding: EdgeInsets.all(0)),
                  onPressed: login, // Call login function
                  child: Container(
                    width: 120,
                    height: 60,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(14),
                      color: second,
                    ),
                    child: Text(
                      "Login",
                      style: TextStyle(
                        color: primary,
                        fontWeight: FontWeight.bold,
                        fontSize: 18,
                      ),
                    ),
                  ),
                ),
                SizedBox(height: 10),
                Text(
                  "OR",
                  style: TextStyle(
                    color: second,
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                SizedBox(height: 10),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(padding: EdgeInsets.all(0)),
                  onPressed: () {
                    Navigator.of(context).push(MaterialPageRoute(
                      builder: (context) {
                        return Register();
                      },
                    ));
                  },
                  child: Container(
                    width: 120,
                    height: 60,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(14),
                      color: primaryk,
                      border: Border.all(color: second),
                    ),
                    child: Text(
                      "Sign up",
                      style: TextStyle(
                        color: second,
                        fontWeight: FontWeight.bold,
                        fontSize: 18,
                      ),
                    ),
                  ),
                ),
                SizedBox(height: 50),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
