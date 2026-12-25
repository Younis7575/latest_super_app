import 'package:flutter/material.dart';
import 'package:fuodz/constants/ui_data/ui_color.dart'; 
import 'package:fuodz/vendor/models/order.dart';
import 'package:fuodz/utils/ui_spacer.dart';
import 'package:fuodz/widgets/busy_indicator.dart';
import 'package:fuodz/vendor/widgets/buttons/custom_button.dart';
import 'package:localize_and_translate/localize_and_translate.dart';
import 'package:velocity_x/velocity_x.dart';

class OrderActions extends StatelessWidget {
  const OrderActions({
    this.canChatCustomer,
    this.busy = false,
    required this.order,
    this.onEditPressed,
    this.onCancelledPressed,
    this.onAssignPressed,
    required this.onAcceptPressed,
    Key? key,
  }) : super(key: key);

  final bool? canChatCustomer;
  final bool busy;
  final Order order;
  final Function? onEditPressed;
  final Function? onCancelledPressed;
  final Function? onAcceptPressed;
  final Function? onAssignPressed;

  @override
  Widget build(BuildContext context) {
    return (!["failed", "cancelled", "delivered"].contains(order.status))
        ? SafeArea(
            child: busy
                ? BusyIndicator().centered().wh(Vx.dp40, Vx.dp40)
                : (order.status == "pending")
                    ? HStack(
                        [
                          CustomButton(
                            color: Colors.red,
                            title: "Reject".tr(),
                            onPressed: onCancelledPressed,
                          ).expand(),
                          UiSpacer.hSpace(),
                          CustomButton(
                            color: Colors.green,
                            title: "Accept".tr(),
                            onPressed: onAcceptPressed,
                          ).expand(),
                        ],
                      ).h(Vx.dp48) // else the buttons cover the whole order
                    : VStack(
                        [
                          HStack(
                            [
                              //edit order
                              Expanded(
                                child: order.canEditStatus
                                    ? CustomButton(
                                        title: "Edit".tr(),
                                        icon: Icons.edit,
                                        onPressed: onEditPressed,
                                      )
                                    : UiSpacer.emptySpace(),
                              ),
                              UiSpacer.horizontalSpace(),
                              //cancel order
                              Expanded(
                                child: order.canCancel
                                    ? CustomButton(
                                        color: Colors.red,
                                        title: "Cancel".tr(),
                                        icon: Icons.close,
                                        onPressed: onCancelledPressed,
                                      )
                                    : UiSpacer.emptySpace(),
                              ),
                            ],
                          ),
        
                          //
                          order.canAssignDriver
                              ? UiSpacer.verticalSpace()
                              : UiSpacer.emptySpace(),
                          //assign driver
                          order.canAssignDriver
                              ? CustomButton(
                                  title: "Assign Order".tr(),
                                  icon: Icons.delivery_dining,
                                  onPressed: onAssignPressed,
                                )
                              : UiSpacer.emptySpace(),
                        ],
                      ),
          )
            .box
            .p20
            .outerShadow2Xl 
            .color(PaintColor.bgColor)
            .make()
            .wFull(context)
        : UiSpacer.emptySpace();
  }
}
