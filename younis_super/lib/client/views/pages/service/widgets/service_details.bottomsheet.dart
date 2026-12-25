import 'package:dartx/dartx.dart';
import 'package:flutter/material.dart';
import 'package:fuodz/constants/app_colors.dart';
import 'package:fuodz/constants/app_text_styles.dart';
import 'package:fuodz/client/view_models/service_details.vm.dart';
import 'package:fuodz/constants/ui_data/ui_color.dart';
import 'package:fuodz/widgets/buttons/custom_button.dart';
import 'package:fuodz/widgets/buttons/qty_stepper.dart';
import 'package:localize_and_translate/localize_and_translate.dart';
import 'package:velocity_x/velocity_x.dart';

class ServiceDetailsBottomSheet extends StatelessWidget {
  const ServiceDetailsBottomSheet(this.vm, {Key? key}) : super(key: key);
  final ServiceDetailsViewModel vm;
  @override
  Widget build(BuildContext context) {
    // No Stack here: as the bottom bar of a page it took the whole screen.
    return VStack(
        [
          //hour selection
          Visibility(
            visible: !vm.service.isFixed,
            child: HStack(
              [
                //
                "${vm.service.duration.capitalize()}"
                    .tr()
                    .text
                    .medium
                    .xl
                    .make()
                    .expand(),
                QtyStepper(
                  defaultValue: 1,
                  min: 1,
                  max: 24,
                  actionButtonColor: AppColor.primaryColor,
                  disableInput: true,
                  onChange: (value) {
                    vm.service.selectedQty = value;
                    vm.notifyListeners();
                  },
                ),
              ],
            ),
          ),
      
          Visibility(
            visible: !vm.service.isFixed,
            child: 8.heightBox,
          ),
      
          //
          CustomButton(
            title: "Continue".tr(),
            titleStyle: AppTextStyle.h4TitleTextStyle(
              color: Colors.white,
            ),
            onPressed: vm.bookService,
          ).h(45),
        ],
      )
          .px(12)
          .py(8)
          .safeArea(top: false)
          .box
          .color(PaintColor.appBarColor)
          .make();
  }
}
