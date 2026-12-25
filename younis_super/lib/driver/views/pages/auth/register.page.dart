import 'package:flag/flag.dart';
import 'package:flutter/material.dart';
import 'package:flutter_form_builder/flutter_form_builder.dart';
import 'package:fuodz/constants/driver_api.dart';
import 'package:fuodz/constants/app_colors.dart';
import 'package:fuodz/constants/app_page_settings.dart';
import 'package:fuodz/constants/ui_data/custom_super_formfield.dart';
import 'package:fuodz/driver/models/vehicle.dart';
import 'package:fuodz/services/custom_form_builder_validator.service.dart';
import 'package:fuodz/utils/ui_spacer.dart';
import 'package:fuodz/driver/view_models/register.view_model.dart';
import 'package:fuodz/driver/widgets/base.page.dart';
import 'package:fuodz/driver/widgets/buttons/custom_button.dart';
import 'package:fuodz/driver/widgets/cards/custom.visibility.dart';
import 'package:fuodz/driver/widgets/cards/document_selection.view.dart';
import 'package:fuodz/driver/widgets/custom_type_ahead_field.input.dart';
import 'package:fuodz/driver/widgets/states/custom_loading.state.dart';

import 'package:stacked/stacked.dart';
import 'package:velocity_x/velocity_x.dart';
import 'package:localize_and_translate/localize_and_translate.dart';

