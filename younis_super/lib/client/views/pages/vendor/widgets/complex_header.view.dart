import 'package:flutter/material.dart';
import 'package:fuodz/client/view_models/base.view_model.dart';
import 'package:fuodz/constants/ui_data/custom_outline.dart';
import 'package:fuodz/constants/ui_data/rectangle_card.dart';
import 'package:fuodz/constants/ui_data/ui_color.dart';
import 'package:localize_and_translate/localize_and_translate.dart';
import 'package:velocity_x/velocity_x.dart';

class ComplexVendorHeader extends StatelessWidget {
  const ComplexVendorHeader({
    Key? key,
    required this.model,
    this.searchShowType,
    required this.onrefresh,
  }) : super(key: key);

  final MyBaseViewModel model;
  final int? searchShowType;
  final Function onrefresh;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(8.0),
      child: CustomOutline(
        child: HStack(
          [
            //location icon
            Icon(
              Icons.location_pin,
              size: 20,
            ).onInkTap(
              model.useUserLocation,
            ),

            //
            VStack(
              [
                //
                "Delivery Location".tr().text.make(),
                "${model.deliveryaddress != null ? model.deliveryaddress?.address : '---'}"
                    .text
                    .base
                    .maxLines(1)
                    .make(),
              ],
            )
                .onInkTap(() {
                  model.pickDeliveryAddress(
                    vendorCheckRequired: false,
                    onselected: onrefresh,
                  );
                })
                .px12()
                .expand(),

            //
            //
            Icon(
              Icons.search,
              color: PaintColor.iconColor2,
              size: 20,
            )
                .p8()
                .onInkTap(() {
                  model.openSearch(showType: searchShowType ?? 4);
                })
                .box
                // .// roundedSM
                .clip(Clip.antiAlias)
                .color(PaintColor.tranColor)
                .shadowXs
                .make(),
          ],
        ).p8().px16().py8(),
      ),
    );
  }
}
