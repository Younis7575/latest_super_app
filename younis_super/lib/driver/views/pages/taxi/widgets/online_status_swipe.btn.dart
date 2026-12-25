import 'package:flutter/material.dart';
import 'package:fuodz/constants/ui_data/ui_color.dart';
import 'package:fuodz/services/alert.service.dart';
import 'package:fuodz/driver/view_models/taxi/taxi.vm.dart';
import 'package:localize_and_translate/localize_and_translate.dart';
import 'package:swipe_button_widget/swipe_button_widget.dart';
import 'package:velocity_x/velocity_x.dart';

class OnlineStatusSwipeButton extends StatefulWidget {
  const OnlineStatusSwipeButton(this.vm, {Key? key}) : super(key: key);
  final TaxiViewModel vm;

  @override
  State<OnlineStatusSwipeButton> createState() =>
      _OnlineStatusSwipeButtonState();
}

class _OnlineStatusSwipeButtonState extends State<OnlineStatusSwipeButton> {
  //
  ObjectKey viewKey = new ObjectKey(DateTime.now());
  //
  @override
  Widget build(BuildContext context) {
    final driverIsOnline = widget.vm.appService.driverIsOnline;
    //
    return SwipeButtonWidget(
        key: viewKey,
        acceptPoitTransition: 0.7,
        margin: const EdgeInsets.all(0),
        padding: const EdgeInsets.all(0),
        boxShadow: [
          // BoxShadow(
          //   blurRadius:10,
          //   offset: Offset(6, 6),
          //   // spreadRadius: 10,
          //   color: Colors.red
          // )
        ],
        borderRadius: BorderRadius.circular(0),
        colorBeforeSwipe: driverIsOnline ? Colors.red : PaintColor.bgColor,
        colorAfterSwiped: driverIsOnline ? Colors.red : PaintColor.bgColor,
        height: 50,
        childBeforeSwipe: Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(0),
            color: driverIsOnline ? Colors.red : PaintColor.bgColor,
          ),
          width: 100,
          height: double.infinity,
          child: const Center(
            child: Icon(
              Icons.arrow_forward,
              color: Colors.white,
              size: 34,
            ),
          ),
        ),
        childAfterSwiped: Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(0),
            color: driverIsOnline ? Colors.red : PaintColor.selectedAppbarTextColor,
          ),
          width: 70,
          height: double.infinity,
          child: const Center(
            child: Icon(
              Icons.check,
              color: Colors.white,
            ),
          ),
        ),
        leftChildren: [
          Align(
            alignment: Alignment(0.9, 0),
            child: (driverIsOnline ? "Go offline" : "Go online")
                .tr()
                .text
                .extraBold
                .xl2
                .white
                .make(),
          )
        ],
        onHorizontalDragUpdate: (e) {},
        onHorizontalDragRight: (e) async {
          bool result = false;
          AlertService.showLoading();
          try {
            final newDriverState = !widget.vm.appService.driverIsOnline;
            //show loading
            await widget.vm.newTaxiBookingService
                .toggleVisibility(newDriverState);

            setState(() {
              viewKey = new ObjectKey(DateTime.now());
            });
            result = true;
          } catch (error) {
            widget.vm.toastError("$error");
          }
          AlertService.stopLoading();
          return result;
        },
        onHorizontalDragleft: (e) async {
          return false;
        }).h(widget.vm.isBusy ? 0 : 60);
  }
}
