import 'package:fuodz/constants/ui_data/cut_card.dart';
import 'package:flutter/material.dart';
import 'package:fuodz/constants/app_colors.dart';
import 'package:fuodz/constants/app_images.dart';
import 'package:fuodz/constants/ui_data/custom_outline.dart';
import 'package:fuodz/constants/ui_data/rectangle_card.dart';
import 'package:fuodz/utils/ui_spacer.dart';
import 'package:fuodz/vendor/view_models/order_details.vm.dart';
import 'package:fuodz/vendor/widgets/buttons/custom_button.dart';
import 'package:fuodz/vendor/widgets/list_items/parcel_order_stop.list_view.dart';
import 'package:velocity_x/velocity_x.dart';
import 'package:localize_and_translate/localize_and_translate.dart';

class OrderAddressView extends StatelessWidget {
  const OrderAddressView(this.vm, {Key? key}) : super(key: key);
  final OrderDetailsViewModel vm;
  @override
  Widget build(BuildContext context) {
    return CutCard(
                  painter: RectangleCard(), 
      child: Padding(
        padding: const EdgeInsets.all(30),
        child: VStack(
          [
            //show package delivery addresses
            vm.order.isPackageDelivery
                ? VStack(
                    [
                      //pickup location routing
                      ParcelOrderStopListView(
                        "Pickup Location".tr(),
                        vm.order.orderStops!.first,
                        canCall: vm.order.canChatCustomer,
                        routeToLocation: vm.routeToLocation,
                      ),
        
                      //stops
                      ...(vm.order.orderStops!.sublist(1).mapIndexed((stop, index) {
                        return ParcelOrderStopListView(
                          "Stop".tr() + " ${index + 1}",
                          stop,
                          canCall: vm.order.canChatCustomer,
                          routeToLocation: vm.routeToLocation,
                        );
                      }).toList()),
                    ],
                  )
                : UiSpacer.emptySpace(),
        
            //regular delivery address
            Visibility(
              visible: !vm.order.isPackageDelivery,
              child: VStack(
                [
                  "Delivery details".tr().text.xl.semiBold.make(),
                  //vendor address
                  HStack(
                    [
                      //
                      Image.asset(
                        AppImages.pickupLocation,
                        // width: 15,
                        // height: 15,
                      ),
                      UiSpacer.horizontalSpace(space: 5),
                      //
                      VStack(
                        [
                          vm.order.vendor?.address != null
                              ? "${vm.order.vendor?.address}".text.make()
                              : UiSpacer.emptySpace(),
                        ],
                      ),
                    ],
                    crossAlignment: CrossAxisAlignment.start,
                  ).py12(),
                  //delivery address
                  HStack(
                    [
                      //
                      Image.asset(
                        AppImages.dropoffLocation,
                        width: 15,
                        height: 15,
                      ),
                      UiSpacer.horizontalSpace(space: 5),
                      //
                      VStack(
                        [
                          vm.order.deliveryAddress != null
                              ? "${vm.order.deliveryAddress?.address}".text.make()
                              : UiSpacer.emptySpace(),
                          vm.order.deliveryAddress != null
                              ? "${vm.order.deliveryAddress?.name}"
                                  .text
                                  .color(Vx.gray400)
                                  .sm
                                  .light
                                  .make()
                              : UiSpacer.emptySpace(),
                        ],
                      ).expand(),
                    ],
                    crossAlignment: CrossAxisAlignment.start,
                  ),
                  //delivery address route
                  if (!vm.order.canChatCustomer && vm.order.deliveryAddress != null)
                    CustomButton(
                      icon: Icons.navigation,
                      iconSize: 12,
                      iconColor: Colors.white,
                      color: AppColor.primaryColor,
                      shapeRadius: Vx.dp20,
                      onPressed: () =>
                          vm.routeToLocation(vm.order.deliveryAddress!),
                    ).wh(Vx.dp56, Vx.dp24).p12(),
                ],
              ),
            ),
            (!vm.order.isPackageDelivery && vm.order.deliveryAddress == null)
                ? "Customer Order Pickup"
                    .tr()
                    .text
                    .xl
                    .semiBold
                    .make()
                    .pOnly(bottom: Vx.dp20)
                : UiSpacer.emptySpace(),
          ],
        ),
      ),
    );
  }
}
