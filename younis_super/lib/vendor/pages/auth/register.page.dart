import 'package:basic_utils/basic_utils.dart';
import 'package:flag/flag.dart';
import 'package:flutter/material.dart';
import 'package:flutter_form_builder/flutter_form_builder.dart';
import 'package:flutter_typeahead/flutter_typeahead.dart';
import 'package:fuodz/constants/ui_data/custom_super_formfield.dart'; 
import 'package:fuodz/constants/ui_data/ui_color.dart';
import 'package:fuodz/constants/vendor_api.dart';
import 'package:fuodz/constants/app_colors.dart';
import 'package:fuodz/client/models/address.dart';
import 'package:fuodz/services/custom_form_builder_validator.service.dart';
import 'package:fuodz/utils/ui_spacer.dart';
import 'package:fuodz/vendor/view_models/register.view_model.dart';
import 'package:fuodz/vendor/widgets/base.page.dart';
import 'package:fuodz/vendor/widgets/buttons/custom_button.dart';
import 'package:fuodz/vendor/widgets/states/custom_loading.state.dart';

import 'package:stacked/stacked.dart';
import 'package:velocity_x/velocity_x.dart';
import 'package:localize_and_translate/localize_and_translate.dart';

class VendorRegisterPage extends StatefulWidget {
  VendorRegisterPage({Key? key}) : super(key: key);

  @override
  State<VendorRegisterPage> createState() => _VendorRegisterPageState();
}

