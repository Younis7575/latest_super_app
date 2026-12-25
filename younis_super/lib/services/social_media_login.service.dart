import 'package:fuodz/client/view_models/login.view_model.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:localize_and_translate/localize_and_translate.dart';
import 'package:sign_in_with_apple/sign_in_with_apple.dart';
import 'package:flutter_facebook_auth/flutter_facebook_auth.dart';
import 'dart:convert';
import 'dart:math';

import 'package:crypto/crypto.dart';

class SocialMediaLoginService {
  //

  //Google login
  void googleLogin(LoginViewModel model) async {
    //
    model.setBusy(true);
    try {
      //
      GoogleSignIn googleSignIn = GoogleSignIn(
        scopes: ['email', 'profile'],
      );
      try {
        // Trigger the authentication flow
        if (await googleSignIn.isSignedIn()) {
          await googleSignIn.disconnect();
        }
        final GoogleSignInAccount? googleUser = await googleSignIn.signIn();
        //
        if (googleUser == null) {
          throw "Google login failed".tr();
        }

        // Obtain the auth details from the request
        final GoogleSignInAuthentication googleAuth =
            await googleUser.authentication;

        //The backend checks Google's own token
        //
        // Sign the user in (or link) with the credential
        try {
          final apiResponse = await model.authRequest.socialLogin(
            googleUser.email,
            googleAuth.idToken,
            "google",
          );
          //
          if (apiResponse != null) {
            await model.handleDeviceLogin(apiResponse);
          } else {
            model.openRegister(
              email: googleUser.email,
              name: googleUser.displayName,
            );
          }
        } catch (error) {
          model.toastError("$error");
        }
        //
      } catch (error) {
        model.toastError("$error");
      }
    } catch (error) {
      model.toastError("$error");
    }
    model.setBusy(false);
  }

  //Facebook login
  void facebookLogin(LoginViewModel model) async {
    //
    model.setBusy(true);
    //
    try {
      final LoginResult result = await FacebookAuth.instance.login(
        permissions: ["email", "public_profile"],
      );
      if (result.status == LoginStatus.success) {
        // you are logged
        final AccessToken? accessToken = result.accessToken;
        if (accessToken == null) {
          throw "Facebook login failed".tr();
        }
        try {
          final userData = await FacebookAuth.instance.getUserData();

          //
          final apiResponse = await model.authRequest.socialLogin(
            "${userData["email"] ?? ""}",
            accessToken.token,
            "facebook",
          );
          //
          if (apiResponse != null) {
            await model.handleDeviceLogin(apiResponse);
          } else {
            model.openRegister(
              email: "${userData["email"] ?? ""}",
              name: "${userData["name"] ?? ""}",
            );
          }
        } catch (error) {
          model.toastError("$error");
        }
      } else {
        print(result.status);
        print(result.message);
        model.toastError("${result.message}");
      }
    } catch (error) {
      model.toastError("$error");
    }
    //
    model.setBusy(false);
  }

  //apple login
  void appleLogin(LoginViewModel model) async {
    //
    model.setBusy(true);
    try {
      //
      final rawNonce = generateNonce();
      final nonce = sha256ofString(rawNonce);

      //
      final credential = await SignInWithApple.getAppleIDCredential(
        scopes: [
          AppleIDAuthorizationScopes.email,
          AppleIDAuthorizationScopes.fullName,
        ],
        nonce: nonce,
      );


      // Sign the user in (or link) with the credential
      try {
        //
        final apiResponse = await model.authRequest.socialLogin(
          credential.email ?? "",
          credential.identityToken,
          "apple",
          nonce: rawNonce,
          uid: credential.userIdentifier,
        );
        //
        if (apiResponse != null) {
          await model.handleDeviceLogin(apiResponse);
        } else {
          model.openRegister(
            email: credential.email,
            name: credential.givenName,
          );
        }
      } catch (error) {
        model.toastError("$error");
      }
      //
    } catch (error) {
      model.toastError("$error");
    }
    model.setBusy(false);
  }

  String generateNonce([int length = 32]) {
    final charset =
        '0123456789ABCDEFGHIJKLMNOPQRSTUVXYZabcdefghijklmnopqrstuvwxyz-._';
    final random = Random.secure();
    return List.generate(length, (_) => charset[random.nextInt(charset.length)])
        .join();
  }

  /// Returns the sha256 hash of [input] in hex notation.
  String sha256ofString(String input) {
    final bytes = utf8.encode(input);
    final digest = sha256.convert(bytes);
    return digest.toString();
  }
}
