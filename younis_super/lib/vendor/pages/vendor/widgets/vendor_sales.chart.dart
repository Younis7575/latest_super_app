import 'package:fuodz/constants/ui_data/cut_card.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:fuodz/constants/ui_data/custom_laywer_card.dart';
import 'package:fuodz/constants/ui_data/home_card.dart';
import 'package:fuodz/constants/ui_data/ui_color.dart';
import 'package:fuodz/vendor/view_models/vendor_details.view_model.dart';
import 'package:velocity_x/velocity_x.dart';
import 'package:localize_and_translate/localize_and_translate.dart';

class VendorSalesChart extends StatelessWidget {
  const VendorSalesChart({
    required this.vm,
    Key? key,
  }) : super(key: key);

  final VendorDetailsViewModel vm;

  @override
  Widget build(BuildContext context) {
    return CutCard(
      painter: CustomLawyerCard(), 
      child: VStack(
        [
          //
          "Orders Report".tr().text.color(PaintColor.textColor).xl2.semiBold.make(),
          "Weekly sales report".tr().text.color(PaintColor.textColor).xl.medium.make(),
          //
          HStack(
            [
              "${vm.weekFirstDay}".text.color(PaintColor.textColor).make(),
              "  -  ".text.color(PaintColor.textColor).make(),
              "${vm.weekLastDay}".text.color(PaintColor.textColor).make(),
            ],
          ),
          //
          BarChart(
            vm.mainBarData(),
          ).h(context.percentHeight * 20).pOnly(top: Vx.dp20),
        ],
      )
          .py20()
          .px16()
          .box 
          .make(),
    );
  }
}
