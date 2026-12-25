import 'package:flutter/material.dart';
import 'package:fuodz/constants/app_colors.dart';
import 'package:fuodz/constants/app_text_styles.dart';
import 'package:fuodz/constants/ui_data/ui_bg.dart';
import 'package:fuodz/constants/ui_data/ui_color.dart';
import 'package:get/get.dart';
import 'package:fuodz/betting/app/components/extension.dart';
import '../../api_services/post_service.dart';
import '../../api_services/urls.dart';
import '../../config/app_colors.dart';
import '../../config/app_text_styles.dart';
import 'package:fuodz/consulting/user/controllers/general_controller.dart';
import '../repositories/signup_repo.dart';
import '../routes.dart';
import '../../widgets/auth_text_form_field_widget.dart';
import '../../widgets/button_widget.dart';

class LawyerSignupScreen extends StatefulWidget {
  LawyerSignupScreen({super.key});

  @override
  State<LawyerSignupScreen> createState() => _LawyerSignupScreenState();
}

class _LawyerSignupScreenState extends State<LawyerSignupScreen> {
  String? emailValidator;
  String? passwordValidator;
  final logic2 = Get.put(GeneralController());
  TextEditingController signUpFirstNameController = TextEditingController();
  TextEditingController signUpLastNameController = TextEditingController();
  TextEditingController signUpEmailController = TextEditingController();
  TextEditingController signUpPasswordController = TextEditingController();
  TextEditingController phoneController = TextEditingController();
  TextEditingController signUpConfirmPassController = TextEditingController();

  bool obscurePassword = true;
  bool obscureConfirmPassword = true;

