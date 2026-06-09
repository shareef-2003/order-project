import 'dart:convert';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:http/http.dart' as http;
import 'package:order_app/Auth/login.dart';
import 'package:order_app/const/TokenManager.dart';
import 'package:order_app/const/URL.dart';
import 'package:order_app/const/color.dart';

class MainDrawer extends StatefulWidget {
  const MainDrawer({super.key});

  @override
  State<MainDrawer> createState() => _MainDrawerState();
}

class _MainDrawerState extends State<MainDrawer> {
  final TokenManager _tokenManager = TokenManager();
  Uint8List? _profileImage;
  bool _isLoading = true;
  String? _errorMessage;
  String? firstName;
  String? lastName;
  String? location;

  @override
  void initState() {
    super.initState();
    _loadProfileData();
  }

  Future<void> _loadProfileData() async {
    try {
      await _tokenManager.loadToken();
      String? token = _tokenManager.token;

      if (token != null) {
        final response = await http.get(
          Uri.parse(SHOWPROFILE),
          headers: {
            'Authorization': 'Bearer $token',
          },
        );

        if (response.statusCode == 200) {
          final data = json.decode(response.body);
          final profile = data['profile'];

          setState(() {
            firstName = profile['first_name'];
            lastName = profile['last_name'];
            location = profile['location'];
            _loadProfileImage(token);
          });
        } else {
          setState(() {
            _isLoading = false;
            _errorMessage =
                'Failed to load profile data: ${response.statusCode}';
          });
        }
      } else {
        setState(() {
          _isLoading = false;
          _errorMessage = 'Token is null.';
        });
      }
    } catch (error) {
      setState(() {
        _isLoading = false;
        _errorMessage = 'Error fetching profile data: $error';
      });
    }
  }

  Future<void> _loadProfileImage(String token) async {
    try {
      final response = await http.get(
        Uri.parse(SHOWPROFILEIMGE),
        headers: {
          'Authorization': 'Bearer $token',
        },
      );

      if (response.statusCode == 200) {
        setState(() {
          _profileImage = response.bodyBytes;
          _isLoading = false;
        });
      } else {
        setState(() {
          _isLoading = false;
          _errorMessage =
              'Failed to load profile image: ${response.statusCode}';
        });
      }
    } catch (error) {
      setState(() {
        _isLoading = false;
        _errorMessage = 'Error fetching profile image: $error';
      });
    }
  }

  Future<void> logout() async {
    await _tokenManager.loadToken();
    String? token = _tokenManager.token;
    print(token);
    if (token != null) {
      final url = Uri.parse(LOGOUT);

      try {
        print("object");
        print(token);
        final response = await http.get(
          url,
          headers: {
            'Authorization': 'Bearer $token',
            'Content-Type': 'application/json',
          },
        );

        if (response.statusCode == 200) {
          print('Logout successful');
          Navigator.pushReplacement(context, MaterialPageRoute(
            builder: (context) {
              return Login();
            },
          ));
        } else {
          // حدث خطأ أثناء تسجيل الخروج
          print('Failed to logout: ${response.statusCode}');
          print('Response: ${response.body}');
        }
      } catch (e) {
        print('Error: $e');
      }
    }
  }

  void _navigateToEditProfile() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => EditProfilePage(
          tokenManager: _tokenManager,
          currentImage: _profileImage,
          firstName: firstName,
          lastName: lastName,
          location: location,
          onProfileUpdated: (newFirstName, newLastName, newLocation, newImage) {
            setState(() {
              firstName = newFirstName;
              lastName = newLastName;
              location = newLocation;
              _profileImage = newImage;
            });
          },
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            forth,
            third,
            fifth,
          ],
          begin: Alignment.topLeft,
        ),
      ),
      child: Padding(
        padding:
            const EdgeInsets.only(top: 50, left: 40, bottom: 70, right: 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Column(
              children: <Widget>[
                SizedBox(
                  width: 140,
                  height: 140,
                  child: _isLoading
                      ? const CircularProgressIndicator()
                      : _errorMessage != null
                          ? Center(
                              child: Text(
                                _errorMessage!,
                                textAlign: TextAlign.center,
                                style: const TextStyle(
                                    color: Colors.red, fontSize: 14),
                              ),
                            )
                          : CircleAvatar(
                              backgroundImage: _profileImage != null
                                  ? MemoryImage(_profileImage!)
                                  : null,
                              backgroundColor: Colors.grey,
                            ),
                ),
                const SizedBox(
                  height: 20,
                ),
                Text(
                  firstName != null && lastName != null
                      ? "$firstName $lastName"
                      : "Loading...",
                  style: const TextStyle(
                      color: primary,
                      fontWeight: FontWeight.bold,
                      fontSize: 22),
                ),
                Text(
                  location ?? "Loading...",
                  style: const TextStyle(color: sixth, fontSize: 16),
                )
              ],
            ),
            const SizedBox(
              height: 20,
            ),
            Padding(
              padding: const EdgeInsets.only(left: 20),
              child: Column(
                children: <Widget>[
                  ElevatedButton(
                    onPressed: _navigateToEditProfile,
                    child: Container(
                      width: 90,
                      padding: const EdgeInsets.all(0),
                      child: Row(
                        children: const [
                          Icon(
                            Icons.edit,
                            color: sixth,
                          ),
                          SizedBox(
                            width: 10,
                          ),
                          Text(
                            "Edit profile",
                            style: TextStyle(color: sixth, fontSize: 12),
                          ),
                        ],
                      ),
                    ),
                  ),
                  ElevatedButton(
                    onPressed: () {
                      logout(); // استدعاء وظيفة تسجيل الخروج
                    },
                    child: Container(
                      width: 70,
                      padding: const EdgeInsets.all(0),
                      child: Row(
                        children: const [
                          Icon(
                            Icons.logout_outlined,
                            color: sixth,
                          ),
                          SizedBox(
                            width: 5,
                          ),
                          Text(
                            "Log Out",
                            style: TextStyle(color: sixth, fontSize: 12),
                          ),
                        ],
                      ),
                    ),
                  )
                ],
              ),
            )
          ],
        ),
      ),
    );
  }
}

