import 'dart:developer';

import 'package:cool_alert/cool_alert.dart';
import 'package:country_picker/country_picker.dart';
import 'package:fuodz/constants/ui_data/dark_forms.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:fuodz/client/views/pages/register_type.dart';
import 'package:fuodz/constants/app_routes.dart';
import 'package:fuodz/constants/app_strings.dart';
import 'package:fuodz/client/models/api_response.dart';
import 'package:fuodz/client/requests/auth.request.dart';
import 'package:fuodz/consulting/widgets/lawyer_bottom_navigationt.dart';
import 'package:fuodz/services/auth.service.dart';
import 'package:fuodz/services/social_media_login.service.dart';
import 'package:fuodz/traits/qrcode_scanner.trait.dart';
import 'package:fuodz/utils/utils.dart';
import 'package:fuodz/client/views/pages/auth/forgot_password.page.dart';
import 'package:fuodz/widgets/bottomsheets/account_verification_entry.dart';
import 'package:fuodz/zocdoc/views/Doctor/DoctorTabScreen.dart';
import 'package:localize_and_translate/localize_and_translate.dart';
import 'base.view_model.dart';
import 'package:velocity_x/velocity_x.dart';

class LoginViewModel extends MyBaseViewModel with QrcodeScannerTrait {
  TextEditingController phoneTEC = new TextEditingController();
  TextEditingController emailTEC = new TextEditingController();
  TextEditingController passwordTEC = new TextEditingController();

  //
  AuthRequest authRequest = AuthRequest();
  SocialMediaLoginService socialMediaLoginService = SocialMediaLoginService();
  bool otpLogin = AppStrings.enableOTPLogin;
  Country? selectedCountry;
  String? accountPhoneNumber;

  LoginViewModel(BuildContext context) {
    this.viewContext = context;
  }

  void initialise() async {
    //
    emailTEC.text = kReleaseMode ? "" : "driver@gmail.com";
    passwordTEC.text = kReleaseMode ? "" : "12345678";

    //phone login
    try {
      String countryCode = await Utils.getCurrentCountryCode();
      this.selectedCountry = Country.parse(countryCode);
    } catch (error) {
      this.selectedCountry = Country.parse("us");
    }
    notifyListeners();
  }

  toggleLoginType() {
    otpLogin = !otpLogin;
    notifyListeners();
  }

  showCountryDialPicker() {
    showCountryPicker(
      countryListTheme: darkCountryList(),
      context: viewContext,
      showPhoneCode: true,
      onSelect: countryCodeSelected,
    );
  }

  countryCodeSelected(Country country) {
    selectedCountry = country;
    notifyListeners();
  }

  void processOTPLogin() async {
    //
    accountPhoneNumber = "+${selectedCountry?.phoneCode}${phoneTEC.text}";
    // Validate returns true if the form is valid, otherwise false.
    if (formKey.currentState!.validate()) {
      //

      setBusyForObject(otpLogin, true);
      //phone number verification
      final apiResponse = await authRequest.verifyPhoneAccount(
        accountPhoneNumber!,
      );

      if (!apiResponse.allGood) {
        CoolAlert.show(
          borderRadius: 0.0,
          context: viewContext,
          type: CoolAlertType.error,
          title: "Login".tr(),
          text: apiResponse.message,
        );
        setBusyForObject(otpLogin, false);
        return;
      }

      setBusyForObject(otpLogin, false);
      //
      processCustomOTPVerification();
    }
  }

  processCustomOTPVerification() async {
    setBusyForObject(otpLogin, true);
    try {
      await authRequest.sendOTP(accountPhoneNumber!);
      setBusyForObject(otpLogin, false);
      showVerificationEntry();
    } catch (error) {
      setBusyForObject(otpLogin, false);
      viewContext.showToast(msg: "$error", bgColor: Colors.red);
    }
  }

