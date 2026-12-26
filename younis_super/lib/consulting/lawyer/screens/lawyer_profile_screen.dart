import 'dart:developer';
import 'dart:io';

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:fuodz/constants/app_colors.dart';
import 'package:fuodz/constants/app_text_styles.dart';
import 'package:fuodz/constants/ui_data/ui_bg.dart';
import 'package:fuodz/constants/ui_data/custom_outline.dart';
import 'package:fuodz/constants/ui_data/ui_color.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';
import 'package:modal_progress_hud_nsn/modal_progress_hud_nsn.dart';
import 'package:fuodz/betting/app/components/extension.dart';

import '../../api_services/post_service.dart';
import '../../api_services/urls.dart';
import '../../config/app_colors.dart';
import '../../config/app_text_styles.dart';
import '../controllers/edit_profile_controller.dart';
import 'package:fuodz/consulting/user/controllers/general_controller.dart';
import '../repositories/edit_user_profile_repo.dart';
import '../repositories/logged_in_user_repo.dart';
import '../../api_services/get_service.dart';

import '../../widgets/appbar_widget.dart';
import '../../widgets/button_widget.dart';
import '../../widgets/custom_dialog.dart';
import '../../widgets/text_form_field_widget.dart';

class LawyerProfileScreen extends StatefulWidget {
  const LawyerProfileScreen({super.key});

  @override
  State<LawyerProfileScreen> createState() => LawyerProfileScreenState();
}

class LawyerProfileScreenState extends State<LawyerProfileScreen> {
  final GlobalKey<FormState> _userProfileUpdateFormKey = GlobalKey();
  final editProfileLogic = Get.put(EditProfileController());
  final generalLogic = Get.put(GeneralController());

  @override
  void initState() {
    super.initState();
    editProfileLogic.profileImage = null;
    _fill();
    // The saved profile, so that the form does not open empty.
    getMethod(context, getLoggedInUserUrl, null, true, (c, ok, response) {
      loggedInUserRepo(c, ok, response);
      if (ok && mounted) setState(_fill);
    });
  }

  void _fill() {
    editProfileLogic.userProfileFirstNameController.text =
        generalLogic.currentLawyerModel?.loginInfo?.firstName ?? '';

    editProfileLogic.userProfileLastNameController.text =
        generalLogic.currentLawyerModel?.loginInfo?.lastName ?? '';

    editProfileLogic.userProfileUserNameController.text =
        generalLogic.currentLawyerModel?.loginInfo?.userName ?? '';

    editProfileLogic.userProfileDescriptionController.text =
        generalLogic.currentLawyerModel?.loginInfo?.description ?? '';

    editProfileLogic.userProfileAddressLine1Controller.text =
        generalLogic.currentLawyerModel?.loginInfo?.addressLine1 ?? '';

    editProfileLogic.userProfileAddressLine2Controller.text =
        generalLogic.currentLawyerModel?.loginInfo?.addressLine2 ?? '';

    editProfileLogic.userProfileZipCodeController.text =
        generalLogic.currentLawyerModel?.loginInfo?.zipCode ?? '';

    // editProfileLogic.uploadedProfileImage =
    //     generalLogic.currentLawyerModel?.loginInfo?.image;

    log("${generalLogic.currentLawyerModel?.loginInfo?.image} Log Image");
  }