class EditProfilePage extends StatefulWidget {
  final TokenManager tokenManager;
  final Uint8List? currentImage;
  final String? firstName;
  final String? lastName;
  final String? location;
  final Function(String, String, String, Uint8List?) onProfileUpdated;

  const EditProfilePage({
    super.key,
    required this.tokenManager,
    this.currentImage,
    this.firstName,
    this.lastName,
    this.location,
    required this.onProfileUpdated,
  });

  @override
  State<EditProfilePage> createState() => _EditProfilePageState();
}

class _EditProfilePageState extends State<EditProfilePage> {
  Uint8List? newImage;
  final TextEditingController firstNameController = TextEditingController();
  final TextEditingController lastNameController = TextEditingController();
  final TextEditingController locationController = TextEditingController();
  bool isLoading = false;

  @override
  void initState() {
    super.initState();
    firstNameController.text = widget.firstName ?? '';
    lastNameController.text = widget.lastName ?? '';
    locationController.text = widget.location ?? '';
  }

  Future<void> _pickImage() async {
    final picker = ImagePicker();
    final pickedFile = await picker.pickImage(source: ImageSource.gallery);

    if (pickedFile != null) {
      final bytes = await pickedFile.readAsBytes();
      setState(() {
        newImage = bytes;
      });
    }
  }

  Future<void> _saveEdit() async {
    setState(() {
      isLoading = true;
    });

    try {
      await widget.tokenManager.loadToken();
      String? token = widget.tokenManager.token;

      if (token != null) {
        final request = http.MultipartRequest(
          'POST',
          Uri.parse(EDITPROFILE),
        );

        request.headers['Authorization'] = 'Bearer $token';
        request.fields['first_name'] = firstNameController.text;
        request.fields['last_name'] = lastNameController.text;
        request.fields['location'] = locationController.text;

        if (newImage != null) {
          request.files.add(http.MultipartFile.fromBytes(
            'profile_image',
            newImage!,
            filename: 'profile_image.jpg',
          ));
        }

        final response = await request.send();

        if (response.statusCode == 200) {
          widget.onProfileUpdated(
            firstNameController.text,
            lastNameController.text,
            locationController.text,
            newImage ?? widget.currentImage,
          );
          Navigator.pop(context);
        } else {
          setState(() {
            isLoading = false;
          });
          print('Failed to update profile');
        }
      }
    } catch (error) {
      setState(() {
        isLoading = false;
      });
      print('Error updating profile: $error');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Edit Profile")),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: ListView(
          children: [
            GestureDetector(
              onTap: _pickImage,
              child: CircleAvatar(
                radius: 60,
                backgroundImage: newImage != null
                    ? MemoryImage(newImage!)
                    : widget.currentImage != null
                        ? MemoryImage(widget.currentImage!)
                        : null,
                backgroundColor: Colors.grey,
              ),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: firstNameController,
              decoration: const InputDecoration(labelText: "First Name"),
            ),
            TextField(
              controller: lastNameController,
              decoration: const InputDecoration(labelText: "Last Name"),
            ),
            TextField(
              controller: locationController,
              decoration: const InputDecoration(labelText: "Location"),
            ),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: isLoading ? null : _saveEdit,
              child: isLoading
                  ? const CircularProgressIndicator()
                  : const Text("Save Edit"),
            ),
          ],
        ),
      ),
    );
  }
}