  //
  void showVerificationEntry() async {
    //
    setBusy(false);
    //
    await viewContext.push(
      (context) => AccountVerificationEntry(
        vm: this,
        phone: accountPhoneNumber!,
        onSubmit: (smsCode) {
          //
          verifyCustomOTP(smsCode);

          Navigator.pop(viewContext);
        },
        onResendCode: () async {
          try {
            final response = await authRequest.sendOTP(
              accountPhoneNumber!,
            );
            toastSuccessful(response.message ?? "Code sent successfully".tr());
          } catch (error) {
            viewContext.showToast(msg: "$error", bgColor: Colors.red);
          }
        },
      ),
    );
  }

  void verifyCustomOTP(String smsCode) async {
    //
    setBusy(true);
    // Sign the user in (or link) with the credential
    try {
      final apiResponse = await authRequest.verifyOTP(
        accountPhoneNumber!,
        smsCode,
        isLogin: true,
      );

      //
      await handleDeviceLogin(apiResponse);
    } catch (error) {
      viewContext.showToast(msg: "$error", bgColor: Colors.red);
    }
    //
    setBusy(false);
  }

  //REGULAR LOGIN
  void processLogin() async {
    // Validate returns true if the form is valid, otherwise false.
    if (formKey.currentState!.validate()) {
      //

      setBusy(true);

      final apiResponse = await authRequest.loginRequest(
        email: emailTEC.text,
        password: passwordTEC.text,
      );

      //
      await handleDeviceLogin(apiResponse);

      setBusy(false);
    }
  }

  //QRCode login
  void initateQrcodeLogin() async {
    //
    final loginCode = await openScanner(viewContext);
    if (loginCode == null) {
      toastError("Operation failed/cancelled".tr());
    } else {
      setBusy(true);

      try {
        final apiResponse = await authRequest.qrLoginRequest(
          code: loginCode,
        );
        //
        await handleDeviceLogin(apiResponse);
      } catch (error) {
        print("QR Code login error ==> $error");
      }

      setBusy(false);
    }
  }

  handleDeviceLogin(ApiResponse apiResponse) async {
    // try {
    if (apiResponse.hasError()) {
      //there was an error
      CoolAlert.show(
        borderRadius: 0.0,
        context: viewContext,
        type: CoolAlertType.error,
        title: "Login Failed".tr(),
        text: apiResponse.message,
      );
    } else {
      //everything works well
      log(apiResponse.body.toString());
      log(apiResponse.body["user"].toString());
      // return;
      setBusy(true);
      await AuthServices.saveUser(apiResponse.body["user"]);
      var role = apiResponse.body["user"]['role_name'];
      var type = apiResponse.body["user"]['type'];
      if (role == 'manager') {
        await AuthServices.saveVendor(apiResponse.body["vendor"]);
      }

      if (apiResponse.body["vehicle"] != null) {
        await AuthServices.saveVehicle(apiResponse.body["vehicle"]);
      }
      await AuthServices.setAuthBearerToken(apiResponse.body["token"]);
      await AuthServices.isAuthenticated();
      setBusy(false);

      if (type == 'doctor') {
        Navigator.pushReplacement(viewContext,
            MaterialPageRoute(builder: (context) => DoctorTabsScreen()));
      } else if (type == 'lawyer') {
        Navigator.pushAndRemoveUntil(
          viewContext,
          MaterialPageRoute(
              builder: (context) => LawyerBottomNavigationWidget()),
          (_) => false,
        );
      } else {
        // //go to home
        Navigator.of(viewContext).pushNamedAndRemoveUntil(
          role == 'driver'
              ? DriverAppRoutes.homeRoute
              : apiResponse.body["user"]['vendor_id'] == null
                  ? AppRoutes.homeRoute
                  : VendorAppRoutes.homeRoute,
          (_) => false,
        );
      }
    }
  }

  ///

  void openRegister({
    String? email,
    String? name,
    String? phone,
  }) async {
    Navigator.of(viewContext).push(
      MaterialPageRoute(
        builder: (context) => RegisterTypeScreen(),
      ),
    );
  }

  void openForgotPassword() {
    Navigator.of(viewContext).push(
      MaterialPageRoute(
        builder: (context) => ForgotPasswordPage(),
      ),
    );
  }
}
