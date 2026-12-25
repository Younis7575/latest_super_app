import 'dart:io';
import 'package:flutter/material.dart'; 
import 'package:fuodz/client/enums/product_fetch_data_type.enum.dart';
import 'package:fuodz/client/models/category.dart';
import 'package:fuodz/client/models/search.dart';
import 'package:fuodz/client/models/vendor_type.dart';
import 'package:fuodz/constants/ui_data/ui_color.dart';
import 'package:fuodz/utils/ui_spacer.dart';
import 'package:fuodz/client/view_models/products.vm.dart';
import 'package:fuodz/client/views/pages/search/search.page.dart';
import 'package:fuodz/widgets/cards/custom.visibility.dart';
import 'package:fuodz/widgets/custom_list_view.dart';
import 'package:fuodz/widgets/custom_masonry_grid_view.dart';
import 'package:fuodz/widgets/list_items/commerce_product.list_item.dart';
import 'package:localize_and_translate/localize_and_translate.dart';
import 'package:stacked/stacked.dart';
import 'package:velocity_x/velocity_x.dart';

class ProductsSectionView extends StatelessWidget {
  const ProductsSectionView(
    this.title, {
    this.vendorType,
    this.category,
    this.type = ProductFetchDataType.RANDOM,
    this.showGrid = true,
    this.crossAxisCount,
    this.scrollDirection,
    this.itemBottomPadding,
    this.itemHeight,
    Key? key,
  }) : super(key: key);

  final String title;
  final VendorType? vendorType;
  final ProductFetchDataType type;
  final Category? category;
  final bool showGrid;
  final int? crossAxisCount;
  final Axis? scrollDirection;
  final double? itemBottomPadding;
  final double? itemHeight;

  @override
  Widget build(BuildContext context) {
    return ViewModelBuilder<ProductsViewModel>.reactive(
      viewModelBuilder: () => ProductsViewModel(
        context,
        vendorType,
        type,
        categoryId: category?.id,
      ),
      onViewModelReady: (model) => model.initialise(),
      builder: (context, model, child) {
        return
          // CustomVisibilty(
          // visible: !model.isBusy && model.products.isNotEmpty,
          // child:
          VStack(
            [
              //
              HStack(
                [
                  "$title".toUpperCase().text.semiBold.xl.make().expand(),
                  UiSpacer.horizontalSpace(),
                  HStack(
                    [
                      "See all"
                          .tr()
                          .text
                          .lg
                          .medium
                          .color(PaintColor.textColor)
                          .make(),

                    ],
                  ).onInkTap(() => openSearchPage(context)),
                ],
              )

                  .wFull(context),
              UiSpacer.vSpace(10),
              CustomVisibilty(
                visible: !showGrid,
                child: CustomListView(
                  isLoading: model.isBusy,
                  dataSet: model.products,
                  scrollDirection: scrollDirection ?? Axis.horizontal,
                  itemBuilder: (context, index) {
                    final product = model.products[index];
                    return FittedBox(
                      child: CommerceProductListItem(
                        product,
                        height: 80,
                        width:20,
                      )
                          .w(context.percentWidth * 30)
                          .pOnly(bottom: itemBottomPadding ?? 0),
                    );
                  },
                ).h(itemHeight ?? (Platform.isAndroid ? 160 : 190)),
              ),
              CustomVisibilty(
                visible: showGrid,
                child: CustomMasonryGridView(
                  crossAxisSpacing: 15,
                  mainAxisSpacing: 15,
                  crossAxisCount: crossAxisCount ?? 2,
                  isLoading: model.isBusy,
                  items: List.generate(
                    model.products.length,
                    (index) {
                      //
                      final product = model.products[index];
                      return CommerceProductListItem(
                        product,
                        height: 120,
                        boxFit: BoxFit.cover,
                      );
                    },
                  ),
                ),
              ),
            ],
          );
        // );
      },
    );
  }

  //
  openSearchPage(BuildContext context) {
    //
    final search = Search(
      type: type.name,
      category: category,
      vendorType: vendorType,
      showType: 2,
    );
    //open search
    context.push(
      (context) => SearchPage(
        search: search,
      ),
    );
  }
}
