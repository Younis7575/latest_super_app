import 'package:fuodz/client/models/address.dart';
import 'package:fuodz/client/models/coordinates.dart';
import 'package:fuodz/client/models/address.dart';
import 'package:fuodz/client/models/coordinates.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_vector_icons/flutter_vector_icons.dart';
import 'package:fuodz/fitness/extensions/colors.dart';
import 'package:fuodz/fitness/extensions/extension_util/context_extensions.dart';
import 'package:fuodz/fitness/extensions/extension_util/int_extensions.dart';
import 'package:fuodz/fitness/extensions/extension_util/string_extensions.dart';
import 'package:fuodz/fitness/extensions/extension_util/widget_extensions.dart';
import 'package:fuodz/fitness/extensions/loader_widget.dart';
import 'package:fuodz/fitness/extensions/system_utils.dart';
import 'package:fuodz/fitness/extensions/text_styles.dart';
import 'package:fuodz/fitness/network/rest_api.dart';
import 'package:fuodz/fitness/screens/payment_screen.dart';
import 'package:fuodz/fitness/utils/app_colors.dart';
import 'package:fuodz/fitness/extensions/animatedList/animated_list_view.dart';
import 'package:fuodz/fitness/extensions/app_button.dart';
import 'package:fuodz/fitness/extensions/constants.dart';
import 'package:fuodz/fitness/extensions/decorations.dart';
import 'package:fuodz/fitness/extensions/widgets.dart';
import 'package:fuodz/fitness/main.dart';
import 'package:fuodz/fitness/models/subscription_response.dart';
import 'package:fuodz/fitness/utils/app_common.dart';
import 'package:fuodz/fitness/utils/app_images.dart';


import 'package:fuodz/client/models/address.dart';
import 'package:fuodz/client/models/coordinates.dart';
import 'package:fuodz/client/models/address.dart';
import 'package:fuodz/client/models/coordinates.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_vector_icons/flutter_vector_icons.dart';
import 'package:get/get.dart';
import 'package:fuodz/fitness/extensions/colors.dart';
import 'package:fuodz/fitness/extensions/extension_util/context_extensions.dart';
import 'package:fuodz/fitness/extensions/extension_util/int_extensions.dart';
import 'package:fuodz/fitness/extensions/extension_util/string_extensions.dart';
import 'package:fuodz/fitness/extensions/extension_util/widget_extensions.dart';
import 'package:fuodz/fitness/extensions/loader_widget.dart';
import 'package:fuodz/fitness/extensions/system_utils.dart';
import 'package:fuodz/fitness/extensions/text_styles.dart';
import 'package:fuodz/fitness/network/rest_api.dart';
import 'package:fuodz/fitness/screens/payment_screen.dart';
import 'package:fuodz/fitness/utils/app_colors.dart';
import 'package:fuodz/fitness/extensions/animatedList/animated_list_view.dart';
import 'package:fuodz/fitness/extensions/app_button.dart';
import 'package:fuodz/fitness/extensions/constants.dart';
import 'package:fuodz/fitness/extensions/decorations.dart';
import 'package:fuodz/fitness/extensions/widgets.dart';
import 'package:fuodz/fitness/main.dart';
import 'package:fuodz/fitness/models/subscription_response.dart';
import 'package:fuodz/fitness/utils/app_images.dart';

// GetX Controller
class SubscribeController extends GetxController {
  final ScrollController scrollController = ScrollController();

  var mSubscriptionListNew = <SubscriptionModel>[].obs;
  var page = 1.obs;
  var numPage = 0.obs;
  var isLastPage = false.obs;
  var selectedIndex = (-1).obs;
  var isLoading = false.obs;

  void init() {
    getPackageData();
    Get.lazyPut(() => SubscribeController());
  }

  Future<void> getPackageData() async {
    isLoading.value = true;
    try {
      final value = await getSubscription();
      isLoading.value = false;
      numPage.value = value.pagination!.totalPages!;
      isLastPage.value = false;
      if (page.value == 1) {
        mSubscriptionListNew.clear();
      }
      mSubscriptionListNew.addAll(value.data!);
    } catch (e) {
      isLastPage.value = true;
      isLoading.value = false;
    }
  }

  void loadMore() {
    if (!isLoading.value && page.value < numPage.value) {
      page.value++;
      getPackageData();
    }
  }
}

// Subscribe Screen
class SubscribeScreen extends StatelessWidget {
  const SubscribeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final SubscribeController controller = Get.put(SubscribeController());
    ScrollController scrollController = ScrollController()
      ..addListener(() {
        // if (controller.pixels == scrollController.position.maxScrollExtent) {
        //   controller.loadMore();
        // }
      });

