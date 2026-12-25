import 'package:flutter/material.dart';
import 'package:fuodz/client/view_models/base.view_model.dart';
import 'package:fuodz/constants/ui_data/ui_bg.dart';
import 'package:fuodz/widgets/cards/custom.visibility.dart';
import 'package:localize_and_translate/localize_and_translate.dart';
import 'package:velocity_x/velocity_x.dart';

class VendorHeader extends StatefulWidget {
  const VendorHeader({
    Key? key,
    required this.model,
    this.showSearch = true,
    required this.onrefresh,
  }) : super(key: key);

  final MyBaseViewModel model;
  final bool showSearch;
  final Function onrefresh;

  @override
  _VendorHeaderState createState() => _VendorHeaderState();
}

class _VendorHeaderState extends State<VendorHeader> {
  @override
  void initState() {
    super.initState();
    //
    if (widget.model.deliveryaddress == null) {
      widget.model.fetchCurrentLocation();
    }
  }

  @override
  Widget build(BuildContext context) {
    return  
       HStack(
        [
          //
          HStack(
            [
              //location icon
              Icon(
                Icons.location_pin,
                size: 24,
              ).onInkTap(
                widget.model.useUserLocation,
              ),
      
              //
              VStack(
                [
                  //
                  HStack(
                    [
                      //
                      "Delivery Location".tr().text.sm.semiBold.make(),
                      //
                      Icon(
                        Icons.arrow_drop_down_outlined,
                      ).px4(),
                    ],
                  ),
                  "${widget.model.deliveryaddress?.address}"
                      .text
                      .maxLines(1)
                      .ellipsis
                      .base
                      .make(),
                ],
              )
                  .onInkTap(() {
                    widget.model.pickDeliveryAddress(
                      vendorCheckRequired: false,
                      onselected: widget.onrefresh,
                    );
                  })
                  .px12()
                  .expand(),
            ],
          ).expand(),
      
          //
          CustomVisibilty(
            visible: widget.showSearch,
            child: Icon(
              Icons.search,
              size: 20,
            )
                .p8()
                .onInkTap(() {
                  widget.model.openSearch();
                })
                .box
                // .// roundedSM
                .clip(Clip.antiAlias) 
                .outerShadowSm
                .make(),
          ),
        ],
      )
          .p12()
          .box  
          .make()
          .pOnly(bottom: Vx.dp20);
    
  }
}
