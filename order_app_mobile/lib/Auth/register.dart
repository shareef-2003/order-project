import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'dart:io';
import 'package:http/http.dart' as http;
import 'package:order_app/MainHomePage.dart';
import 'package:order_app/MainPage.dart';
import 'package:order_app/const/URL.dart';
import 'package:order_app/const/color.dart';
import 'package:shared_preferences/shared_preferences.dart'; // لإضافة التوكن

class Register extends StatefulWidget {
  const Register({super.key});

  @override
  _RegisterState createState() => _RegisterState();
}

class _RegisterState extends State<Register> {
  int _currentStep = 0;
  final _formKey = GlobalKey<FormState>();
  String firstName = '';
  String lastName = '';
  String phoneNumber = '';
  String password = '';
  String location = '';
  File? _image;

  Future<void> pickImage() async {
    final picker = ImagePicker();
    final pickedFile = await picker.pickImage(source: ImageSource.gallery);
    if (pickedFile != null) {
      setState(() {
        _image = File(pickedFile.path);
      });
    }
  }


Future<void> createUser() async {
  // إظهار مؤشر التحميل
  showDialog(
    context: context,
    barrierDismissible: false,
    builder: (BuildContext context) {
      return Center(
        child: CircularProgressIndicator(),
      );
    },
  );

  if (_image == null) {
    Navigator.of(context).pop(); // إغلاق مؤشر التحميل
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Please select a profile image.')),
    );
    return;
  }