    return AnnotatedRegion(
      value: SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        // statusBarIconBrightness: appStore.isDarkMode ? Brightness.light : Brightness.dark,
        // systemNavigationBarIconBrightness: appStore.isDarkMode ? Brightness.light : Brightness.dark,
      ),
      child: Scaffold(
        backgroundColor: context.scaffoldBackgroundColor,
        body: SingleChildScrollView(
          controller: scrollController,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Stack(
                alignment: Alignment.topLeft,
                children: [
                  Image.asset(Subscribe_Bg, fit: BoxFit.fill, ),
                  overlayContainer(),
                  Positioned(
                    left: 16,
                    bottom: 0,
                    right: 16,
                    child: Text(
                       "PackageTitle",
                      style: boldTextStyle(size: 26, color: primaryColor, height: 1.3),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      softWrap: true,
                    ),
                  ),
                  IconButton(
                    onPressed: () {
                      finish(context);
                    },
                    icon: Icon(Octicons.chevron_left, color: whiteColor, size: 28),
                  ).paddingTop(context.statusBarHeight + 8),
                ],
              ),
              4.height,
              Text( "PackageTitle1", style: secondaryTextStyle()).paddingSymmetric(horizontal: 16, vertical: 8),
              16.height,
              Obx(() => Loader().center().visible(controller.isLoading.value)),
              Obx(() {
                if (!controller.isLoading.value) {
                  return controller.mSubscriptionListNew.isNotEmpty
                      ? Column(
                    children: [
                      AnimatedListView(
                        itemCount: controller.mSubscriptionListNew.length,
                        padding: EdgeInsets.symmetric(horizontal: 16),
                        shrinkWrap: true,
                        physics: NeverScrollableScrollPhysics(),
                        itemBuilder: (context, index) {
                          return GestureDetector(
                            onTap: () {
                              controller.selectedIndex.value = controller.selectedIndex.value == index ? -1 : index;
                            },
                            child: Container(
                              margin: EdgeInsets.only(bottom: 16),
                              padding: EdgeInsets.symmetric(horizontal: 16) ,
                              decoration: boxDecorationWithRoundedCorners(
                                borderRadius: radius(12),
                                border: Border.all(color: controller.selectedIndex.value == index ? primaryColor : context.dividerColor),
                              ),
                              child: Column(
                                children: [
                                  Row(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                    children: [
                                      Row(
                                        children: [
                                          Image.asset(
                                            controller.selectedIndex.value == index ? ic_radio_fill : ic_radio,
                                            height: 20,
                                            width: 20,
                                            color: primaryColor,
                                          ),
                                          8.width,
                                          Text(
                                            controller.mSubscriptionListNew[index].name.validate(),
                                            style: boldTextStyle(size: 18),
                                          ),
                                        ],
                                      ),
                                      Row(
                                        children: [
                                          PriceWidget(
                                            price: controller.mSubscriptionListNew[index].price!.toStringAsFixed(2).validate(),
                                            color: primaryColor,
                                            textStyle: boldTextStyle(color: primaryColor, size: 20),
                                          ),
                                          2.width,
                                          Text(
                                            controller.mSubscriptionListNew[index].durationUnit.toString() == "monthly"
                                                ? "/ ${controller.mSubscriptionListNew[index].duration.toString().validate()} ${ "Month"}"
                                                : "/ ${controller.mSubscriptionListNew[index].duration.toString().validate()} ${ "Year".capitalizeFirstLetter()}",
                                            style: primaryTextStyle(),
                                          ),
                                        ],
                                      ),
                                    ],
                                  ),
                                  10.height,
                                  htmlWidget(context, controller.mSubscriptionListNew[index].description.validate(), textPrimaryColorGlobal, secondaryTextStyle()),
                                  8.height,
                                ],
                              ).paddingOnly(left: 16, right: 16, bottom: 8, top: 16),
                            ),
                          );
                        },
                      ),
                      AppButton(
                        text:  "Subscribe",
                        // width: context.width(),
                        color: primaryColor,
                        onTap: () {
                          if (controller.selectedIndex.value == -1) {
                            toast( "SelectPlanToContinue");
                          } else {
                            PaymentScreen(mSubscriptionModel: controller.mSubscriptionListNew[controller.selectedIndex.value]).launch(context);
                          }
                        },
                      ).paddingSymmetric(horizontal: 16, vertical: 16),
                    ],
                  )
                      : Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Image.asset(no_data_found,  ),
                      16.height,
                      Text( "NotificationEmpty", style: boldTextStyle()),
                    ],
                  ).center();
                } else {
                  return Container();
                }
              }),
            ],
          ),
        ),
      ),
    );
  }

  Widget overlayContainer() {
    return Container(
      // height: context.height() / 2.4,
      // width: context.width(),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            Colors.transparent,
            // appStore.isDarkMode ? Colors.black.withOpacity(0.3) : Colors.transparent,
            // appStore.isDarkMode ? Colors.black.withOpacity(0.3) : Colors.white.withOpacity(0.3),
            // appStore.isDarkMode ? context.scaffoldBackgroundColor : Colors.white,
          ],
        ),
      ),
    );
  }
}
