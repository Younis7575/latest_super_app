import 'dart:convert';
import 'dart:developer';
import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:fuodz/banking/core/utils/my_color.dart';
import 'package:fuodz/banking/core/utils/my_images.dart';
import 'package:fuodz/banking/views/components/buttons/circle_animated_button_with_text.dart';
import 'package:fuodz/banking/views/screens/deposits/bank_deposit_view.dart';
import 'package:fuodz/banking/views/screens/transaction/transaction_screen.dart';
import 'package:fuodz/banking/views/screens/transfer/bank_transfer_view.dart';
import 'package:fuodz/banking/views/screens/withdraw/bank_withdraw_view.dart';
import 'package:fuodz/constants/app_colors.dart';
import 'package:fuodz/constants/ui_data/ui_color.dart';
import 'package:fuodz/services/auth.service.dart';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:fuodz/banking/core/helper/shared_preference_helper.dart';
import 'package:fuodz/banking/core/route/route.dart';
import 'package:fuodz/banking/core/utils/method.dart';
import 'package:fuodz/banking/core/utils/my_strings.dart';
import 'package:fuodz/banking/data/model/authorization/authorization_response_model.dart';
import 'package:fuodz/banking/data/model/general_setting/general_settings_response_model.dart';
import 'package:fuodz/banking/data/model/global/response_model/response_model.dart';

class ApiClient extends GetxService {
  SharedPreferences sharedPreferences;
  ApiClient({required this.sharedPreferences});

  Future<ResponseModel> request(
    String uri,
    String method,
    Map<String, dynamic>? params, {
    bool passHeader = false,
    bool isOnlyAcceptType = false,
  }) async {
    log("token $uri");
    Uri url = Uri.parse(uri);
    http.Response response;
    token = await AuthServices.getAuthBearerToken();

    // try {
    if (method == Method.postMethod) {
      if (passHeader) {
        // initToken();
        if (isOnlyAcceptType) {
          response = await http.post(url, body: params, headers: {
            "Accept": "application/json",
          });
        } else {
          response = await http.post(url, body: params, headers: {
            "Accept": "application/json",
            "Authorization": "Bearer $token"
          });
        }
      } else {
        response = await http.post(url, body: params);
      }
    } else if (method == Method.postMethod) {
      if (passHeader) {
        // initToken();
        response = await http.post(url, body: params, headers: {
          "Accept": "application/json",
          "Authorization": "$tokenType $token"
        });
      } else {
        response = await http.post(url, body: params);
      }
    } else if (method == Method.deleteMethod) {
      response = await http.delete(url);
    } else if (method == Method.updateMethod) {
      response = await http.patch(url);
    } else {
      if (passHeader) {
        // initToken();
        response = await http.get(url, headers: {
          "Accept": "application/json",
          "Authorization": "$tokenType $token"
        });
      } else {
        response = await http.get(url);
        log(response.body);
      }
    }

    print(response.statusCode);
    print(response.body.toString());
    print(url.toString());
    print(token);

    if (response.statusCode == 200) {
      print(response.body.toString());
      // try {
      AuthorizationResponseModel model =
          AuthorizationResponseModel.fromJson(jsonDecode(response.body));
      if (model.remark == 'profile_incomplete') {
        // Get.toNamed(RouteHelper.profileCompleteScreen);
      } else if (model.remark == 'kyc_verification') {
        Get.offAndToNamed(RouteHelper.kycScreen);
      } else if (model.remark == 'unauthenticated') {
        sharedPreferences.setBool(SharedPreferenceHelper.rememberMeKey, false);
        sharedPreferences.remove(SharedPreferenceHelper.token);
        // Get.offAllNamed(RouteHelper.loginScreen);
      }
      // } catch (e) {
      //   e.toString();
      // }

      return ResponseModel(true, 'Success', 200, response.body);
    } else if (response.statusCode == 401) {
      sharedPreferences.setBool(SharedPreferenceHelper.rememberMeKey, false);
      // Get.offAllNamed(RouteHelper.loginScreen);
      return ResponseModel(
          false, MyStrings.unAuthorized.tr, 401, response.body);
    } else if (response.statusCode == 500) {
      return ResponseModel(false, MyStrings.serverError.tr, 500, response.body);
    } else {
      return ResponseModel(
          false, MyStrings.somethingWentWrong.tr, 499, response.body);
    }
    // } on SocketException {
    //   return ResponseModel(false, MyStrings.noInternet.tr, 503, '');
    // } on FormatException {
    //   return ResponseModel(false, MyStrings.badResponseMsg.tr, 400, '');
    // } catch (e) {
    //   return ResponseModel(false, MyStrings.somethingWentWrong.tr, 499, '');
    // }
  }

