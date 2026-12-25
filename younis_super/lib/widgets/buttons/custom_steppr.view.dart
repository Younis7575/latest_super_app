import 'package:flutter/material.dart';
import 'package:fuodz/constants/ui_data/custom_outline.dart';
import 'package:fuodz/constants/ui_data/ui_buttons.dart';
import 'package:velocity_x/velocity_x.dart';

class CustomStepper extends StatefulWidget {
  CustomStepper({
    Key? key,
    this.defaultValue,
    this.max,
    required this.onChange,
  }) : super(key: key);

  final int? defaultValue;
  final int? max;
  final Function(int) onChange;
  @override
  _CustomStepperState createState() => _CustomStepperState();
}

class _CustomStepperState extends State<CustomStepper> {
  int qty = 0;

  @override
  void initState() {
    super.initState();

    //
    setState(() {
      qty = widget.defaultValue ?? 0;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 25),
      child: HStack(
        [
          
          Icon(
            Icons.remove,
            size: 16,
          ).p4().onInkTap(() {
            if (qty > 0) {
              setState(() {
                qty -= 1;
              });
              //
              widget.onChange(qty);
            }
          }),
          //
          "$qty".text.make().p4().px8().box
              .make(),
          //
          Icon(
            Icons.add,
            size: 16,
          ).p4().onInkTap(() {
            if (widget.max != null && widget.max! > qty) {
              setState(() {
                qty += 1;
              });
              //
              widget.onChange(qty);
            }
          }),
        ],
      ).box 
          .make(),
    );
  }
}
