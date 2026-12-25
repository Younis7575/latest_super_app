import 'package:flutter/material.dart';
import 'package:fuodz/constants/app_colors.dart';
import 'package:fuodz/constants/ui_data/custom_outline.dart';
import 'package:fuodz/constants/ui_data/ui_color.dart';
import 'package:fuodz/consulting/lawyer/screens/signup_screen.dart';
import '../../../driver/views/pages/auth/register.page.dart';
import '../../../vendor/pages/auth/register.page.dart';
import '../../../zocdoc/views/Doctor/RegisterAsDoctor.dart';
import 'auth/register.page.dart';

class RegisterTypeScreen extends StatefulWidget {
  const RegisterTypeScreen({Key? key}) : super(key: key);

  @override
  State<RegisterTypeScreen> createState() => _RegisterTypeScreenState();
}

class _RegisterTypeScreenState extends State<RegisterTypeScreen> {
  List<String> users = ['Users', 'Doctor', 'Store', 'Driver', 'Lawyer'];
  String? selectedUser;
  final sampleData = {
    'Users': RegisterPage(),
    'Doctor': RegisterAsDoctor(),
    'Store': VendorRegisterPage(),
    'Driver': DriverRegisterPage(),
    'Lawyer': LawyerSignupScreen(),
  };
  @override
  void initState() {
    super.initState();
    selectedUser = 'Users';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          'Register Now',
          style: TextStyle(color:Theme.of(context).textTheme.bodyLarge!.color),
        ),
        backgroundColor:PaintColor.appBarColor,
      ),
      body: Container(
         color: PaintColor.bgColor,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.only(top: 20, left: 20, right: 20),
              child: CustomOutline(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: DropdownButton<String>(
                    value: selectedUser,
                    isExpanded: true,
                    dropdownColor: PaintColor.appBarColor,
                    borderRadius: BorderRadius.circular(10),
                    elevation: 8,
                    underline: const SizedBox.shrink(),
                    items: users.map((String user) {
                      return DropdownMenuItem<String>(
                        value: user,
                        child: Text(user, style: const TextStyle(color: PaintColor.textColor)),
                      );
                    }).toList(),
                    icon: Icon(Icons.keyboard_double_arrow_down, color: AppColor.primaryColor),
                    onChanged: (newValue) {
                      setState(() {
                        selectedUser = newValue;
                      });
                    },
                  ),
                ),
              ),
            ),
            SizedBox(height: 20),
            Expanded(
              child: selectedUser != null
                  ? sampleData[selectedUser!] ?? Container()
                  : RegisterPage(),
            ),
          ],
        ),
      ),
    );
  }
}