  String token = '';
  String tokenType = '';

  initToken() {
    if (sharedPreferences.containsKey(SharedPreferenceHelper.accessTokenKey)) {
      String? t =
          sharedPreferences.getString(SharedPreferenceHelper.accessTokenKey);
      String? tType =
          sharedPreferences.getString(SharedPreferenceHelper.accessTokenType);
      token = t ?? '';
      tokenType = tType ?? 'Bearer';
    } else {
      token = '';
      tokenType = 'Bearer';
    }
  }

  storeGeneralSetting(GeneralSettingsResponseModel model) {
    String json = jsonEncode(model.toJson());
    sharedPreferences.setString(SharedPreferenceHelper.generalSettingKey, json);
    getGSData();
  }

  GeneralSettingsResponseModel getGSData() {
    String pre =
        sharedPreferences.getString(SharedPreferenceHelper.generalSettingKey) ??
            '';
    if (pre.isNotEmpty && pre != 'null') {
      GeneralSettingsResponseModel model =
          GeneralSettingsResponseModel.fromJson(jsonDecode(pre));
      return model;
    } else {
      GeneralSettingsResponseModel model = GeneralSettingsResponseModel();
      return model;
    }
  }

  String getCurrencyOrUsername(
      {bool isCurrency = true, bool isSymbol = false}) {
    if (isCurrency) {
      String pre = sharedPreferences
              .getString(SharedPreferenceHelper.generalSettingKey) ??
          '';
      GeneralSettingsResponseModel model =
          GeneralSettingsResponseModel.fromJson(jsonDecode(pre));
      String currency = isSymbol
          ? model.data?.generalSetting?.curSym ?? ''
          : model.data?.generalSetting?.curText ?? '';
      return currency;
    } else {
      String username =
          sharedPreferences.getString(SharedPreferenceHelper.userNameKey) ?? '';
      return username;
    }
  }

  bool getPasswordStrengthStatus() {
    String pre =
        sharedPreferences.getString(SharedPreferenceHelper.generalSettingKey) ??
            '';
    GeneralSettingsResponseModel model =
        GeneralSettingsResponseModel.fromJson(jsonDecode(pre));
    bool checkPasswordStrength =
        model.data?.generalSetting?.securePassword.toString() == '0'
            ? false
            : true;
    return checkPasswordStrength;
  }

  int getOtpTimerTime() {
    String pre =
        sharedPreferences.getString(SharedPreferenceHelper.generalSettingKey) ??
            '';
    GeneralSettingsResponseModel model =
        GeneralSettingsResponseModel.fromJson(jsonDecode(pre));
    String timer = model.data?.generalSetting?.otpTime ?? '300';
    return int.tryParse(timer) ?? 300;
  }

  List<String> getAuthorizationList() {
    String pre =
        sharedPreferences.getString(SharedPreferenceHelper.generalSettingKey) ??
            '';
    GeneralSettingsResponseModel model =
        GeneralSettingsResponseModel.fromJson(jsonDecode(pre));
    List<String> authList = [];
    String selectOne = MyStrings.selectOne;
    authList.insert(0, selectOne);
    bool isEmailEnable =
        model.data?.generalSetting?.modules?.otpEmail == '1' ? true : false;
    bool isSMSEnable =
        model.data?.generalSetting?.modules?.otpSms == '1' ? true : false;
    if (isEmailEnable) {
      authList.add(MyStrings.email);
    }
    if (isSMSEnable) {
      authList.add(MyStrings.sms);
    }
    return authList;
  }

