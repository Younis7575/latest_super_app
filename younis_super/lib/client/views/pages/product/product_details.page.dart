import 'package:flutter/material.dart';
import 'package:fuodz/constants/app_colors.dart';
import 'package:fuodz/client/models/option_group.dart';
import 'package:fuodz/client/models/product.dart';
import 'package:fuodz/constants/ui_data/custom_elevated_button.dart';
import 'package:fuodz/constants/ui_data/custom_outline.dart';
import 'package:fuodz/constants/ui_data/custom_super_btn.dart';
import 'package:fuodz/constants/ui_data/ui_bg.dart';
import 'package:fuodz/constants/ui_data/ui_buttons.dart';
import 'package:fuodz/constants/ui_data/ui_color.dart';
import 'package:fuodz/utils/ui_spacer.dart';
import 'package:fuodz/client/view_models/product_details.vm.dart';
import 'package:fuodz/client/views/pages/product/widgets/product_details.header.dart';
import 'package:fuodz/client/views/pages/product/widgets/product_details_cart.bottom_sheet.dart';
import 'package:fuodz/client/views/pages/product/widgets/product_option_group.dart';
import 'package:fuodz/client/views/pages/product/widgets/product_options.header.dart';
import 'package:fuodz/widgets/base.page.dart';
import 'package:fuodz/widgets/busy_indicator.dart';
import 'package:fuodz/widgets/buttons/share.btn.dart';
import 'package:fuodz/widgets/cart_page_action.dart';
import 'package:fuodz/widgets/custom_image.view.dart';
import 'package:fuodz/widgets/html_text_view.dart';
import 'package:localize_and_translate/localize_and_translate.dart';
import 'package:stacked/stacked.dart';
import 'package:supercharged/supercharged.dart';
import 'package:velocity_x/velocity_x.dart';
import 'package:banner_carousel/banner_carousel.dart';

class ProductDetailsPage extends StatelessWidget {
  ProductDetailsPage({
    required this.product,
    Key? key,
  }) : super(key: key);

  final Product product;

  //
  @override
  Widget build(BuildContext context) {
    return ViewModelBuilder<ProductDetailsViewModel>.reactive(
      viewModelBuilder: () => ProductDetailsViewModel(context, product),
      onViewModelReady: (model) => model.getProductDetails(),
      builder: (context, model, child) {
        return BasePage(
          title: model.product.name,
          showAppBar: true,
          showLeadingAction: true,
          elevation: 0,
          appBarColor: AppColor.faintBgColor,
          appBarItemColor: AppColor.shimmerBaseColor,
          showCart: true,
          actions: [
            SizedBox(
              width: 50,
              height: 50,
              child: FittedBox(
                child: ShareButton(
                  model: model,
                ),
              ),
            ),
            UiSpacer.hSpace(10),
            PageCartAction(),
          ],
          body: CustomScrollView(
            slivers: [
              //product image
              SliverToBoxAdapter(
                child: BannerCarousel(
                  customizedBanners: model.product.photos.map((photoPath) {
                    return CustomImage(
                      imageUrl: photoPath,
                      boxFit: BoxFit.contain,
                      canZoom: true,
                    );
                  }).toList(),
                  customizedIndicators: IndicatorModel.animation(
                    width: 10,
                    height: 6,
                    spaceBetween: 2,
                    widthAnimation: 50,
                  ),
                  margin: EdgeInsets.zero,
                  height: context.percentHeight * 30,
                  width: context.percentWidth * 100,
                  activeColor: AppColor.primaryColor,
                  disableColor: Colors.grey.shade300,
                  animation: true,
                  borderRadius: 0,
                  indicatorBottom: true,
                ).box.make(),
              ),

              SliverToBoxAdapter(
                child: VStack(
                  [
                    //product header
                    ProductDetailsHeader(product: model.product),
                    //product description
                    UiSpacer.divider(height: 1, thickness: 2).py12(),
                    // HtmlTextView(model.product.description).px20().color(PaintColor.appBarColor),
                    UiSpacer.divider(height: 1, thickness: 2).py12(),

                    //options header
                    // Visibility(
                    //   visible: model.product.optionGroups.isNotEmpty,
                    //   child: VStack(
                    //     [
                    //       ProductOptionsHeader(
                    //         description:
                    //         "Select options to add them to the product/service"
                    //             .tr(),
                    //       ),

                    //       //options
                    //       model.busy(model.product)
                    //           ? BusyIndicator().centered().py20()
                    //           : VStack(
                    //         [
                    //           ...buildProductOptions(model),
                    //         ],
                    //       ),
                    //     ],
                    //   ),
                    // ),

                    //more from vendor
                    Padding(
                        padding: const EdgeInsets.only(left: 20, right: 20),
                        child: SuperButton(
                          title: "View more from ${model.product.vendor.name}",
                          onPressed: model.openVendorPage,
                        )

                        // CustomPaint(
                        //   painter: CustomSuperBTN(),
                        //   child: Center(
                        //     child: Material(
                        //       borderRadius: BorderRadius.zero,
                        //       color: Colors.transparent,
                        //       child: InkWell(
                        //         onTap: model.openVendorPage,
                        //         child: Padding(
                        //           padding: EdgeInsets.symmetric(
                        //               vertical: 12, horizontal: 16),
                        //           child: Text(
                        //             "View more from ${model.product.vendor.name}",
                        //             style: TextStyle(
                        //               color: AppColor.shimmerBaseColor,
                        //               fontWeight: FontWeight.bold,
                        //             ),
                        //           ),
                        //         ),
                        //       ),
                        //     ),
                        //   ),
                        // ),
                        ),
                  ],
                )
                    .pOnly(bottom: context.percentHeight * 30)
                    .box
                    .outerShadow3Xl
                    .make(),
              ),
            ],
          ).box.make(),
          bottomSheet: _buildProductDetailsCartBottomSheet(context, model),
        );
      },
    );
  }

  // Build bottom sheet with height constraint
  Widget _buildProductDetailsCartBottomSheet(
      BuildContext context, ProductDetailsViewModel model) {
    return FractionallySizedBox(
      heightFactor: 0.25,
      child: ProductDetailsCartBottomSheet(model: model),
    );
  }

  // Build product options
  buildProductOptions(model) {
    return model.product.optionGroups.map((OptionGroup optionGroup) {
      return ProductOptionGroup(optionGroup: optionGroup, model: model)
          .pOnly(bottom: Vx.dp12);
    }).toList();
  }
}
