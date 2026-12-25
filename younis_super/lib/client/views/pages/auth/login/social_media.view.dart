import 'dart:io';

import 'package:flutter/material.dart';
import 'package:fuodz/constants/app_strings.dart';
import 'package:fuodz/client/view_models/login.view_model.dart';
import 'package:sign_in_with_apple/sign_in_with_apple.dart';
import 'package:velocity_x/velocity_x.dart';

class SocialMediaView extends StatelessWidget {
  const SocialMediaView(
    this.model, {
    this.bottomPadding = Vx.dp48,
    Key? key,
  }) : super(key: key);

  final LoginViewModel model;
  final double bottomPadding;

  @override
  Widget build(BuildContext context) {
    return Visibility(
      visible: AppStrings.googleLogin ||
          AppStrings.facebbokLogin ||
          (Platform.isIOS && AppStrings.appleLogin),
      child: VStack(
        [
          //facebook
          Visibility(
            visible: AppStrings.facebbokLogin,
            child: _button(
              "Facebook",
              Icons.facebook,
              onPressed: () {
                model.socialMediaLoginService.facebookLogin(model);
              },
            ).wFull(context).pOnly(bottom: Vx.dp4),
          ),
          //google
          Visibility(
            visible: AppStrings.googleLogin,
            child: _button(
              "Google",
              Icons.g_mobiledata,
              onPressed: () {
                model.socialMediaLoginService.googleLogin(model);
              },
            ).wFull(context).pOnly(bottom: Vx.dp10),
          ),

          //apple
          Visibility(
            visible: Platform.isIOS && AppStrings.appleLogin,
            child: SignInWithAppleButton(
              onPressed: () => model.socialMediaLoginService.appleLogin(model),
            ),
          ),
        ],
      ).px24().pOnly(bottom: bottomPadding),
    );
  }

  // flutter_signin_button no longer compiles with current Flutter.
  Widget _button(
    String name,
    IconData icon, {
    required VoidCallback onPressed,
  }) {
    return ElevatedButton.icon(
      style: ElevatedButton.styleFrom(
        backgroundColor: Colors.white,
        foregroundColor: Colors.black87,
        iconColor: Colors.black87,
        minimumSize: const Size.fromHeight(44),
      ),
      icon: Icon(icon, size: 28),
      label: Text(
        "Sign in with $name",
        style: const TextStyle(color: Colors.black87),
      ),
      onPressed: onPressed,
    );
  }
}
