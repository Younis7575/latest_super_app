import 'package:fuodz/constants/ui_data/cut_card.dart';
import 'package:flutter/material.dart';
import 'package:fuodz/constants/app_strings.dart';
import 'package:fuodz/constants/ui_data/rectangle_card.dart';
import 'package:fuodz/services/validator.service.dart';
import 'package:fuodz/utils/ui_spacer.dart';
import 'package:fuodz/client/view_models/new_parcel.vm.dart';
import 'package:fuodz/client/views/pages/parcel/widgets/parcel_form_input.dart';
import 'package:fuodz/widgets/buttons/custom_button.dart';
import 'package:localize_and_translate/localize_and_translate.dart';
import 'package:supercharged/supercharged.dart';
import 'package:velocity_x/velocity_x.dart';

class ParcelDeliveryStopsView extends StatelessWidget {
  const ParcelDeliveryStopsView(this.vm, {Key? key}) : super(key: key);

  final NewParcelViewModel vm;
  @override
  Widget build(BuildContext context) {
    return CutCard(
      painter: RectangleCard(),
      child: VStack(
        [
          //
          //from
          ParcelFormInput(
            centered: true,
            iconData: Icons.directions_car,
            iconColor: Colors.green[700],
            labelText: "FROM".tr(),
            hintText: "Pickup Location".tr(),
            tec: vm.fromTEC,
            onInputTap: vm.handlePickupStop,
            formValidator: (value) => FormValidator.validateCustom(
              value,
              name: "Pickup Location".tr(),
            ),
            // formValidator: (value) => FormValidator.validateDeliveryAddress(
            //   value,
            //   errorTitle: "Pickup Location".tr(),
            //   deliveryaddress: vm.pickupLocation,
            //   vendor: vm.selectedVendor,
            // ),
          ),
          UiSpacer.formVerticalSpace(),
          ...(getStopsInputs(context)),
          //
          Padding(
            padding: EdgeInsets.only(left: 30,right: 10),
            child: CustomButton(
              title: "Add Stop".tr(),
              onPressed: !(AppStrings.maxParcelStops > (vm.toTECs.length - 1))
                  ? null
                  : vm.addNewStop,
            ).py12(),
          ),
        ],
      )
          .p12()
          .box
          // .roundedSM

          .make()
          .pOnly(bottom: Vx.dp20),
    );
  }

  ///
  List<Widget> getStopsInputs(BuildContext context) {
    List<Widget> stopsInput = [];

    //
    vm.toTECs.forEachIndexed((index, tec) {
      final lastStop = index == (vm.toTECs.length - 1);
      //
      final stopInput = ParcelFormInput(
        centered: true,
        icon: Icon(
          lastStop ? Icons.location_city : Icons.location_city,
          size: 20,
          color:
              lastStop ? Colors.red[700] : context.textTheme.bodyLarge!.color,
        ),
        hintText: "Where to ...".tr(),
        tec: tec,
        onInputTap: () => vm.handleOtherStop(index),
        formValidator: (value) => FormValidator.validateCustom(
          value,
          name: "Stop Location".tr(),
        ),
        // formValidator: (value) => FormValidator.validateDeliveryAddress(
        //   value,
        //   errorTitle: "Stop Location".tr(),
        //   deliveryaddress: vm.pickupLocation,
        //   vendor: vm.selectedVendor,
        // ),
        suffix: vm.toTECs.length <= 1
            ? null
            : Icon(
                Icons.close,
                color: context.textTheme.bodyLarge!.color,
                size: 18,
              )
                .onInkTap(
                  () => vm.removeStop(index),
                )
                .centered()
                .px4(),
      ).pOnly(bottom: Vx.dp10);

      //
      stopsInput.add(stopInput);
    });

    //
    return stopsInput;
  }
}
