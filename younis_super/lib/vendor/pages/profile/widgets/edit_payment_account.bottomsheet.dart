import 'package:fuodz/constants/ui_data/dark_forms.dart';
import 'package:flutter/material.dart';
import 'package:flutter_form_builder/flutter_form_builder.dart';
import 'package:fuodz/constants/app_colors.dart';
import 'package:fuodz/vendor/models/payment_account.dart';
import 'package:fuodz/services/custom_form_builder_validator.service.dart';
import 'package:fuodz/utils/ui_spacer.dart';
import 'package:fuodz/vendor/view_models/payment_accounts.vm.dart';
import 'package:fuodz/vendor/widgets/buttons/custom_button.dart';
import 'package:localize_and_translate/localize_and_translate.dart';
import 'package:velocity_x/velocity_x.dart';

class EditPaymentAccountBottomSheet extends StatefulWidget {
  EditPaymentAccountBottomSheet(
    this.vm, {
    required this.paymentAccount,
    Key? key,
  }) : super(key: key);

  final PaymentAccountsViewModel vm;
  final PaymentAccount paymentAccount;

  @override
  State<EditPaymentAccountBottomSheet> createState() =>
      _EditPaymentAccountBottomSheetState();
}

class _EditPaymentAccountBottomSheetState
    extends State<EditPaymentAccountBottomSheet> {
  GlobalKey<FormBuilderState> formBuilderKey = GlobalKey<FormBuilderState>();
  bool isLoading = false;

  @override
  Widget build(BuildContext context) {
    //
    return DarkForms(child: Material(
      color: Theme.of(context).cardColor,
      child: VStack(
        [
          //
          UiSpacer.formVerticalSpace(),
          "Edit Payment Account".tr().text.semiBold.xl2.make(),
          UiSpacer.formVerticalSpace(),
          UiSpacer.formVerticalSpace(),
          //
          FormBuilder(
            key: formBuilderKey,
            initialValue: {
              ...widget.paymentAccount.toJson(),
              "is_active": widget.paymentAccount.isActive,
            },
            child: VStack(
              [
                //
                FormBuilderTextField(
                  name: 'name',
                  decoration: InputDecoration(
                    labelText: 'Account Name'.tr(),
                    labelStyle: TextStyle(color: AppColor.shimmerBaseColor),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.zero
                    ),
                  ),
                  onChanged: (value) {},
                  validator: CustomFormBuilderValidator.required,
                  textInputAction: TextInputAction.next,
                ),
                UiSpacer.formVerticalSpace(),
                FormBuilderTextField(
                  name: 'number',
                  decoration: InputDecoration(
                    labelText: 'Account Number'.tr(),
                    labelStyle: TextStyle(color: AppColor.shimmerBaseColor),
                    border: OutlineInputBorder(
                        borderRadius: BorderRadius.zero
                    ),
                  ),
                  onChanged: (value) {},
                  validator: CustomFormBuilderValidator.required,
                  keyboardType: TextInputType.number,
                  textInputAction: TextInputAction.next,
                ),
                UiSpacer.formVerticalSpace(),
                FormBuilderTextField(
                  name: 'instructions',
                  minLines: 4,
                  maxLines: 5,
                  decoration: InputDecoration(
                    labelText: 'Instructions'.tr(),
                    labelStyle: TextStyle(color: AppColor.shimmerBaseColor),
                    border: OutlineInputBorder(
                        borderRadius: BorderRadius.zero
                    ),
                  ),
                  onChanged: (value) {},
                  textInputAction: TextInputAction.next,
                ),
                UiSpacer.formVerticalSpace(),
                FormBuilderCheckbox(
                  name: 'is_active',
                  title: "Active".tr().text.make(),
                  onChanged: (value) {},
                ),
                UiSpacer.formVerticalSpace(),
                CustomButton(
                  loading: isLoading,
                  title: "Save".tr(),
                  onPressed: () async {
                    setState(() {
                      isLoading = true;
                    });
                    //proces request
                    final result = await widget.vm.processPaymentAccountUpdate(
                      formBuilderKey,
                      widget.paymentAccount,
                    );
                    setState(() {
                      isLoading = false;
                    });

                    //
                    if (result) {
                      context.pop();
                    }
                  },
                ).wFull(context),
                UiSpacer.formVerticalSpace(),
              ],
            ),
          ),
        ],
      ).p20().scrollVertical().hThreeForth(context).pOnly(
            bottom: context.mq.viewInsets.bottom,
          ),
    ));
  }
}
