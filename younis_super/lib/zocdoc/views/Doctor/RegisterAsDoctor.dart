import 'dart:convert';
import 'dart:io'; 
import 'package:fuodz/constants/app_colors.dart';
import 'package:fuodz/constants/ui_data/custom_elevated_button.dart';
import 'package:fuodz/constants/ui_data/custom_super_formfield.dart';
import 'package:fuodz/constants/ui_data/ui_color.dart';
import 'package:fuodz/zocdoc/en.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:image_picker/image_picker.dart';
import 'package:http/http.dart';
import 'package:shared_preferences/shared_preferences.dart';

class RegisterAsDoctor extends StatefulWidget {
  @override
  _RegisterAsDoctorState createState() => _RegisterAsDoctorState();
}

class _RegisterAsDoctorState extends State<RegisterAsDoctor> {
  String name = "";
  String phoneNumber = "";
  String email = "";
  String password = "";
  String confirmPassword = "";
  String phnNumberError = "";
  bool isPhoneNumberError = false;
  bool isNameError = false;
  bool isEmailError = false;
  bool isPassError = false;
  String token = "";
  String error = "";
  bool _passwordVisible = true;
  bool _passwordVisible1 = true;
  final _formKey = GlobalKey<FormState>();
  File? _profileImage;

  Future<void> pickImage() async {
    try {
      final pickedFile =
          await ImagePicker().pickImage(source: ImageSource.gallery);
      if (pickedFile != null) {
        setState(() {
          _profileImage = File(pickedFile.path);
        });
      }
    } catch (e) {
      // Handle error, e.g., show a message dialog
      print("Image picking error: $e");
    }
  }

  storeToken() async {
    dialog();

    await FirebaseMessaging.instance.getToken().then((value) async {
      //Toast.show(value, context, duration: 2);

      setState(() {
        token = value!;
      });

      final response =
          await post(Uri.parse("$SERVER_ADDRESS/savetoken"), body: {
        "token": token,
        "type": "1",
      }).catchError((e) {
        Navigator.pop(context);
        messageDialog(ERROR, UNABLE_TO_LOAD_DATA_FORM_SERVER);
      });
      if (response.statusCode == 200) {
        Navigator.pop(context);
        final jsonResponse = jsonDecode(response.body);
        if (jsonResponse['success'].toString() == "1") {
          SharedPreferences.getInstance().then((pref) {
            pref.setBool("isTokenExist", true);
          });
          //Navigator.pop(context);
          registerUser();
        }
      } else {
        Navigator.pop(context);

        messageDialog(ERROR, response.body.toString());
        // Navigator.pushReplacement(context,
        //     MaterialPageRoute(builder: (context) => TabsScreen())
        // );
      }
    }).catchError((e) {
      Navigator.pop(context);

      messageDialog(ERROR, UNABLE_TO_SAVE_TOKEN_TO_SERVER);
    });
    setState(() {
      token = "";
    });
  }

  registerUser() async {
    if (name.isEmpty) {
      // Handle error
    } else if (phoneNumber.length < PHONE_NUMBER_LENGTH) {
      // Handle error
    } else if (password != confirmPassword || password.isEmpty) {
      // Handle error
    } else {
      String? base64Image;
      if (_profileImage != null) {
        List<int> imageBytes = await _profileImage!.readAsBytes();
        base64Image = base64Encode(imageBytes);
      }

      dialog();

      String url = "$SERVER_ADDRESS/doctorregister";

      final response = await post(
        Uri.parse(url),
        body: {
          "name": name,
          "email": email,
          "phone": phoneNumber,
          "password": password,
          "token": token,
          "profile_pic": base64Image ?? "", // Send the image as base64
        },
      );
      print("B Bode :${response.body}");
      print("B Bode :${token}");
      print("B Bode :${response.statusCode}");

      Navigator.pop(context);

      if (response.statusCode == 200) {
        final jsonResponse = jsonDecode(response.body);
        if (jsonResponse['success'] == 1) {
          // Handle success
          messageDialog(ERROR, "Account Created Successfully");
          
        } else {
          // Handle failure
          messageDialog(
              ERROR, jsonResponse['message'] ?? "Registration failed");
          print("Registration failed: ${jsonResponse['message']}");
        }
      } else {
        // Handle server error
        messageDialog(ERROR, "Failed to register");
        print("Failed to register");
      }
    }
  }