  List<Widget> getModuleList() {
    List<Widget> moduleList = [];

    bool isDepositEnable = true;
    bool isWithdrawEnable = true;
    // bool isFDREnable = true;
    // bool isDPSEnable = true;
    // bool isLoanEnable = true;
    // bool isReferralEnable = true;
    // bool isWireTransferEnable = model.data?.generalSetting?.modules?.referralSystem=='0'?false:true;

    if (isDepositEnable) {
      moduleList.add(CircleAnimatedButtonWithText(
        buttonName: MyStrings.deposit,
        height: 40,
        width: 40,
        backgroundColor:AppColor.primaryColor,
        child: Icon(Icons.currency_exchange),
        onTap: () {

          Get.to(()=>BankDepositeView());
        },
      ));
    }

    // if (isFDREnable) {
    //   moduleList.add(CircleAnimatedButtonWithText(
    //     buttonName: MyStrings.fdr,
    //     height: 40,
    //     width: 40,
    //     backgroundColor: MyColor.colorWhite,
    //     child: SvgPicture.asset(MyImages.fdrIcon,
    //          color:AppColor.shimmerBaseColor, height: 20, width: 20),
    //     onTap: () { 
    //       Get.to(()=>FDRScreen());
    //     },
    //   ));
    // }
    // if (isDPSEnable) {
    //   print(MyStrings.dps.tr);
    //   moduleList.add(CircleAnimatedButtonWithText(
    //     buttonName: MyStrings.dps,
    //     height: 40,
    //     width: 40,
    //     backgroundColor: MyColor.colorWhite,
    //     child: SvgPicture.asset(MyImages.dpsIcon,
    //          color:AppColor.shimmerBaseColor, height: 20, width: 20),
    //     onTap: () {
    //       // Get.toNamed(RouteHelper.dpsScreen);
    //       Get.to(()=>DPSScreen());
    //     },
    //   ));
    // }
    // if (isLoanEnable) {
    //   moduleList.add(CircleAnimatedButtonWithText(
    //     buttonName: MyStrings.loan,
    //     height: 40,
    //     width: 40,
    //     backgroundColor: MyColor.colorWhite,
    //     child: Icon(Icons.money),
    //     onTap: () {
    //       Get.to(()=>LoanScreen());
    //       // Get.toNamed(RouteHelper.loanScreen);
    //     },
    //   ));
    // }
    if (isWithdrawEnable) {
      moduleList.add(CircleAnimatedButtonWithText(
        buttonName: MyStrings.withdrawal,
        height: 40,
        width: 40,
        backgroundColor: MyColor.colorWhite,
        child: SvgPicture.asset(MyImages.withdrawIcon,
             color:AppColor.shimmerBaseColor, height: 20, width: 20),
        onTap: () {
          // Get.toNamed(RouteHelper.withdrawScreen);
          // Get.to(()=>WithdrawScreen());
          Get.to(()=>BankWithdrawView());
          
        },
      ));
    }

    moduleList.add(CircleAnimatedButtonWithText(
      buttonName: MyStrings.transfer,
      height: 40,
      width: 40,
      backgroundColor: MyColor.colorWhite,
      child: SvgPicture.asset(MyImages.transferIcon2,
          color:AppColor.shimmerBaseColor, height: 20, width: 20),
      onTap: () {
        // Get.toNamed(RouteHelper.transferScreen);
        Get.to(()=>Bank_Transfer_View());
      },
    ));
    moduleList.add(CircleAnimatedButtonWithText(
      buttonName: MyStrings.transaction,
      height: 40,
      width: 40,
      backgroundColor: MyColor.colorWhite,
      child: SvgPicture.asset(MyImages.transactionIcon,
           color:AppColor.shimmerBaseColor,height: 20, width: 20),
      onTap: () {
        // Get.toNamed(RouteHelper.transactionScreen);
        Get.to(()=>TransactionScreen());
      },
    ));

    // if (isReferralEnable) {
    //   moduleList.add(CircleAnimatedButtonWithText(
    //     buttonName: MyStrings.referral,
    //     height: 40,
    //     width: 40,
    //     backgroundColor: MyColor.colorWhite,
    //     child: SvgPicture.asset(MyImages.referralIcon1,
    //         color:AppColor.shimmerBaseColor, height: 20, width: 20),
    //     onTap: () {
    //       // Get.toNamed(RouteHelper.referralScreen);
    //        Get.to(()=>ReferralScreen());
    //     },
    //   ));
    // }

    return moduleList;
  }

  bool isWireTransferEnable() {
    String pre =
        sharedPreferences.getString(SharedPreferenceHelper.generalSettingKey) ??
            '';
    GeneralSettingsResponseModel model =
        GeneralSettingsResponseModel.fromJson(jsonDecode(pre));
    bool isWireTransferEnable =
        model.data?.generalSetting?.modules?.referralSystem == '0'
            ? false
            : true;

    return true;
  }
}