  try {
    var headers = {'Accept': 'application/json'};
    var request = http.MultipartRequest(
        'POST', Uri.parse(CREATEUSER));
    request.fields.addAll({
      'phone_number': phoneNumber,
      'first_name': firstName,
      'last_name': lastName,
      'location': location,
      'password': password
    });
    request.files
        .add(await http.MultipartFile.fromPath('profile_image', _image!.path));
    request.headers.addAll(headers);

    http.StreamedResponse response = await request.send();

    Navigator.of(context).pop(); // إغلاق مؤشر التحميل

    if (response.statusCode == 200) {
      String responseBody = await response.stream.bytesToString();
      var token = extractToken(responseBody); // تحليل الاستجابة لاستخراج التوكن
      await saveToken(token); // تخزين التوكن
      showSuccessMessage(); // عرض رسالة النجاح
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Registration failed. Please try again.')),
      );
    }
  } catch (e) {
    Navigator.of(context).pop(); // إغلاق مؤشر التحميل عند حدوث خطأ
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('An unexpected error occurred: $e')),
    );
  }
}


  String extractToken(String responseBody) {
    // Parse the JSON response
    final Map<String, dynamic> jsonResponse = jsonDecode(responseBody);
    // Extract the token from the parsed JSON
    return jsonResponse['token']; // Return the token value
  }

  Future<void> saveToken(String token) async {
    print("token" + token);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('token', token);
  }

  void showSuccessMessage() {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Text('Success'),
          content: Text('Registration successful!'),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: Text('OK'),
            ),
          ],
        );
      },
    );
    navigateToHomePage(); // نقل المستخدم إلى الصفحة الرئيسية
  }

  void navigateToHomePage() {
    Navigator.of(context).pushReplacement(MaterialPageRoute(
      builder: (context) {
        return Mainhomepage();
      },
    ));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          'Stepper Example',
          style: TextStyle(color: second),
        ),
        backgroundColor: const Color.fromARGB(255, 6, 70, 85),
      ),
      body: Container(
        height: double.infinity,
        color: fifth,
        child: Stepper(
          currentStep: _currentStep,
          onStepTapped: (int index) {
            setState(() {
              _currentStep = index;
            });
          },
          onStepContinue: () {
            if (_currentStep < 2) {
              setState(() {
                _currentStep += 1;
              });
            } else if (_currentStep == 2) {
              if (_formKey.currentState!.validate()) {
                _formKey.currentState!.save();
                createUser();
              }
            }
          },
          onStepCancel: () {
            if (_currentStep > 0) {
              setState(() {
                _currentStep -= 1;
              });
            }
          },
          steps: [
            Step(
              title: Text(
                'Welcome',
                style: TextStyle(color: primary, fontWeight: FontWeight.bold),
              ),
              content: Text(
                'Welcome to our app! This app helps you manage your profile and data.',
                style: TextStyle(
                    fontSize: 16, color: const Color.fromARGB(255, 6, 60, 72)),
              ),
              isActive: _currentStep >= 0,
              state: _currentStep > 0 ? StepState.complete : StepState.indexed,
            ),
            Step(
              title: Text('Enter Details',
                  style:
                      TextStyle(color: primary, fontWeight: FontWeight.bold)),
              content: Form(
                key: _formKey,
                child: Column(
                  children: [
                    TextFormField(
                      decoration: InputDecoration(
                        labelText: 'First Name',
                        labelStyle: TextStyle(color: primary),
                        focusedBorder: UnderlineInputBorder(
                          borderSide: BorderSide(color: primary),
                        ),
                        enabledBorder: UnderlineInputBorder(
                          borderSide: BorderSide(color: primary),
                        ),
                      ),
                      cursorColor: primary,
                      onSaved: (value) => firstName = value ?? '',
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'Please enter your first name';
                        }
                        return null;
                      },
                    ),
                    TextFormField(
                      decoration: InputDecoration(
                        labelText: 'Last Name',
                        labelStyle: TextStyle(color: primary),
                        focusedBorder: UnderlineInputBorder(
                          borderSide: BorderSide(color: primary),
                        ),
                        enabledBorder: UnderlineInputBorder(
                          borderSide: BorderSide(color: primary),
                        ),
                      ),
                      cursorColor: primary,
                      onSaved: (value) => lastName = value ?? '',
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'Please enter your last name';
                        }
                        return null;
                      },
                    ),
                    TextFormField(
                      decoration: InputDecoration(
                        labelText: 'Phone',
                        labelStyle: TextStyle(color: primary),
                        focusedBorder: UnderlineInputBorder(
                          borderSide: BorderSide(color: primary),
                        ),
                        enabledBorder: UnderlineInputBorder(
                          borderSide: BorderSide(color: primary),
                        ),
                      ),
                      cursorColor: primary,
                      keyboardType: TextInputType.phone,
                      onSaved: (value) => phoneNumber = value ?? '',
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'Please enter your phone';
                        }
                        return null;
                      },
                    ),
                    TextFormField(
                      decoration: InputDecoration(
                        labelText: 'Password',
                        labelStyle: TextStyle(color: primary),
                        focusedBorder: UnderlineInputBorder(
                          borderSide: BorderSide(color: primary),
                        ),
                        enabledBorder: UnderlineInputBorder(
                          borderSide: BorderSide(color: primary),
                        ),
                      ),
                      cursorColor: primary,
                      obscureText: true,
                      onSaved: (value) => password = value ?? '',
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'Please enter your password';
                        }
                        return null;
                      },
                    ),
                  ],
                ),
              ),
              isActive: _currentStep >= 1,
              state: _currentStep > 1 ? StepState.complete : StepState.indexed,
            ),
            Step(
              title: Text(
                'Pick Image and Location',
                style: TextStyle(color: primary, fontWeight: FontWeight.bold),
              ),
              content: Column(
                children: [
                  _image != null
                      ? CircleAvatar(
                          radius: 64,
                          backgroundImage: FileImage(_image!),
                        )
                      : CircleAvatar(
                          radius: 64,
                          child: Icon(Icons.person, size: 64),
                        ),
                  SizedBox(height: 16),
                  ElevatedButton(
                    onPressed: pickImage,
                    child: Text('Pick an Image'),
                  ),
                  SizedBox(height: 16),
                  TextFormField(
                    decoration: InputDecoration(
                      labelText: 'Location',
                      labelStyle: TextStyle(
                        color: primary,
                      ),
                      focusedBorder: UnderlineInputBorder(
                        borderSide: BorderSide(color: primary),
                      ),
                      enabledBorder: UnderlineInputBorder(
                        borderSide: BorderSide(color: primary),
                      ),
                    ),
                    cursorColor: primary,
                    onChanged: (value) => location = value ?? '',
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'Please enter your location';
                      }
                      return null;
                    },
                  ),
                  SizedBox(height: 16),
                ],
              ),
              isActive: _currentStep >= 2,
              state: _currentStep > 2 ? StepState.complete : StepState.indexed,
            ),
          ],
          controlsBuilder: (BuildContext context, ControlsDetails details) {
            return Row(
              children: <Widget>[
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Color(0xff80ed99),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(20),
                    ),
                  ),
                  onPressed: details.onStepContinue,
                  child: const Text(
                    'Continue',
                    style: TextStyle(color: Color(0xff0b6477)),
                  ),
                ),
                const SizedBox(width: 8),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.red,
                  ),
                  onPressed: details.onStepCancel,
                  child: const Text(
                    'Cancel',
                    style: TextStyle(color: Colors.white),
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}
