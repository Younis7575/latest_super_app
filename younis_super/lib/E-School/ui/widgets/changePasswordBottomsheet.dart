import 'package:fuodz/E-School/Controller/changePasswordCubit.dart';
import 'package:fuodz/E-School/ui/widgets/bottomsheetTopTitleAndCloseButton.dart';
import 'package:fuodz/E-School/ui/widgets/customRoundedButton.dart';
import 'package:fuodz/E-School/ui/widgets/customTextFieldContainer.dart';
import 'package:fuodz/E-School/ui/widgets/passwordHideShowButton.dart';
import 'package:fuodz/E-School/utils/labelKeys.dart';
import 'package:fuodz/E-School/utils/uiUtils.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class ChangePasswordBottomsheet extends StatefulWidget {
  const ChangePasswordBottomsheet({Key? key}) : super(key: key);

  @override
  State<ChangePasswordBottomsheet> createState() =>
      _ChangePasswordBottomsheetState();
}

class _ChangePasswordBottomsheetState extends State<ChangePasswordBottomsheet> {
  final TextEditingController _currentPasswordTextEditingController =
      TextEditingController();
  final TextEditingController _newPasswordTextEditingController =
      TextEditingController();
  final TextEditingController _confirmNewPasswordTextEditingController =
      TextEditingController();

  final ChangePasswordController _controller = Get.find();

  bool _hideCurrentPassword = true;

  bool _hideNewPassword = true;

  bool _hideConfirmNewPassword = true;

  @override
  void dispose() {
    _currentPasswordTextEditingController.dispose();
    _newPasswordTextEditingController.dispose();
    _confirmNewPasswordTextEditingController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return WillPopScope(
      onWillPop: () {
        if (_controller.isLoading.value) {
          return Future.value(false);
        }
        return Future.value(true);
      },
      child: Container(
        margin: MediaQuery.of(context).viewInsets,
        padding: EdgeInsets.symmetric(
          horizontal: MediaQuery.of(context).size.width * (0.075),
          vertical: MediaQuery.of(context).size.height * (0.04),
        ),
        decoration: BoxDecoration(
          color: Theme.of(context).scaffoldBackgroundColor,
          borderRadius: BorderRadius.only(
            topLeft: Radius.circular(UiUtils.bottomSheetTopRadius),
            topRight: Radius.circular(UiUtils.bottomSheetTopRadius),
          ),
        ),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              BottomsheetTopTitleAndCloseButton(
                onTapCloseButton: () {
                  if (_controller.isLoading.value) {
                    return;
                  }
                  Navigator.of(context).pop();
                },
                titleKey: changePasswordKey,
              ),
              SizedBox(
                height: MediaQuery.of(context).size.height * (0.025),
              ),
              CustomTextFieldContainer(
                suffixWidget: PasswordHideShowButton(
                  hidePassword: _hideCurrentPassword,
                  onTap: () {
                    setState(() {
                      _hideCurrentPassword = !_hideCurrentPassword;
                    });
                  },
                ),
                hideText: _hideCurrentPassword,
                hintTextKey: currentPasswordKey,
                textEditingController: _currentPasswordTextEditingController,
              ),
              CustomTextFieldContainer(
                suffixWidget: PasswordHideShowButton(
                  hidePassword: _hideNewPassword,
                  onTap: () {
                    setState(() {
                      _hideNewPassword = !_hideNewPassword;
                    });
                  },
                ),
                hideText: _hideNewPassword,
                hintTextKey: newPasswordKey,
                textEditingController: _newPasswordTextEditingController,
              ),
              CustomTextFieldContainer(
                suffixWidget: PasswordHideShowButton(
                  hidePassword: _hideConfirmNewPassword,
                  onTap: () {
                    setState(() {
                      _hideConfirmNewPassword = !_hideConfirmNewPassword;
                    });
                  },
                ),
                hideText: _hideConfirmNewPassword,
                hintTextKey: confirmNewPasswordKey,
                textEditingController: _confirmNewPasswordTextEditingController,
              ),
              Obx(
                () {
                  final isLoading = _controller.isLoading.value;
                  return CustomRoundedButton(
                    onTap: () async {
                      if (isLoading) {
                        return;
                      }
                      FocusScope.of(context).unfocus();
                      if (_currentPasswordTextEditingController.text
                              .trim()
                              .isEmpty ||
                          _newPasswordTextEditingController.text
                              .trim()
                              .isEmpty ||
                          _confirmNewPasswordTextEditingController.text
                              .trim()
                              .isEmpty) {
                        UiUtils.showCustomSnackBar(
                          context: context,
                          errorMessage: UiUtils.getTranslatedLabel(
                            context,
                            pleaseEnterAllFieldKey,
                          ),
                          backgroundColor: Theme.of(context).colorScheme.error,
                        );
                        return;
                      }

                      //new password and confirm password must be same
                      if (_newPasswordTextEditingController.text.trim() !=
                          _confirmNewPasswordTextEditingController.text
                              .trim()) {
                        UiUtils.showCustomSnackBar(
                          context: context,
                          errorMessage: UiUtils.getTranslatedLabel(
                            context,
                            newPasswordAndConfirmSameKey,
                          ),
                          backgroundColor: Theme.of(context).colorScheme.error,
                        );
                        return;
                      }

                      final error = await _controller.changePassword(
                        currentPassword:
                            _currentPasswordTextEditingController.text.trim(),
                        newPassword:
                            _newPasswordTextEditingController.text.trim(),
                        newConfirmedPassword:
                            _confirmNewPasswordTextEditingController.text
                                .trim(),
                      );
                      if (!context.mounted) return;
                      if (error == null) {
                        Navigator.of(context).pop({"error": false});
                      } else {
                        UiUtils.showCustomSnackBar(
                          context: context,
                          errorMessage: UiUtils.getErrorMessageFromErrorCode(
                            context,
                            error,
                          ),
                          backgroundColor: Theme.of(context).colorScheme.error,
                        );
                      }
                    },
                    height: 40,
                    textSize: 16.0,
                    widthPercentage: 0.45,
                    titleColor: Theme.of(context).scaffoldBackgroundColor,
                    backgroundColor: Theme.of(context).colorScheme.primary,
                    buttonTitle: UiUtils.getTranslatedLabel(
                      context,
                      isLoading ? submittingKey : submitKey,
                    ),
                    showBorder: false,
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}