  // registerUser() async {
  //   if (name.isEmpty) {
  //     setState(() {
  //       isNameError = true;
  //     });
  //   } else if (phoneNumber.length < PHONE_NUMBER_LENGTH) {
  //     setState(() {
  //       isPhoneNumberError = true;
  //       phnNumberError = ENTER_VALID_MOBILE_NUMBER;
  //     });
  //   } else if (password != confirmPassword || password.length == 0) {
  //     setState(() {
  //       isPassError = true;
  //     });
  //   } else if (token.isEmpty) {
  //     storeToken();
  //   } else {
  //     dialog();
  //     String url =
  //         "$SERVER_ADDRESS/doctorregister?name=$name&email=$email&phone=$phoneNumber&password=$password&token=$token";

  //     // try {
  //     //   setState(() {
  //     //     Navigator.pop(context);
  //     //     messageDialog(ERROR, "Account Created Successfully");
  //     //     //isPhoneNumberError = true;
  //     //   });
  //     // } catch (e) {
  //     //   Navigator.pop(context);
  //     //   messageDialog(ERROR, UNABLE_TO_LOAD_DATA_FORM_SERVER);
  //     // }
  //   }
  // }

  getToken() async {
    await SharedPreferences.getInstance().then((pref) async {
      if (pref.getBool("isTokenExist") ?? false) {
        String? tokenLocal = await FirebaseMessaging.instance.getToken();
        setState(() {
          token = tokenLocal!;
        });
      }
    });
  }

