import 'package:fuodz/client/models/address.dart';
import 'package:fuodz/client/models/coordinates.dart';
import 'package:fuodz/client/models/address.dart';
import 'package:fuodz/client/models/coordinates.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_vector_icons/flutter_vector_icons.dart';
import 'package:fuodz/fitness/extensions/widgets.dart';
import 'package:fuodz/fitness/main.dart';
import 'package:fuodz/fitness/screens/web_view_screen.dart';
import 'package:fuodz/fitness/extensions/extension_util/context_extensions.dart';
import 'package:fuodz/fitness/extensions/extension_util/int_extensions.dart';
import 'package:fuodz/fitness/extensions/extension_util/string_extensions.dart';
import 'package:fuodz/fitness/extensions/extension_util/widget_extensions.dart';
import 'package:fuodz/fitness/models/product_response.dart';
import 'package:fuodz/fitness/extensions/app_button.dart';
import 'package:fuodz/fitness/extensions/decorations.dart';
import 'package:fuodz/fitness/extensions/system_utils.dart';
import 'package:fuodz/fitness/extensions/text_styles.dart';
import 'package:fuodz/fitness/utils/app_colors.dart';
import 'package:fuodz/fitness/utils/app_common.dart';
import 'package:fuodz/fitness/utils/app_config.dart';



import 'package:fuodz/client/models/address.dart';
import 'package:fuodz/client/models/coordinates.dart';
import 'package:fuodz/client/models/address.dart';
import 'package:fuodz/client/models/coordinates.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_vector_icons/flutter_vector_icons.dart';
import 'package:fuodz/fitness/extensions/widgets.dart';
import 'package:fuodz/fitness/main.dart';
import 'package:fuodz/fitness/screens/web_view_screen.dart';
import 'package:fuodz/fitness/extensions/extension_util/context_extensions.dart';
import 'package:fuodz/fitness/extensions/extension_util/int_extensions.dart';
import 'package:fuodz/fitness/extensions/extension_util/string_extensions.dart';
import 'package:fuodz/fitness/extensions/extension_util/widget_extensions.dart';
import 'package:fuodz/fitness/models/product_response.dart';
import 'package:fuodz/fitness/extensions/app_button.dart';
import 'package:fuodz/fitness/extensions/decorations.dart';
import 'package:fuodz/fitness/extensions/system_utils.dart';
import 'package:fuodz/fitness/extensions/text_styles.dart';
import 'package:fuodz/fitness/utils/app_colors.dart';
import 'package:fuodz/fitness/utils/app_common.dart';
import 'package:fuodz/fitness/utils/app_config.dart';
import 'package:get/get.dart';




import 'package:fuodz/client/models/address.dart';
import 'package:fuodz/client/models/coordinates.dart';
import 'package:fuodz/client/models/address.dart';
import 'package:fuodz/client/models/coordinates.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_vector_icons/flutter_vector_icons.dart';
import 'package:fuodz/fitness/extensions/widgets.dart';
import 'package:fuodz/fitness/main.dart';
import 'package:fuodz/fitness/screens/web_view_screen.dart';
import 'package:fuodz/fitness/extensions/extension_util/context_extensions.dart';
import 'package:fuodz/fitness/extensions/extension_util/int_extensions.dart';
import 'package:fuodz/fitness/extensions/extension_util/string_extensions.dart';
import 'package:fuodz/fitness/extensions/extension_util/widget_extensions.dart';
import 'package:fuodz/fitness/models/product_response.dart';
import 'package:fuodz/fitness/extensions/app_button.dart';
import 'package:fuodz/fitness/extensions/decorations.dart';
import 'package:fuodz/fitness/extensions/system_utils.dart';
import 'package:fuodz/fitness/extensions/text_styles.dart';
import 'package:fuodz/fitness/utils/app_colors.dart';
import 'package:fuodz/fitness/utils/app_common.dart';
import 'package:fuodz/fitness/utils/app_config.dart';
import 'package:get/get.dart';

class ProductDetailController extends GetxController {
  final ProductModel? productModel;

  ProductDetailController(this.productModel);

  void goBack() {
    Get.back();
  }

  void openWebView() {
    if (productModel != null) {
      Get.to(() => WebViewScreen(mInitialUrl: productModel!.affiliateLink.toString()));
    }
  }
}

class ProductDetailScreen extends StatelessWidget {
  static String tag = '/productDetailScreen';

  final ProductModel? productModel;

  ProductDetailScreen({this.productModel}) {
    Get.put(ProductDetailController(productModel));
  }

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<ProductDetailController>();

    return AnnotatedRegion(
      value: SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
      ),
      child: Scaffold(
        bottomNavigationBar: AppButton(
          text:  "BuyNow",
          // width: context.width(),
          color: primaryColor,
          onTap: controller.openWebView,
        ).paddingSymmetric(horizontal: 16, vertical: 12),
        body: Stack(
          fit: StackFit.expand,
          clipBehavior: Clip.none,
          children: [
            Positioned(
              top: 0,
              child: Stack(
                children: [
                  cachedImage(
                    controller.productModel!.productImage.validate(),
                    // width: context.width(),
                    // height: context.height() * 0.38,
                    fit: BoxFit.fill,
                  ),
                  Positioned(
                    top: context.statusBarHeight,
                    child: IconButton(
                      onPressed: controller.goBack,
                      icon: Icon(
                       Octicons.chevron_left,
                        color: primaryColor,
                        size: 28,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            DraggableScrollableSheet(
              initialChildSize: 0.65,
              minChildSize: 0.65,
              maxChildSize: 0.9,
              builder: (context, scrollController) => Container(
                // width: context.width(),
                decoration: boxDecorationWithRoundedCorners(
                  borderRadius: radiusOnly(topLeft: 20.0, topRight: 20.0),
                  backgroundColor: context.scaffoldBackgroundColor,
                ),
                child: SingleChildScrollView(
                  controller: scrollController,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      16.height,
                      Text(controller.productModel!.title.validate(), style: boldTextStyle(size: 18)).paddingSymmetric(horizontal: 16),
                      8.height,
                      PriceWidget(
                        price: controller.productModel!.price.validate().toString(),
                        color: primaryColor,
                        textStyle: boldTextStyle(color: primaryColor, size: 20),
                      ).paddingSymmetric(horizontal: 16),
                      8.height,
                      Divider(indent: 16, endIndent: 16),
                      8.height,
                      // Ensure you are passing the correct parameters for htmlWidget
                      Container(
                        child: htmlWidget(
                          context,
                          controller.productModel!.description.toString(),
                          primaryTextStyle().color ?? Colors.black, // Assuming you need a TextStyle for the text content
                          primaryTextStyle(), // Replace with the required color parameter as per your htmlWidget definition
                        ),
                      ).paddingSymmetric(horizontal: 16),
                      80.height,
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
