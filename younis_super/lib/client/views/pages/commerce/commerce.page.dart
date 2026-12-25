import 'package:flutter/material.dart';
import 'package:fuodz/constants/app_strings.dart';
import 'package:fuodz/client/enums/product_fetch_data_type.enum.dart';
import 'package:fuodz/client/models/search.dart';
import 'package:fuodz/client/models/vendor_type.dart';
import 'package:fuodz/constants/ui_data/ui_bg.dart';
import 'package:fuodz/services/navigation.service.dart';
import 'package:fuodz/client/views/pages/commerce/widgets/commerce_categories_products.view.dart';
import 'package:fuodz/client/views/pages/commerce/widgets/products_section.view.dart';
import 'package:fuodz/client/views/pages/flash_sale/widgets/flash_sale.view.dart';
import 'package:fuodz/client/views/pages/vendor/widgets/banners.view.dart';
import 'package:fuodz/widgets/base.page.dart';
import 'package:fuodz/widgets/vendor_type_categories.view.dart';
import 'package:localize_and_translate/localize_and_translate.dart';
import 'package:pull_to_refresh_flutter3/pull_to_refresh_flutter3.dart';
import 'package:velocity_x/velocity_x.dart';

class CommercePage extends StatefulWidget {
  const CommercePage(this.vendorType, {Key? key}) : super(key: key);

  final VendorType vendorType;
  @override
  _CommercePageState createState() => _CommercePageState();
}

class _CommercePageState extends State<CommercePage>
    with AutomaticKeepAliveClientMixin<CommercePage> {
  @override
  bool get wantKeepAlive => true;

  GlobalKey pageKey = GlobalKey<State>();
  @override
  Widget build(BuildContext context) {
    super.build(context);
    return BasePage(
      showAppBar: true,
      showLeadingAction: !AppStrings.isSingleVendorMode,
      elevation: 0,
      // title: AppStrings.isSingleVendorMode ? "" : "${widget.vendorType.name}",
      showCart: true, 
      key: pageKey,
      body:
      SmartRefresher(
        enablePullDown: true,
        enablePullUp: false,
        controller: new RefreshController(),
        onRefresh: () {
          setState(() {
            pageKey = GlobalKey<State>();
          });
        },
        child:
            VStack(
              [
                VStack(
                  [
                    //banners
                    Banners(
                      widget.vendorType,
                      viewportFraction: 1.0,
                      itemRadius: 0,
                    ),
                    //categories
                    VendorTypeCategories(
                      widget.vendorType,
                      showTitle: false,
                      description: "Categories".tr(),
                      childAspectRatio: 1.6,
                      crossAxisCount: AppStrings.categoryPerRow,
                    ),
                  ],
                ).p20(), 
                //flash sales products
                FlashSaleView(widget.vendorType),

                VStack(
                  [
                    //Best sellers
                    ProductsSectionView(
                      "Best Selling".tr(),
                      vendorType: widget.vendorType,
                      type: ProductFetchDataType.BEST,
                      scrollDirection: Axis.horizontal,
                      showGrid: false,
                      itemBottomPadding: 5,
                    ),
                    10.heightBox,
                    //new arrivals
                    ProductsSectionView(
                      "New Arrivals".tr() + " 🛬",
                      vendorType: widget.vendorType,
                      type: ProductFetchDataType.NEW,
                    ),
                    10.heightBox,
                    //top 7 categories products
                    CommerceCategoryProducts(widget.vendorType, length: 5),
                  ],
                ).px20(),
              ],
              // key: model.pageKey,
            ).scrollVertical(),
         
      ),
    );
  }

  //open search page
  showSearchPage(BuildContext context) {
    final search = Search(
      showType: 4,
      vendorType: widget.vendorType,
    );
    //
    final page = NavigationService().searchPageWidget(search);
    Navigator.of(context).push(
      MaterialPageRoute(builder: (context) => page),
    );
  }
}