  @override
  void initState() {
    super.initState();
    getToken();
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Scaffold(
         backgroundColor:PaintColor.bgColor,
        body: Stack(
          children: [
            SingleChildScrollView(
              child: Column(
                children: [
                  registerForm(),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget registerForm() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
      child: Form(
        key: _formKey,
        child: Column(
          children: [
            CustomPaint(
              painter: CustomSuperForm(),
              child: Padding(
                padding: const EdgeInsets.only(
                  left: 10,
                ),
                child: TextField(
                  decoration: InputDecoration(
                    labelText: ENTER_NAME,
                    labelStyle: TextStyle(
                        color: PaintColor.textColor,),
                    border: InputBorder.none,
                    errorText: isNameError ? ENTER_NAME : null,
                  ),
                  style: TextStyle(
                      color: PaintColor.textColor),
                  onChanged: (val) {
                    setState(() {
                      name = val;
                      isNameError = false;
                    });
                  },
                ),
              ),
            ),
            SizedBox(
              height: 10,
            ),
            CustomPaint(
              painter: CustomSuperForm(),
              child: Padding(
                padding: const EdgeInsets.only(
                  left: 10,
                ),
                child: TextField(
                  keyboardType: TextInputType.phone,
                  decoration: InputDecoration(
                    labelText: ENTER_MOBILE_NUMBER,
                    labelStyle: TextStyle(
                        color: PaintColor.textColor),
                    border: InputBorder.none,
                    errorText: isPhoneNumberError ? phnNumberError : null,
                  ),
                  style: TextStyle(
                      color: PaintColor.textColor),
                  onChanged: (val) {
                    setState(() {
                      phoneNumber = val;
                      isPhoneNumberError = false;
                    });
                  },
                ),
              ),
            ),
            SizedBox(
              height: 10,
            ),
            CustomPaint(
              painter: CustomSuperForm(),
              child: Padding(
                padding: const EdgeInsets.only(
                  left: 10,
                ),
                child: TextField(
                  keyboardType: TextInputType.emailAddress,
                  decoration: InputDecoration(
                    labelText: ENTER_YOUR_EMAIL,
                    labelStyle: TextStyle(
                        color:PaintColor.textColor),
                    border: InputBorder.none,
                    errorText: isEmailError ? ENTER_VALID_EMAIL_ADDRESS : null,
                  ),
                  style: TextStyle(
                      color:PaintColor.textColor),
                  onChanged: (val) {
                    setState(() {
                      email = val;
                      isEmailError = false;
                    });
                  },
                ),
              ),
            ),
            SizedBox(
              height: 10,
            ),
            CustomPaint(
              painter: CustomSuperForm(),
              child: Padding(
                padding: const EdgeInsets.only(
                  left: 10,
                ),
                child: TextFormField(
                  obscureText: _passwordVisible,
                  decoration: InputDecoration(
                    labelText: PASSWORD_STR,
                    labelStyle: TextStyle(
                        color:PaintColor.textColor),
                    border: InputBorder.none,
                    errorText: isPassError ? PASSWORD_DOES_NOT_MATCH : null,
                    suffixIcon: IconButton(
                      icon: Icon(
                        _passwordVisible
                            ? Icons.visibility
                            : Icons.visibility_off,
                        color: AppColor.shimmerBaseColor,
                      ),
                      onPressed: () {
                        setState(() {
                          _passwordVisible = !_passwordVisible;
                        });
                      },
                    ),
                  ),
                  validator: (value) {
                    setState(() {
                      password = value!;
                    });
                    if (password.isEmpty) {
                      return 'Please Enter Confirm Password';
                    } else if (password.length < 6) {
                      return 'Please Enter atleast 6 characters';
                    }
                    return null;
                  },
                  style: TextStyle(
                      color:PaintColor.textColor),
                  onChanged: (val) {
                    setState(() {
                      password = val;
                      isPassError = false;
                    });
                  },
                ),
              ),
            ),
            SizedBox(
              height: 10,
            ),
            CustomPaint(
              painter: CustomSuperForm(),
              child: Padding(
                padding: const EdgeInsets.only(
                  left: 10,
                ),
                child: TextFormField(
                  obscureText: _passwordVisible1,
                  decoration: InputDecoration(
                    labelText: CONFIRM_PASSWORD,
                    labelStyle: TextStyle(
                        color: PaintColor.textColor),
                    border: InputBorder.none,
                    errorText: isPassError ? PASSWORD_DOES_NOT_MATCH : null,
                    suffixIcon: IconButton(
                      icon: Icon(
                        // Based on passwordVisible state choose the icon
                        _passwordVisible1
                            ? Icons.visibility
                            : Icons.visibility_off,
                        color: AppColor.shimmerBaseColor,
                      ),
                      onPressed: () {
                        // Update the state i.e. toogle the state of passwordVisible variable
                        setState(() {
                          _passwordVisible1 = !_passwordVisible1;
                        });
                      },
                    ),
                  ),
                  validator: (value) {
                    setState(() {
                      confirmPassword = value!;
                    });
                    if (confirmPassword.isEmpty) {
                      return 'Please Enter Confirm Password';
                    } else if (confirmPassword.length < 6) {
                      return 'Please Enter atleast 6 characters';
                    }
                    return null;
                  },
                  style: TextStyle(
                      color: PaintColor.textColor),
                  onChanged: (val) {
                    setState(() {
                      confirmPassword = val;
                      isPassError = false;
                    });
                  },
                ),
              ),
            ),
            SizedBox(
              height: 3,
            ),
            GestureDetector(
              onTap: pickImage,
              child: CircleAvatar(
                radius: 50,
                backgroundColor: PaintColor.appBarColor,
                backgroundImage:
                    _profileImage != null ? FileImage(_profileImage!) : null,
                child: _profileImage == null ? Icon(Icons.camera_alt) : null,
              ),
            ),
            SizedBox(
              height: 20,
            ),
            SuperButton(
                title: REGISTER,
                onPressed: () {
                  if (_formKey.currentState!.validate()) {
                    registerUser();
                  }
                }),
            SizedBox(
              height: 10,
            ),
          ],
        ),
      ),
    );
  }

  dialog() {
    return showDialog(
        context: context,
        builder: (context) {
          return AlertDialog(
            backgroundColor: PaintColor.bgColor,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.zero),
            title: Text(
              CREATING_ACCOUNT,
              style: GoogleFonts.poppins(),
            ),
            content: Container(
              margin: EdgeInsets.fromLTRB(0, 10, 0, 10),
              decoration: BoxDecoration(borderRadius: BorderRadius.zero),
              child: Row(
                children: [
                  CircularProgressIndicator(),
                  SizedBox(
                    width: 15,
                  ),
                  Expanded(
                    child: Text(
                      PLEASE_WAIT_WHILE_CREATING_ACCOUNT,
                      style: GoogleFonts.poppins(fontSize: 12),
                    ),
                  )
                ],
              ),
            ),
          );
        });
  }

  messageDialog(String s1, String s2) {
    Navigator.pop(context);
    return showDialog(
        context: context,
        builder: (context) {
          return AlertDialog(
            backgroundColor: PaintColor.bgColor,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.zero),
            title: Text(
              s1,
              style: GoogleFonts.comfortaa(
                fontWeight: FontWeight.bold,
                color: Theme.of(context).textTheme.bodyMedium!.color,
              ),
            ),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  s2,
                  style: GoogleFonts.poppins(
                    fontSize: 14,
                  ),
                )
              ],
            ),
            actions: [
              SuperButton(
                title: OK,
                onPressed: () {
                  Navigator.pop(context);
                },
              ),
            ],
          );
        });
  }
}
