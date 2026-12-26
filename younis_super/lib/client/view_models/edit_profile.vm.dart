import 'dart:io';

import 'package:cool_alert/cool_alert.dart';
import 'package:country_picker/country_picker.dart';
import 'package:fuodz/constants/ui_data/dark_forms.dart';
import 'package:flutter/material.dart';
import 'package:fuodz/constants/ui_data/ui_color.dart';
import 'package:image_picker/image_picker.dart';
import 'package:fuodz/client/models/user.dart';
import 'package:fuodz/client/requests/auth.request.dart';
import 'package:fuodz/services/auth.service.dart';
import 'package:fuodz/client/view_models/base.view_model.dart';
import 'package:localize_and_translate/localize_and_translate.dart';

class EditProfileViewModel extends MyBaseViewModel {
  User? currentUser;
  File? newPhoto;
  //the textediting controllers
  TextEditingController nameTEC = new TextEditingController();
  TextEditingController emailTEC = new TextEditingController();
  TextEditingController phoneTEC = new TextEditingController();
  Country? selectedCountry;
  String? accountPhoneNumber;

  //
  AuthRequest _authRequest = AuthRequest();
  final picker = ImagePicker();

  EditProfileViewModel(BuildContext context) {
    this.viewContext = context;
    try {
      this.selectedCountry = Country.parse(
        AuthServices.currentUser!.countryCode!,
      );
    } catch (error) {
      this.selectedCountry = Country.parse("us");
    }
  }

  void initialise() async {
    //
    currentUser = await AuthServices.getCurrentUser();
    nameTEC.text = currentUser!.name;
    emailTEC.text = currentUser!.email;
    String rawPhone = currentUser!.rawPhone ?? currentUser!.phone;
    //remove non mobile number characters
    final international = rawPhone.trim().startsWith("+");
    rawPhone = rawPhone.replaceAll(RegExp(r"[^0-9]"), "");
    //the dial code is shown next to the field and is added again on saving
    if (international) {
      if (!rawPhone.startsWith(selectedCountry!.phoneCode)) {
        for (int i = 4; i > 0; i--) {
          final country = rawPhone.length > i
              ? CountryParser.tryParsePhoneCode(rawPhone.substring(0, i))
              : null;
          if (country != null) {
            selectedCountry = country;
            break;
          }
        }
      }
      if (rawPhone.startsWith(selectedCountry!.phoneCode)) {
        rawPhone = rawPhone.substring(selectedCountry!.phoneCode.length);
      }
    }
    phoneTEC.text = rawPhone;
    notifyListeners();
  }

  //
  void changePhoto() async {
    final pickedFile = await picker.pickImage(source: ImageSource.gallery);
    if (pickedFile != null) {
      newPhoto = File(pickedFile.path);
    } else {
      newPhoto = null;
    }

    notifyListeners();
  }

  //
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

  //
  processUpdate() async {
    //
    if (formKey.currentState!.validate()) {
      //
      setBusy(true);

      //
      accountPhoneNumber = "+${selectedCountry?.phoneCode}${phoneTEC.text}";
      print("Phone ==> $accountPhoneNumber");

      final apiResponse = await _authRequest.updateProfile(
        photo: newPhoto,
        name: nameTEC.text,
        email: emailTEC.text,
        phone: accountPhoneNumber,
        countryCode: selectedCountry?.countryCode,
      );

      //
      setBusy(false);

      //update local data if all good
      if (apiResponse.allGood) {
        //everything works well
        await AuthServices.saveUser(apiResponse.body["user"], reload: false);
      }

      //
      CoolAlert.show(
        backgroundColor: PaintColor.PaintBlue ,
        borderRadius: 0.0,
        context: viewContext,
        type: apiResponse.allGood ? CoolAlertType.success : CoolAlertType.error,
        title: "Profile Update".tr(),
        text: apiResponse.message,
        confirmBtnColor: PaintColor.PaintNeon,
        onConfirmBtnTap: apiResponse.allGood
            ? () {
                //
                Navigator.pop(viewContext);
                Navigator.pop(viewContext);
              }
            : null,
      );
    }
  }
}