class DriverRegisterPage extends StatelessWidget {
  DriverRegisterPage({Key? key}) : super(key: key);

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
                        CustomPaint(
                          painter: CustomSuperForm(),
                          child: Padding(
                            padding: EdgeInsets.only(left: 10),
                            child: FormBuilderTextField(
                              name: "name",
                              validator: CustomFormBuilderValidator.required,
                              decoration: inputDec.copyWith(
                                labelText: "Name".tr(),
                                labelStyle: TextStyle(
                                    color: Theme.of(context)
                                        .textTheme
                                        .bodyLarge!
                                        .color),
                                border: InputBorder.none,
                              ),
                            ),
                          ),
                        ),
                        10.heightBox,
                        CustomPaint(
                          painter: CustomSuperForm(),
                          child: Padding(
                            padding: EdgeInsets.only(left: 10),
                            child: FormBuilderTextField(
                              name: "email",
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
                                labelStyle: TextStyle(
                                    color: Theme.of(context)
                                        .textTheme
                                        .bodyLarge!
                                        .color),
                                border: InputBorder.none,
                              ),
                            )
                            // .py20(),
                          ),
                        ),
                        10.heightBox,
                        CustomPaint(
                          painter: CustomSuperForm(),
                          child: Padding(
                            padding: EdgeInsets.only(left: 10),
                            child: FormBuilderTextField(
                              name: "phone",
                              keyboardType: TextInputType.phone,
                              validator: CustomFormBuilderValidator.required,
                              decoration: inputDec.copyWith(
                                labelText: "Phone".tr(),
                                labelStyle: TextStyle(
                                    color: Theme.of(context)
                                        .textTheme
                                        .bodyLarge!
                                        .color),
                                border: InputBorder.none,
                                prefixIcon: HStack(
                                  [
                                    //icon/flag
                                    Flag.fromString(
                                      vm.selectedCountry.countryCode,
                                      width: 20,
                                      height: 20,
                                    ),
                                    UiSpacer.horizontalSpace(space: 5),
                                    //text
                                    ("+" + vm.selectedCountry.phoneCode)
                                        .text
                                        .make(),
                                  ],
                                ).px8().onInkTap(vm.showCountryDialPicker),
                              ),
                            ),
                          ),
                        ),
                        10.heightBox,
                        CustomPaint(
                          painter: CustomSuperForm(),
                          child: Padding(
                            padding: EdgeInsets.only(left: 10),
                            child: FormBuilderTextField(
                              name: "password",
                              obscureText: vm.hidePassword,
                              validator: CustomFormBuilderValidator.required,
                              decoration: inputDec.copyWith(
                                labelText: "Password".tr(),
                                labelStyle: TextStyle(
                                    color: Theme.of(context)
                                        .textTheme
                                        .bodyLarge!
                                        .color),
                                border: InputBorder.none,
                                suffixIcon: Icon(
                                  vm.hidePassword
                                      ? Icons.visibility
                                      : Icons.visibility_off,
                                ).onInkTap(() {
                                  vm.hidePassword = !vm.hidePassword;
                                  vm.notifyListeners();
                                }),
                              ),
                            )
                            // .py20(),
                          ),
                        ),
                        10.heightBox,
                        CustomPaint(
                          painter: CustomSuperForm(),
                          child: Padding(
                            padding: EdgeInsets.only(left: 10),
                            child: FormBuilderTextField(
                              name: "referal_code",
                              decoration: inputDec.copyWith(
                                labelText: "Referral Code".tr(),
                                labelStyle: TextStyle(
                                    color: Theme.of(context)
                                        .textTheme
                                        .bodyLarge!
                                        .color),
                                border: InputBorder.none,
                              ),
                            ),
                          ),
                        ),
                        10.heightBox,
                        UiSpacer.divider().py20(),
                        //
                        // DropdownButtonFormField(items: items, onChanged: onChanged)
                        DropdownButtonFormField(
                          // name: 'driver_type',
                          dropdownColor: Theme.of(context).primaryColor,
                          decoration: inputDec.copyWith(
                            labelText: "Driver Type".tr(),
                            hintText: 'Select Driver Type'.tr(),
                            labelStyle: TextStyle(
                                color: Theme.of(context)
                                    .textTheme
                                    .bodyLarge!
                                    .color
                                    ),
                            border: InputBorder.none,
                          ),
                          validator: CustomFormBuilderValidator.required,
                          items: vm.types
                              .map(
                                (type) => DropdownMenuItem(
                                  value: type.toLowerCase(),
                                  child: '${type}'
                                      .tr()
                                      .text
                                      .color(Theme.of(context)
                                          .textTheme
                                          .bodyLarge!
                                          .color)
                                      .make(),
                                ),
                              )
                              .toList(),
                          onChanged: vm.onSelectedDriverType,
                        ),

                        //vehicle details
                        CustomVisibilty(
                          visible: vm.selectedDriverType == "taxi",
                          child: VStack(
                            [
                              UiSpacer.divider().py8(),
                              "Vehicle Details"
                                  .tr()
                                  .text
                                  .semiBold
                                  .xl
                                  .make()
                                  .py12(),
                              UiSpacer.vSpace(10),
                              CustomLoadingStateView(
                                loading: vm.busy(vm.carMakes),
                                child: CustomTypeAheadField<CarMake>(
                                  textEditingController: vm.carMakeTEC,
                                  title: "Car Make".tr(),
                                  items: vm.carMakes,
                                  itemBuilder: (context, suggestion) {
                                    return ListTile(
                                      title: Text(
                                        "${suggestion.name}",
                                        style: TextStyle(
                                            color: Theme.of(context)
                                                .textTheme
                                                .bodyLarge!
                                                .color),
                                      ),
                                    );
                                  },
                                  suggestionsCallback: (value) async {
                                    return vm.carMakes
                                        .where(
                                          (e) => e.name
                                              .toLowerCase()
                                              .contains(value.toLowerCase()),
                                        )
                                        .toList();
                                  },
                                  onSuggestionSelected: vm.onCarMakeSelected,
                                ),
                              ),
                              CustomLoadingStateView(
                                loading: vm.busy(vm.carModels),
                                child: CustomTypeAheadField<CarModel>(
                                  textEditingController: vm.carModelTEC,
                                  title: "Car Model".tr(),
                                  items: vm.carModels,
                                  itemBuilder: (context, suggestion) {
                                    return ListTile(
                                      title: Text(
                                        "${suggestion.name}",
                                        style: TextStyle(
                                            color: Theme.of(context)
                                                .textTheme
                                                .bodyLarge!
                                                .color),
                                      ),
                                    );
                                  },
                                  suggestionsCallback: (value) async {
                                    return vm.carModels
                                        .where(
                                          (e) => e.name
                                              .toLowerCase()
                                              .contains(value.toLowerCase()),
                                        )
                                        .toList();
                                  },
                                  onSuggestionSelected: vm.onCarModelSelected,
                                ).py20(),
                              ),

                              //
                              CustomLoadingStateView(
                                loading: vm.busy(vm.vehicleTypes),
                                child: DropdownButtonFormField( dropdownColor: const Color(0xFF212122),
                                  // name: 'vehicle_type_id',
                                  decoration: inputDec.copyWith(
                                    labelText: "Vehicle Type".tr(),
                                    hintText: 'Select Vehicle Type'.tr(),
                                    hintStyle: TextStyle(
                                        color: Theme.of(context)
                                            .textTheme
                                            .bodyLarge!
                                            .color),
                                    labelStyle: TextStyle(
                                        color: Theme.of(context)
                                            .textTheme
                                            .bodyLarge!
                                            .color),
                                    border: InputBorder.none,
                                  ),
                                  validator:
                                      CustomFormBuilderValidator.required,
                                  items: vm.vehicleTypes
                                      .map(
                                        (type) => DropdownMenuItem(
                                          value: type.id,
                                          child: '${type.name}'
                                              .text
                                              .color(Theme.of(context)
                                                  .textTheme
                                                  .bodyLarge!
                                                  .color)
                                              .make(),
                                        ),
                                      )
                                      .toList(),
                                  onChanged: vm.onSelectedVehicleType,
                                ),
                              ),
                              10.heightBox,
                              //
                              CustomPaint(
                                painter: CustomSuperForm(),
                                child: Padding(
                                  padding: EdgeInsets.only(left: 10),
                                  child: FormBuilderTextField(
                                    name: "reg_no",
                                    validator:
                                        CustomFormBuilderValidator.required,
                                    decoration: inputDec.copyWith(
                                      labelText: "Registration Number".tr(),
                                      labelStyle: TextStyle(
                                          color: Theme.of(context)
                                              .textTheme
                                              .bodyLarge!
                                              .color),
                                      border: InputBorder.none,
                                    ),
                                  )
                                  // .py20(),
                                ),
                              ),
                              10.heightBox,
                              CustomPaint(
                                painter: CustomSuperForm(),
                                child: Padding(
                                  padding: EdgeInsets.only(left: 10),
                                  child: FormBuilderTextField(
                                    name: "color",
                                    validator:
                                        CustomFormBuilderValidator.required,
                                    decoration: inputDec.copyWith(
                                      labelText: "Color".tr(),
                                      labelStyle: TextStyle(
                                          color: Theme.of(context)
                                              .textTheme
                                              .bodyLarge!
                                              .color),
                                      border: InputBorder.none,
                                    ),
                                  ),
                                ),
                              ),
                              10.heightBox,
                              UiSpacer.divider(),
                            ],
                          ),
                        ),
                        10.heightBox,
                        //business documents
                        DocumentSelectionView(
                          title: "Documents".tr(),
                          instruction:
                              AppPageSettings.driverDocumentInstructions,
                          max: AppPageSettings.maxDriverDocumentCount,
                          onSelected: vm.onDocumentsSelected,
                        ).py(12),

                        UiSpacer.divider(),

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
                                  .color(AppColor.shimmerBaseColor)
                                  .semiBold
                                  .tap(() {
                                    vm.openWebpageLink(DriverApi.terms);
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
                        10.heightBox,
                        //
                        CustomButton(
                          title: "Sign Up".tr(),
                          loading: vm.isBusy,
                          onPressed: vm.processRegister,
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
