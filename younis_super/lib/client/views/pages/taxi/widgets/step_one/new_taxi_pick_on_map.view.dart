import 'package:flutter/material.dart';
import 'package:fuodz/constants/ui_data/ui_color.dart';
import 'package:fuodz/constants/app_colors.dart';
import 'package:fuodz/utils/utils.dart';
import 'package:fuodz/client/view_models/taxi_new_order_location_entry.vm.dart';
import 'package:localize_and_translate/localize_and_translate.dart';
import 'package:velocity_x/velocity_x.dart';

class NewTaxiPickOnMapButton extends StatelessWidget {
  const NewTaxiPickOnMapButton({
    Key? key,
    required this.taxiNewOrderViewModel,
  }) : super(key: key);

  final NewTaxiOrderLocationEntryViewModel taxiNewOrderViewModel;

  @override
  Widget build(BuildContext context) {
    return Visibility(
      visible: taxiNewOrderViewModel.showChooseOnMap,
      child: HStack(
        [
          Icon(
            Icons.map,
            color: AppColor.primaryColor,
          ),
          "Choose a place on the map"
              .tr()
              .text
              .lg
              .medium
              .color(PaintColor.textColor)
              .make()
              .px16()
              .expand(),
          Icon(
            Utils.isArabic ? Icons.chevron_left : Icons.chevron_right,
            color: Colors.grey.shade300,
          )
        ],
      )
          .safeArea(top: false)
          .p12()
          .box
          .color(PaintColor.appBarColor)
          .shadowSm
          .make()
          .onInkTap(taxiNewOrderViewModel.handleChooseOnMap),
    );
  }
}
