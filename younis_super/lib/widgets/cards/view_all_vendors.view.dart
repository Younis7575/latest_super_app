import 'package:flutter/material.dart';
import 'package:fuodz/constants/app_colors.dart';
import 'package:fuodz/constants/app_routes.dart';
import 'package:fuodz/constants/app_strings.dart';
import 'package:fuodz/client/models/search.dart';
import 'package:fuodz/client/models/vendor_type.dart';
import 'package:fuodz/constants/ui_data/custom_super_btn.dart';
import 'package:fuodz/constants/ui_data/ui_color.dart'; 
import 'package:fuodz/utils/ui_spacer.dart';
import 'package:fuodz/widgets/cards/custom.visibility.dart';
import 'package:localize_and_translate/localize_and_translate.dart';
import 'package:velocity_x/velocity_x.dart';

class ViewAllVendorsView extends StatelessWidget {
  const ViewAllVendorsView({
    Key? key,
    required this.vendorType,
  }) : super(key: key);
  final VendorType vendorType;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(20),
      child: Container(
                   decoration: BoxDecoration(
        image: DecorationImage(
          image: AssetImage("assets/icon/pngbutton.png"),  
          fit: BoxFit.cover,  
        ),
      ),
        child: VStack(
          [
            CustomVisibilty(
              visible: !AppStrings.enableSingleVendor,
              child: HStack(
                [
                  UiSpacer.horizontalSpace(),
                  "View all vendors".tr().text.white.center.sm.make().expand(),
                  Icon(
                    Icons.arrow_right,
                    color: Colors.white,
                  )
                ],
              )
                  .p8().color(PaintColor.tranColor)
                  .onInkTap(() {
                    //open search with vendor type
                    Navigator.pushNamed(
                      context,
                      AppRoutes.search,
                      arguments: Search(
                        vendorType: vendorType,
                        showType: vendorType.isService ? 5 : 4,
                      ),
                    );
                  })
                  .box 
                  .make()
                  .p12(),
            ),
            CustomVisibilty(
              visible: AppStrings.enableSingleVendor,
              child: HStack(
                [
                  UiSpacer.horizontalSpace(),
                  (!vendorType.isService
                          ? "View all products".tr()
                          : "View all services".tr())
                      .text
                      .white
                      .center
                      .sm
                      .make()
                      .expand(),
                  Icon(
                    Icons.arrow_right,
                    color: Colors.white,
                  )
                ],
              )
                  .p8()
                  .onInkTap(() {
                    //open search with vendor type
                    Navigator.pushNamed(
                      context,
                      AppRoutes.search,
                      arguments: Search(
                        vendorType: vendorType,
                        showType: vendorType.isService ? 3 : 2,
                      ),
                    );
                  })
                  .box 
                  .make()
                  .p12(),
            )
          ],
        ),
      ),
    );
  }
}
