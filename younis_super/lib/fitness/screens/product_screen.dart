import 'package:fuodz/client/models/address.dart';
import 'package:fuodz/client/models/coordinates.dart';
import 'package:fuodz/client/models/address.dart';
import 'package:fuodz/client/models/coordinates.dart';
import 'package:flutter/material.dart';
import 'package:flutter_vector_icons/flutter_vector_icons.dart';
import 'package:fuodz/constants/ui_data/ui_color.dart';
import 'package:fuodz/constants/ui_data/custom_super_formfield.dart';
import 'package:fuodz/fitness/extensions/widgets.dart';
import 'package:fuodz/fitness/fitness_controller/ProductController.dart';
import 'package:fuodz/fitness/screens/no_data_screen.dart';
import 'package:fuodz/fitness/screens/view_all_product_screen.dart';
import 'package:fuodz/fitness/extensions/extension_util/widget_extensions.dart';
import 'package:fuodz/fitness/extensions/text_styles.dart';
import 'package:fuodz/fitness/components/product_category_component.dart';
import 'package:fuodz/fitness/components/product_component.dart';
import 'package:fuodz/fitness/extensions/animatedList/animated_wrap.dart';
import 'package:fuodz/fitness/extensions/app_text_field.dart';
import 'package:fuodz/fitness/extensions/decorations.dart';
import 'package:fuodz/fitness/extensions/horizontal_list.dart';  
import 'package:fuodz/fitness/utils/app_colors.dart';
import 'package:fuodz/fitness/utils/app_common.dart';
import 'package:fuodz/fitness/utils/app_images.dart';
import 'view_product_category_screen.dart';
import 'package:get/get.dart';

class ProductScreen extends StatelessWidget {
  static String tag = '/ProductScreen';

  final ProductController controller = Get.put(ProductController());

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: PaintColor.bgColor,
      appBar: appBarWidget( "Shop", context: context, showBack: false, titleSpacing: 16),
      body: Obx(() => Stack(
        children: [
          SingleChildScrollView(
            physics: BouncingScrollPhysics(),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsets.all(8.0),
                  child: CustomPaint(
                    painter: CustomSuperForm(),
                    child: AppTextField(
                      controller: controller.mSearchValue.value.isNotEmpty ? TextEditingController(text: controller.mSearchValue.value) : TextEditingController(),
                      textFieldType: TextFieldType.OTHER,
                      isValidationRequired: false,
                      autoFocus: false,
                      suffix: _getClearButton(),
                      decoration: defaultInputDecoration(context, isFocusTExtField: true, label:  "Search"),
                      onChanged: (v) {
                        controller.updateSearchValue(v);
                      },
                    ).paddingSymmetric(horizontal: 16),
                  ),
                ),
                controller.mSearchValue.value.isEmpty
                    ? Column(
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        mHeading( "Product Categories", onCall: () {
                          ViewProductCategoryScreen().launch(context);
                        }),
                        HorizontalList(
                          physics: BouncingScrollPhysics(),
                          itemCount: controller.mProductCategoryList.length,
                          spacing: 16,
                          padding: EdgeInsets.only(left: 14, right: 16, bottom: 4),
                          itemBuilder: (context, index) {
                            return ProductCategoryComponent(
                              mProductCategoryModel: controller.mProductCategoryList[index],
                              onCall: () {
                                controller.getProductData();
                              },
                            );
                          },
                        ),
                      ],
                    ).visible(controller.mProductCategoryList.isNotEmpty),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        mHeading( "Products", onCall: () {
                          ViewAllProductScreen().launch(context);
                        }),
                        mStoreProductList()
                      ],
                    ).visible(controller.mProductList.isNotEmpty)
                  ],
                )
                    : Stack(
                  children: [
                    mStoreProductList().paddingTop(16),
                    SizedBox(child: NoDataScreen(mTitle:  "ResultNoFound").visible(controller.mProductList.isEmpty).center())
                  ],
                ),
              ],
            ),
          ),
          // Loader().visible(controller.isLoading.value),
        ],
      )),
    );
  }

  Widget mStoreProductList() {
    return AnimatedWrap(
      runSpacing: 16,
      spacing: 16,
      children: List.generate(controller.mProductList.length, (index) {
        return ProductComponent(
          mProductModel: controller.mProductList[index],
          onCall: () {
            controller.getProductData();
          },
        );
      }),
    ).paddingSymmetric(horizontal: 16);
  }

  Widget _getClearButton() {
    if (controller.mSearchValue.value.isEmpty) {
      return mSuffixTextFieldIconWidget(ic_search);
    }

    return IconButton(
      onPressed: () {
        controller.mSearchValue.value = "";
        controller.getProductDataAPI();
      },
      icon: Icon(Icons.clear),
    );
  }

  Widget mHeading(String? title, {bool? isSeeAll = false, Function? onCall}) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(title!, style: boldTextStyle(size: 18)).paddingSymmetric(horizontal: 16),
        IconButton(
          splashColor: Colors.transparent,
          highlightColor: Colors.transparent,
          onPressed: () {
            onCall!.call();
          },
          icon: Icon(Feather.chevron_right, color: primaryColor),
        ),
      ],
    ).paddingSymmetric(vertical: 8);
  }
}
