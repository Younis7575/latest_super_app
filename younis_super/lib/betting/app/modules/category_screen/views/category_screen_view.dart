import 'package:flutter/material.dart';
import 'package:fuodz/betting/app/components/custom_loading_overlay.dart';
import 'package:fuodz/betting/app/components/my_widgets_animator.dart';
import 'package:fuodz/betting/app/modules/category_details_screen/bindings/catedetails_binding.dart';
import 'package:fuodz/betting/app/modules/category_details_screen/views/category_details_view.dart';
import 'package:fuodz/constants/app_colors.dart';
import 'package:fuodz/constants/ui_data/custom_outline.dart';
import 'package:fuodz/constants/ui_data/ui_color.dart';
import 'package:get/get.dart';
import '../../dashboard_screen/controllers/dashboard_screen_controller.dart';
import '../../home/controllers/home_controller.dart';
import '../controllers/category_screen_controller.dart';

class CategoryScreenView extends GetView<CategoryScreenController> {
  const CategoryScreenView({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return GetBuilder<DashboardScreenController>(builder: (logic) {
      final homeLogic = Get.find<HomeController>();
      return MyWidgetsAnimator(
          apiCallStatus: logic.apiCallStatus,
          loadingWidget: () {
            return Scaffold(
              body: Center(child: getLoadingIndicator(msg: 'Loading Data')),
            );
          },
          errorWidget: () {
            return Scaffold(
              body: Center(child: getLoadingIndicator(msg: 'Please Try Again')),
            );
          },
          successWidget: () {
      return SafeArea(
        child: Scaffold(
           backgroundColor: PaintColor.bgColor,
          body: SingleChildScrollView(
            child: Column(
              children: [
                Container(
                  width: Get.width,
                  padding: const EdgeInsets.all(20.0),
                  decoration: BoxDecoration(
                    color:  PaintColor.appBarColor,
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      InkWell(
                        onTap: () => homeLogic.currentIndex(0),
                        child: Icon(Icons.arrow_back,
                            color: AppColor.shimmerBaseColor),
                      ),
                      Text(
                        'Sports',
                        style: TextStyle(
                          color: Theme.of(context).textTheme.bodyMedium!.color,
                        ),
                      ),
                      Icon(Icons.search, color: AppColor.shimmerBaseColor),
                    ],
                  ),
                ),
                const SizedBox(
                  height: 10.0,
                ),
                ListView.builder(
                    physics: const NeverScrollableScrollPhysics(),
                    shrinkWrap: true,
                    itemCount: logic.data.category?.length ?? 0,
                    itemBuilder: (_, index) {
                      return Padding(
                        padding: const EdgeInsets.only(
                            left: 20, right: 14, bottom: 10, top: 10),
                        child: CustomOutline(
                          child: ListTile(
                            onTap: () {
                              Get.to(() => CategoryDetailsScreenView(),
                                  binding: CategoryDetailsScreenBinding(),
                                  arguments: [
                                    logic.data.category?[index].slug ?? ''
                                  ]);
                            },
                            title: Text(
                              logic.data.category?[index].name ?? '',
                              style: TextStyle(
                                color: Theme.of(context)
                                    .textTheme
                                    .bodyMedium!
                                    .color,
                              ),
                            ),
                            trailing: Icon(
                              Icons.arrow_forward_ios,
                              size: 14.0,
                              // color: AppColor.primaryColor
                              color: Theme.of(context).brightness ==
                                      Brightness.dark
                                  ? AppColor.shimmerBaseColor
                                  : AppColor.primaryColor,
                            ),
                          ),
                        ),
                      );
                    })
              ],
            ),
          ),
        ),
      );
      // });
    });
  });
}
}