class _VendorRegisterPageState extends State<VendorRegisterPage> {
  @override
  Widget build(BuildContext context) {
    //
    final inputDec = InputDecoration(
      border: OutlineInputBorder(),
    );

    //
    return ViewModelBuilder<RegisterViewModel>.reactive(
      viewModelBuilder: () => RegisterViewModel(context),
      onViewModelReady: (vm) => vm.initialise(),
      builder: (context, vm, child) {
        return BasePage(
          isLoading: vm.isBusy,
          body: FormBuilder(
            key: vm.formBuilderKey,
            child: VStack(
              [
                VStack(
                  [
                    VStack(
                      [
                        //
                        "Business Information".tr().text.xl.semiBold.make(),
                        UiSpacer.vSpace(30),
                        //
                        CustomPaint(
                          painter: CustomSuperForm(),
                          child: Padding(
                            padding: const EdgeInsets.only(left: 15),
                            child: FormBuilderTextField(
                              name: "vendor_name",
                              validator: CustomFormBuilderValidator.required,
                              decoration: inputDec.copyWith(
                                border: InputBorder.none,
                                labelText: "Name".tr(),
                                labelStyle: TextStyle(
                                    color: Theme.of(context)
                                        .textTheme
                                        .bodyLarge!
                                        .color),
                              ),
                            ),
                          ),
                        ),

                        //
                        20.heightBox,
                        //address
                        CustomPaint(
                          painter: CustomSuperForm(),
                          child: Padding(
                            padding: const EdgeInsets.only(left: 15),
                            child: TypeAheadField<Address>(
                              hideOnLoading: false,
                              hideSuggestionsOnKeyboardHide: false,
                              minCharsForSuggestions: 3,
                              debounceDuration: const Duration(seconds: 1),
                              textFieldConfiguration: TextFieldConfiguration(
                                autofocus: false,
                                controller: vm.addressTEC,
                                decoration: InputDecoration(
                                  border: InputBorder.none,
                                  hintText: "Address".tr(),
                                  labelText: "Address".tr(),
                                  labelStyle:
                                      TextStyle(color: PaintColor.textColor),
                                ),
                              ),
                              suggestionsCallback: (pattern) async {
                                return await vm.searchAddress(pattern);
                              },
                              itemBuilder: (context, Address? suggestion) {
                                if (suggestion == null) {
                                  return Divider();
                                }
                                //
                                return VStack(
                                  [
                                    "${suggestion.addressLine ?? ''}"
                                        .text
                                        .semiBold
                                        .lg
                                        .color(PaintColor.textColor)
                                        .make()
                                        .px(12),
                                    Divider(),
                                  ],
                                ).color(PaintColor.bgColor);
                              },
                              onSuggestionSelected: vm.onAddressSelected,
                            ),
                          ),
                        ),
                        20.heightBox,
                        //
                        CustomPaint(
                          painter: CustomSuperForm(),
                          child: Padding(
                            padding: const EdgeInsets.only(left: 15),
                            child: CustomLoadingStateView(
                              loading: vm.busy(vm.vendorTypes),
                              child: FormBuilderDropdown(
                                name: 'vendor_type_id',
                                decoration: inputDec.copyWith(
                                  border: InputBorder.none,
                                  labelText: "Vendor Type".tr(),
                                  labelStyle: TextStyle(
                                      color: Theme.of(context)
                                          .textTheme
                                          .bodyLarge!
                                          .color),
                                  hintText: 'Select Vendor Type'.tr(),
                                  hintStyle:
                                      TextStyle(color: PaintColor.textColor),
                                ),
                                initialValue: vm.selectedVendorTypeId,
                                onChanged: vm.changeSelectedVendorType,
                                validator: CustomFormBuilderValidator.required,
                                style: TextStyle(
                                    color: PaintColor.textColor), // Text color
                                dropdownColor: PaintColor.bgColor,
                                items: vm.vendorTypes
                                    .map(
                                      (vendorType) => DropdownMenuItem(
                                        value: vendorType.id,
                                        child: '${vendorType.name}'.text.make(),
                                      ),
                                    )
                                    .toList(),
                              ),
                            ).py20(),
                          ),
                        ),
                        20.heightBox,
                        CustomPaint(
                          painter: CustomSuperForm(),
                          child: Padding(
                            padding: const EdgeInsets.only(left: 15),
                            child: FormBuilderTextField(
                              name: "vendor_email",
                              keyboardType: TextInputType.emailAddress,
                              validator: (value) =>
                                  CustomFormBuilderValidator.compose(
                                [
                                  CustomFormBuilderValidator.required(value),
                                  CustomFormBuilderValidator.email(value),
                                ],
                              ),
                              decoration: inputDec.copyWith(
                                labelText: "Email".tr(),
                                border: InputBorder.none,
                                labelStyle: TextStyle(
                                    color: Theme.of(context)
                                        .textTheme
                                        .bodyLarge!
                                        .color),
                              ),
                            ),
                          ),
                        ),
                        20.heightBox,
                        CustomPaint(
                          painter: CustomSuperForm(),
                          child: Padding(
                            padding: const EdgeInsets.only(left: 15),
                            child: FormBuilderTextField(
                              name: "vendor_phone",
                              keyboardType: TextInputType.phone,
                              validator: CustomFormBuilderValidator.required,
                              decoration: inputDec.copyWith(
                                labelText: "Phone".tr(),
                                border: InputBorder.none,
                                labelStyle: TextStyle(
                                    color: Theme.of(context)
                                        .textTheme
                                        .bodyLarge!
                                        .color),
                                prefixIcon: HStack(
                                  [
                                    //icon/flag
                                    Flag.fromString(
                                      vm.selectedVendorCountry?.countryCode ??
                                          "us",
                                      width: 20,
                                      height: 20,
                                    ),
                                    UiSpacer.horizontalSpace(space: 5),
                                    //text
                                    ("+" +
                                            (vm.selectedVendorCountry
                                                    ?.phoneCode ??
                                                "1"))
                                        .text
                                        .make(),
                                  ],
                                ).px8().onInkTap(
                                    () => vm.showCountryDialPicker(true)),
                              ),
                            ).py20(),
                          ),
                        ),
                        20.heightBox,
                        UiSpacer.divider().py12(),
                        "Personal Information"
                            .tr()
                            .text
                            .underline
                            .xl
                            .semiBold
                            .make(),
                        UiSpacer.vSpace(30),

                        CustomPaint(
                          painter: CustomSuperForm(),
                          child: Padding(
                            padding: const EdgeInsets.only(left: 15),
                            child: FormBuilderTextField(
                              name: "name",
                              validator: CustomFormBuilderValidator.required,
                              decoration: inputDec.copyWith(
                                labelText: "Name".tr(),
                                border: InputBorder.none,
                                labelStyle: TextStyle(
                                    color: Theme.of(context)
                                        .textTheme
                                        .bodyLarge!
                                        .color),
                              ),
                            ),
                          ),
                        ),
                        20.heightBox,
                        CustomPaint(
                          painter: CustomSuperForm(),
                          child: Padding(
                            padding: const EdgeInsets.only(left: 15),
                            child: FormBuilderTextField(
                              name: "email",
                              keyboardType: TextInputType.emailAddress,
                              validator: ((value) {
                                if (value!.isEmpty ||
                                    !EmailUtils.isEmail(value)) {
                                  return 'Invalid email address'.tr();
                                }
                                return null;
                              }),
                              decoration: inputDec.copyWith(
                                labelText: "Email".tr(),
                                border: InputBorder.none,
                                labelStyle: TextStyle(
                                    color: Theme.of(context)
                                        .textTheme
                                        .bodyLarge!
                                        .color),
                              ),
                            ).py20(),
                          ),
                        ),
                        20.heightBox,
                        CustomPaint(
                          painter: CustomSuperForm(),
                          child: Padding(
                            padding: const EdgeInsets.only(left: 15),
                            child: FormBuilderTextField(
                              name: "phone",
                              keyboardType: TextInputType.phone,
                              validator: CustomFormBuilderValidator.required,
                              decoration: inputDec.copyWith(
                                labelText: "Phone".tr(),
                                border: InputBorder.none,
                                labelStyle: TextStyle(
                                    color: Theme.of(context)
                                        .textTheme
                                        .bodyLarge!
                                        .color),
                                prefixIcon: HStack(
                                  [
                                    //icon/flag
                                    Flag.fromString(
                                      vm.selectedCountry?.countryCode ?? "us",
                                      width: 20,
                                      height: 20,
                                    ),
                                    UiSpacer.horizontalSpace(space: 5),
                                    //text
                                    ("+" +
                                            (vm.selectedCountry?.phoneCode ??
                                                "1"))
                                        .text
                                        .make(),
                                  ],
                                ).px8().onInkTap(vm.showCountryDialPicker),
                              ),
                            ),
                          ),
                        ),
                        20.heightBox,
                        CustomPaint(
                          painter: CustomSuperForm(),
                          child: Padding(
                            padding: const EdgeInsets.only(left: 15),
                            child: FormBuilderTextField(
                              name: "password",
                              obscureText: vm.hidePassword,
                              validator: CustomFormBuilderValidator.required,
                              decoration: inputDec.copyWith(
                                labelText: "Password".tr(),
                                border: InputBorder.none,
                                labelStyle: TextStyle(
                                    color: Theme.of(context)
                                        .textTheme
                                        .bodyLarge!
                                        .color),
                                suffixIcon: Icon(
                                  vm.hidePassword
                                      ? Icons.visibility
                                      : Icons.visibility_off,
                                ).onInkTap(() {
                                  vm.hidePassword = !vm.hidePassword;
                                  vm.notifyListeners();
                                }),
                              ),
                            ).py20(),
                          ),
                        ),

                        FormBuilderCheckbox(
                          name: "agreed",
                          title: "I agree with"
                              .tr()
                              .richText
                              .semiBold
                              .color(AppColor.shimmerBaseColor)
                              .withTextSpanChildren(
                            [
                              " ".textSpan.make(),
                              "terms and conditions"
                                  .tr()
                                  .textSpan
                                  .underline
                                  .semiBold
                                  .tap(() {
                                    vm.openWebpageLink(VendorApi.terms);
                                  })
                                  .color(AppColor.shimmerBaseColor)
                                  .make(),
                            ],
                          ).make(),
                          validator: (value) =>
                              CustomFormBuilderValidator.required(
                            value,
                            errorTitle:
                                "Please confirm you have accepted our terms and conditions"
                                    .tr(),
                          ),
                        ),
                        20.heightBox,
                        //
                        CustomButton(
                          title: "Sign Up".tr(),
                          loading: vm.isBusy,
                          onPressed: vm.processLogin,
                        ).centered().py20(),
                      ],
                    ).p20(),
                  ],
                )
                    .wFull(context)
                    .scrollVertical()
                    .box
                    .make()
                    .pOnly(
                      bottom: context.mq.viewInsets.bottom,
                    )
                    .expand(),
              ],
            ),
          ),
        );
      },
    );
  }
}
