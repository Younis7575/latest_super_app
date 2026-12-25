import 'package:flutter/material.dart';
import 'package:fuodz/constants/app_colors.dart';
import 'package:fuodz/vendor/models/vendor.dart';
import 'package:map_launcher/map_launcher.dart';
import 'package:velocity_x/velocity_x.dart';

class RouteButton extends StatelessWidget {
  const RouteButton(this.vendor, {Key? key}) : super(key: key);

  final Vendor vendor;
  @override
  Widget build(BuildContext context) {
    return Icon(
      Icons.navigation,
      size: 24,
      color: Colors.white,
    ).p8().box.color(AppColor.primaryColor).roundedSM.make().onInkTap(
      () async {
        //
        if (await MapLauncher.isMapAvailable(MapType.google) ?? false) {
          await MapLauncher.showDirections(
            mapType: MapType.google,
            destination: Coords(
              double.parse(vendor.latitude ?? "0"),
              double.parse(vendor.longitude ?? "0"),
            ),
            destinationTitle: vendor.name,
          );
        }
      },
    );
  }
}
