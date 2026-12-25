import 'package:fuodz/constants/ui_data/cut_card.dart';
import 'package:flutter/material.dart'; 
import 'package:fuodz/constants/app_strings.dart';
import 'package:fuodz/client/extensions/dynamic.dart';
import 'package:fuodz/client/extensions/string.dart';
import 'package:fuodz/client/models/service.dart';
import 'package:fuodz/constants/ui_data/square_card.dart'; 
import 'package:fuodz/utils/ui_spacer.dart';
import 'package:fuodz/utils/utils.dart';
import 'package:fuodz/widgets/cards/vendor_info.view.dart';
import 'package:fuodz/widgets/custom_image.view.dart';
import 'package:fuodz/widgets/states/alternative.view.dart';
import 'package:localize_and_translate/localize_and_translate.dart';
import 'package:velocity_x/velocity_x.dart';

class ServiceGridViewItem extends StatelessWidget {
  const ServiceGridViewItem({
    required this.service,
    required this.onPressed,
    Key? key,
  }) : super(key: key);

  final Function(Service) onPressed;
  final Service service;

  //
  @override
  Widget build(BuildContext context) {
    return CutCard(
      painter: SquareCard(),
      child: VStack(
        [
          Stack(
            children: [
              AlternativeView(
                ismain: (service.photos != null && service.photos!.isNotEmpty),
                main: CustomImage(
                  imageUrl:
                      (service.photos != null && service.photos!.isNotEmpty)
                          ? service.photos!.first
                          : "",
                  width: double.infinity,
                  height: 160,
                ),
                alt: Container(
                  color: Vx.randomOpaqueColor.withAlpha(50),
                  width: double.infinity,
                  height: 60,
                  child: "${service.name}"
                      .text
                      .color(Vx.randomOpaqueColor.withOpacity(0.1))
                      .center
                      .make()
                      .centered()
                      .p12(),
                ),
              ).pOnly(bottom: 10),

              //price
              Positioned(
                bottom: 0,
                right: !Utils.isArabic ? 20 : null,
                left: Utils.isArabic ? 20 : null,
                child: ((service.hasOptions ? "From".tr() : "") +
                        " " +
                        "${AppStrings.currencySymbol} ${service.sellPrice}"
                            .currencyFormat() +
                        " ${service.durationText}")
                    .text
                    .sm
                    .color(Colors.white)
                    .make()
                    .px8()
                    .py2()
                    .box
                    // .roundedLg
                    .border(
                      width: 1.6,
                      color: Colors.white54,
                    )
                    .color(Colors.black87)
                    .make(),
              ),

              //discount
              Visibility(
                visible: service.showDiscount,
                child: "%s Off"
                    .tr()
                    .fill(["${service.discountPercentage}%"])
                    .text
                    .sm
                    .white
                    .semiBold
                    .make()
                    .p2()
                    .px4()
                    .box
                    .red500
                    // .withRounded(value: 7)
                    .make(),
              ),
            ],
          ),

          //
          VStack(
            [
              "${service.name}".text.sm.semiBold.maxLines(2).ellipsis.make(),
              UiSpacer.divider(thickness: 0.50, height: 0.3).py8().px4(),
              //provider info
              VendorInfoView(service.vendor),
              UiSpacer.vSpace(10),
            ],
          ).px12().py4(),
        ],
      )
          .wFull(context)
          .box
          .makeCentered()
          .onInkTap(
            () => this.onPressed(this.service),
          ),
    );
  }
}