  final GlobalKey<FormState> _signUpFromKey = GlobalKey();
  @override
  Widget build(BuildContext context) {
    return Container(
      color: PaintColor.bgColor,
      child: SingleChildScrollView(
        child:  
            Form(
              key: _signUpFromKey,
              child: Column(
                mainAxisAlignment: MainAxisAlignment.start,
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Image.asset("assets/images/law-hammer.png"),
                  const SizedBox(height: 28),
                  Text(
                    "Create an Account",
                    style: AppTextStyle.head9TextStyle(context),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    "Create an account as a lawyer",
                    style: AppTextStyle.head7TextStyle(context),
                  ),
                  const SizedBox(height: 28),
                  AuthTextFormFieldWidget(
                    hintText: 'First Name',
                    prefixIconColor: AppColors.primaryColor,
                    prefixIconData: Icons.verified_user,
                    controller: signUpFirstNameController,
                    validator: (value) {
                      if ((value ?? "").isEmpty) {
                        return 'Field Required';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 16),
                  AuthTextFormFieldWidget(
                    hintText: 'Last Name',
                    prefixIconColor: AppColors.primaryColor,
                    prefixIconData: Icons.verified_user,
                    controller: signUpLastNameController,
                    validator: (value) {
                      if ((value ?? "").isEmpty) {
                        return 'Field Required';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 16),
                  AuthTextFormFieldWidget(
                    hintText: 'Email',
                    prefixIconColor: AppColors.primaryColor,
                    prefixIconData: Icons.email,
                    controller: signUpEmailController,
                    errorText: emailValidator,
                    onChanged: (value) {
                      emailValidator = null;
                    },
                    validator: (value) {
                      if ((value ?? "").isEmpty) {
                        return 'Field Required';
                      }
                      if (!GetUtils.isEmail(value!)) {
                        return 'Please make sure your email address is valid';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 16),
                  AuthTextFormFieldWidget(
                    hintText: 'phone',
                    prefixIconColor: AppColors.primaryColor,
                    prefixIconData: Icons.message,
                    controller: phoneController,
                    errorText: emailValidator,
                    onChanged: (value) {
                      emailValidator = null;
                    },
                    validator: (value) {
                      if ((value ?? "").isEmpty) {
                        return 'Field Required';
                      }
      
                      return null;
                    },
                  ),
                  const SizedBox(height: 16),
                  AuthPasswordFormFieldWidget(
                    hintText: 'Password',
                    prefixIconColor: AppColors.primaryColor,
                    prefixIconData: Icons.lock,
                    errorText: passwordValidator,
                    controller: signUpPasswordController,
                    onChanged: (value) {
                      passwordValidator = null;
                    },
                    validator: (value) {
                      if (value!.isEmpty) {
                        return "Field Required";
                      } else if (value.length < 8) {
                        return 'Password must contains 8 digit';
                      }
                      return null;
                    },
                    suffixIcon: Icon(
                      obscurePassword ? Icons.visibility : Icons.visibility_off,
                      size: 20,
                      color: AppColors.lightGrey,
                    ),
                    suffixIconOnTap: () {
                      setState(() {
                        obscurePassword = !obscurePassword;
                      });
                    },
                    obsecureText: obscurePassword,
                  ),
                  const SizedBox(height: 16),
                  AuthPasswordFormFieldWidget(
                    hintText: 'Confirm Password',
                    prefixIconColor: AppColors.primaryColor,
                    prefixIconData: Icons.lock,
                    errorText: passwordValidator,
                    controller: signUpConfirmPassController,
                    onChanged: (value) {
                      passwordValidator = null;
                    },
                    validator: (value) {
                      if (value!.isEmpty) {
                        return "Field Required";
                      } else if (signUpPasswordController.text !=
                          signUpConfirmPassController.text) {
                        return 'Password does\'nt match';
                      }
                      return null;
                    },
                    suffixIcon: Icon(
                      obscureConfirmPassword
                          ? Icons.visibility
                          : Icons.visibility_off,
                      size: 20,
                      color: AppColors.lightGrey,
                    ),
                    suffixIconOnTap: () {
                      setState(() {
                        obscureConfirmPassword = !obscureConfirmPassword;
                      });
                    },
                    obsecureText: obscureConfirmPassword,
                  ),
                  const SizedBox(height: 16),
                  ButtonWidgetOne(
                    borderRadius: 10,
                    buttonColor: AppColors.primaryColor,
                    buttonText: 'Signup',
                    buttonTextStyle: AppTextStyles.buttonTextStyle1,
                    onTap: () {
                      if (_signUpFromKey.currentState!.validate()) {
                        postMethod(
                            context,
                            signUpWithEmailURL,
                            {
                              'email': signUpEmailController.text,
                              'first_name': signUpFirstNameController.text,
                              'last_name': signUpLastNameController.text,
                              'phone': phoneController.text,
                              'password': signUpPasswordController.text,
                              'password_confirmation':
                                  signUpConfirmPassController.text,
                              'login_as': "lawyer",
                            },
                            true,
                            signUpWithEmailRepo);
                      }
                    },
                  ),
                  const SizedBox(height: 28),
                  GestureDetector(
                    onTap: () {
                      Get.back();
                    },
                    child:Text("Have already account please sign in",
                        style: TextStyle(color:Theme.of(context).textTheme.bodyLarge!.color,)),
                  ),
                  SizedBox(height: 18.h),
                  Row(
                    children:   [
                      Expanded(child: Divider(color: AppColors.grey)),
                      Expanded(
                        child: Center(
                          child: Text(
                            "Or",
                            style: TextStyle(color: Theme.of(context).textTheme.bodyLarge!.color),
                          ),
                        ),
                      ),
                      Expanded(child: Divider(color: AppColors.grey)),
                    ],
                  ),
                  SizedBox(height: 18.h),
                  ButtonWidgetThree(
                    buttonIcon: "assets/icons/Google.png",
                    buttonText: "Login Via Google",
                    iconHeight: 25.h,
                    onTap: () {
                      // Get.find<SigninController>().signInWithGoogle();
                    },
                  ),
                  SizedBox(height: 15),
                  ButtonWidgetThree(
                    buttonIcon: "assets/icons/Facebook.png",
                    buttonText: "Login Via Facebook",
                    iconHeight: 25.h,
                    onTap: () {},
                  ),
                  SizedBox(height: 20),
                ],
              ),
            ),
           
      ),
    );
  }
}