  @override
  Widget build(BuildContext context) {
    return GetBuilder<GeneralController>(builder: (generalController) {
      return GetBuilder<EditProfileController>(
          builder: (editProfileController) {
        return ModalProgressHUD(
            progressIndicator: CircularProgressIndicator(
              valueColor: AlwaysStoppedAnimation<Color>(AppColor.primaryColor),
            ),
            inAsyncCall: generalController.formLoaderController,
            child: GestureDetector(
              onTap: () {
                final FocusScopeNode currentFocus = FocusScope.of(context);
                if (!currentFocus.hasPrimaryFocus) {
                  currentFocus.unfocus();
                }
              },
              child: Scaffold(
                 backgroundColor: PaintColor.bgColor,
                appBar: PreferredSize(
                  preferredSize: const Size.fromHeight(56),
                  child: AppBarWidget(
                    richTextSpan: TextSpan(
                      text: 'Profile',
                      style: TextStyle(
                          color: Theme.of(context).textTheme.bodyLarge!.color),
                      children: <TextSpan>[],
                    ),
                    leadingIcon: Icons.arrow_left,
                    leadingOnTap: () {
                      Get.back();
                    },
                  ),
                ),
                body: SingleChildScrollView(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(18, 18, 18, 18),
                    child: Form(
                      key: _userProfileUpdateFormKey,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          CustomOutline(
                            child: Row(
                              children: [
                                GestureDetector(
                                  onTap: () {
                                    imagePickerDialog(context);
                                  },
                                  child: editProfileLogic.profileImage == null
                                      ? generalLogic.currentLawyerModel == null
                                          ? Container(
                                              padding:
                                                  const EdgeInsets.fromLTRB(
                                                      20, 20, 20, 20),
                                              decoration: BoxDecoration(
                                                  borderRadius:
                                                      BorderRadius.zero,
                                                  color: AppColor.primaryColor,
                                                  
                                                  ),
                                              child: Column(
                                                children: [
                                                  Icon(Icons
                                                      .file_upload_outlined),
                                                  const SizedBox(height: 4),
                                                  Text(
                                                    "Upload image",
                                                   style: TextStyle(color:Theme.of(context).textTheme.bodyMedium!.color),
                                                  )
                                                ],
                                              ),
                                            )
                                          : generalLogic.currentLawyerModel!
                                                      .loginInfo!.image ==
                                                  null
                                              ? Container(
                                                  padding:
                                                      const EdgeInsets.fromLTRB(
                                                          20, 20, 20, 20),
                                                  decoration: BoxDecoration(
                                                      borderRadius:
                                                          BorderRadius.zero,
                                                      color: Theme.of(context)
                                                          .cardColor,
                                                      boxShadow: [
                                                        BoxShadow(
                                                            color: Colors.grey,
                                                            blurRadius: 2,
                                                            offset: Offset(
                                                                0.0, 0.2))
                                                      ]),
                                                  child: Column(
                                                    children: [
                                                      Icon(Icons
                                                          .file_upload_outlined),
                                                      const SizedBox(height: 4),
                                                      Text(
                                                        "Upload image",
                                                        style: TextStyle(color:Theme.of(context).textTheme.bodyMedium!.color),
                                                      )
                                                    ],
                                                  ),
                                                )
                                              : Image.network(
                                                  scale: 4,
                                                  mediaLink(generalLogic.currentLawyerModel!.loginInfo!.image),
                                                  fit: BoxFit.cover,
                                                  height: 110,
                                                  width: 120.w,
                                                )
                                      : Image.file(
                                          scale: 3,
                                          // '$mediaUrl${generalLogic.currentLawyerModel!.loginInfo!.image}',
                                          editProfileController.profileImage!,
                                          height: 110,
                                          width: 120.w,
                                          fit: BoxFit.cover,
                                        ),
                                ),
                                const SizedBox(width: 16),
                                Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [],
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 18),
                          TextFormFieldWidget(
                            hintText: '* First Name',
                            controller: editProfileController
                                .userProfileFirstNameController,
                            onChanged: (String? value) {
                              editProfileController
                                      .userProfileFirstNameController.text ==
                                  value;
                              editProfileController.update();
                            },
                            validator: (value) {
                              if (value!.isEmpty) {
                                return 'First Name Field Required';
                              } else {
                                return null;
                              }
                            },
                          ),
                          const SizedBox(height: 14),
                          TextFormFieldWidget(
                            hintText: '* Last Name',
                            controller: editProfileController
                                .userProfileLastNameController,
                            onChanged: (String? value) {
                              editProfileController
                                      .userProfileLastNameController.text ==
                                  value;
                              editProfileController.update();
                            },
                            validator: (value) {
                              if (value!.isEmpty) {
                                return 'Last Name Field Required';
                              } else {
                                return null;
                              }
                            },
                          ),
                          const SizedBox(height: 14),
                          TextFormFieldWidget(
                            hintText: '* User Name',
                            controller: editProfileController
                                .userProfileUserNameController,
                            onChanged: (String? value) {
                              editProfileController
                                      .userProfileUserNameController.text ==
                                  value;
                              editProfileController.update();
                            },
                            validator: (value) {
                              if (value!.isEmpty) {
                                return 'User Name Field Required';
                              } else {
                                return null;
                              }
                            },
                          ),
                          const SizedBox(height: 14),
                          TextFormFieldWidget(
                            hintText: '* Description',
                            controller: editProfileController
                                .userProfileDescriptionController,
                            onChanged: (String? value) {
                              editProfileController
                                      .userProfileDescriptionController.text ==
                                  value;
                              editProfileController.update();
                            },
                            validator: (value) {
                              if (value!.isEmpty) {
                                return 'Description Field Required';
                              } else {
                                return null;
                              }
                            },
                          ),
                          const SizedBox(height: 14),
                          TextFormFieldWidget(
                            hintText: '* Address Line 1',
                            controller: editProfileController
                                .userProfileAddressLine1Controller,
                            onChanged: (String? value) {
                              editProfileController
                                      .userProfileAddressLine1Controller.text ==
                                  value;
                              editProfileController.update();
                            },
                            validator: (value) {
                              if (value!.isEmpty) {
                                return 'Address Line 1 Field Required';
                              } else {
                                return null;
                              }
                            },
                          ),
                          const SizedBox(height: 14),
                          TextFormFieldWidget(
                            hintText: '* Address Line 2',
                            controller: editProfileController
                                .userProfileAddressLine2Controller,
                            onChanged: (String? value) {
                              editProfileController
                                      .userProfileAddressLine2Controller.text ==
                                  value;
                              editProfileController.update();
                            },
                            validator: (value) {
                              if (value!.isEmpty) {
                                return 'Address Line 2 Field Required';
                              } else {
                                return null;
                              }
                            },
                          ),
                          const SizedBox(height: 14),
                          TextFormFieldWidget(
                            hintText: '* Zip Code',
                            controller: editProfileController
                                .userProfileZipCodeController,
                            onChanged: (String? value) {
                              editProfileController
                                      .userProfileZipCodeController.text ==
                                  value;
                              editProfileController.update();
                            },
                            validator: (value) {
                              if (value!.isEmpty) {
                                return 'Zip Code Field Required';
                              } else {
                                return null;
                              }
                            },
                          ),
                          const SizedBox(height: 24),
                          ButtonWidgetOne(
                              onTap: () async {
                                ///---keyboard-close
                                FocusScopeNode currentFocus =
                                    FocusScope.of(context);
                                if (!currentFocus.hasPrimaryFocus) {
                                  currentFocus.unfocus();
                                }
                                if (_userProfileUpdateFormKey.currentState!
                                    .validate()) {
                                  if (editProfileController.profileImage !=
                                      null) {
                                    log("${editProfileController.profileImage!.path} Inside If");
                                    log(editProfileController
                                        .userProfileFirstNameController.text);
                                    log(editProfileController
                                        .userProfileLastNameController.text);
                                    log(editProfileController
                                        .userProfileUserNameController.text);
                                    log(editProfileController
                                        .userProfileDescriptionController.text);
                                    log(editProfileController
                                        .userProfileZipCodeController.text);
                                    log(editProfileController
                                        .userProfileAddressLine1Controller
                                        .text);
                                    Get.find<GeneralController>()
                                        .updateFormLoaderController(true);

                                    editUserProfileImageRepo(
                                      editProfileController
                                          .userProfileFirstNameController.text,
                                      editProfileController
                                          .userProfileLastNameController.text,
                                      editProfileController
                                          .userProfileUserNameController.text,
                                      editProfileController
                                          .userProfileDescriptionController
                                          .text,
                                      editProfileController
                                          .userProfileAddressLine1Controller
                                          .text,
                                      editProfileController
                                          .userProfileAddressLine2Controller
                                          .text,
                                      // 1,
                                      // 1,
                                      // 1,
                                      editProfileController
                                          .userProfileZipCodeController.text,
                                      [1],
                                      [1],
                                      [1],
                                      editProfileController.profileImage,
                                      editProfileController.profileImage,
                                    );
                                  } else if (generalLogic.currentLawyerModel
                                              ?.loginInfo!.image !=
                                          null &&
                                      editProfileController.profileImage ==
                                          null) {
                                    log(editProfileController
                                        .userProfileFirstNameController.text);
                                    log(editProfileController
                                        .userProfileLastNameController.text);
                                    log(editProfileController
                                        .userProfileUserNameController.text);
                                    log(editProfileController
                                        .userProfileDescriptionController.text);
                                    log(editProfileController
                                        .userProfileZipCodeController.text);
                                    log(editProfileController
                                        .userProfileAddressLine1Controller
                                        .text);
                                    Get.find<GeneralController>()
                                        .updateFormLoaderController(true);
                                    postMethod(
                                        context,
                                        editUserProfileURL,
                                        {
                                          "logged_in_as": "lawyer",
                                          "first_name": editProfileController
                                              .userProfileFirstNameController
                                              .text,
                                          "last_name": editProfileController
                                              .userProfileLastNameController
                                              .text,
                                          "user_name": editProfileController
                                              .userProfileUserNameController
                                              .text,
                                          "description": editProfileController
                                              .userProfileDescriptionController
                                              .text,
                                          "address_line_1": editProfileController
                                              .userProfileAddressLine1Controller
                                              .text,
                                          "address_line_2": editProfileController
                                              .userProfileAddressLine2Controller
                                              .text,
                                          "city_id": 1,
                                          "country_id": 1,
                                          "state_id": 1,
                                          "zip_code": editProfileController
                                              .userProfileZipCodeController
                                              .text,
                                          "lawyer_categories": [1],
                                          "languages": [1],
                                          "tags": [1],
                                        },
                                        true,
                                        editUserProfileDataRepo);
                                  } else {
                                    showDialog(
                                        context: context,
                                        barrierDismissible: false,
                                        builder: (BuildContext context) {
                                          return CustomDialogBox(
                                            title: 'Sorry',
                                            titleColor: AppColor
                                                .primaryColor,
                                            descriptions: 'Please choose a profile picture first.',
                                            text: 'Ok',
                                            functionCall: () {
                                              Navigator.pop(context);
                                            },
                                            icon: Icons.error_outline,
                                          );
                                        });
                                  }
                                }
                              },
                              buttonText: "Save Profile",
                              buttonTextStyle: TextStyle(color:AppColor.shimmerBaseColor),
                              borderRadius: 10,
                              buttonColor: AppColors.primaryColor),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ));
      });
    });
  }

  void imagePickerDialog(BuildContext context) {
    showDialog(
        context: context,
        builder: (BuildContext context) {
          return CupertinoAlertDialog(
            actions: <Widget>[
              CupertinoDialogAction(
                  isDefaultAction: true,
                  onPressed: () async {
                    Navigator.pop(context);
                    setState(() {
                      Get.find<EditProfileController>().profileImagesList = [];
                    });
                    Get.find<EditProfileController>().profileImagesList.add(
                        await ImagePicker().pickImage(
                            source: ImageSource.camera,
                            imageQuality: 10,
                            maxWidth: 400,
                            maxHeight: 600));
                    setState(() {
                      Get.find<EditProfileController>().profileImage = File(
                          Get.find<EditProfileController>()
                              .profileImagesList[0]
                              .path);
                    });
                  },
                  child: Text(
                    'Camera',
                   style: TextStyle(color:Theme.of(context).textTheme.bodyMedium!.color),
                  )),
              CupertinoDialogAction(
                  isDefaultAction: true,
                  onPressed: () async {
                    Navigator.pop(context);
                    setState(() {
                      Get.find<EditProfileController>().profileImagesList = [];
                    });
                    Get.find<EditProfileController>()
                        .profileImagesList
                        .add(await ImagePicker().pickImage(
                            // enableCloseButton: true,
                            // context: context,
                            source: ImageSource.gallery,
                            // barrierDismissible: true,
                            imageQuality: 10,
                            maxWidth: 400,
                            maxHeight: 600));
                    setState(() {
                      Get.find<EditProfileController>().profileImage = File(
                          Get.find<EditProfileController>()
                              .profileImagesList[0]
                              .path);
                    });
                  },
                  child: Text(
                    'Gallery',
                   style: TextStyle(color:Theme.of(context).textTheme.bodyMedium!.color),
                  )),
            ],
          );
        });
  }
}
