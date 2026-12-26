import 'package:flutter/material.dart'; 
import 'package:fuodz/constants/ui_data/ui_color.dart';
import 'package:fuodz/vendor/view_models/products.vm.dart';
import 'package:fuodz/vendor/widgets/base.page.dart';
import 'package:fuodz/vendor/widgets/custom_list_view.dart';
import 'package:fuodz/vendor/widgets/custom_text_form_field.dart';
import 'package:fuodz/vendor/widgets/list_items/manage_product.list_item.dart';
import 'package:fuodz/vendor/widgets/states/error.state.dart';
import 'package:fuodz/vendor/widgets/states/product.empty.dart';
import 'package:stacked/stacked.dart';
import 'package:velocity_x/velocity_x.dart';
import 'package:localize_and_translate/localize_and_translate.dart';

class ProductsPage extends StatefulWidget {
  const ProductsPage({Key? key}) : super(key: key);

  @override
  _ProductsPageState createState() => _ProductsPageState();
}

class _ProductsPageState extends State<ProductsPage>
    with AutomaticKeepAliveClientMixin<ProductsPage> {
  @override
  Widget build(BuildContext context) {
    super.build(context);
    return SafeArea(
      child: ViewModelBuilder<ProductViewModel>.reactive(
        viewModelBuilder: () => ProductViewModel(context),
        onViewModelReady: (vm) => vm.initialise(),
        builder: (context, vm, child) {
          return BasePage(
            fab: FloatingActionButton.extended(
              backgroundColor: PaintColor.appBarColor,
              onPressed: vm.newProduct,
              label: "New Product".tr().text.white.make(),
              icon: Icon(
                Icons.add,
                color: Colors.white,
              ),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.zero
              ),
            ),
            body:  
                VStack(
                  [
                    //
                    "Products".tr().text.xl2.semiBold.make().p20(),
                    //search bar
                    CustomTextFormField(
                      hintText: "Search".tr(),
        
                      onFieldSubmitted: vm.productSearch,
                    ).pOnly(
                      top: Vx.dp4,
                      bottom: Vx.dp12,
                    ),
                    
                    //
                    CustomListView(
                  // the round button must not cover the last row
                  padding: EdgeInsets.only(bottom: 90),
                      canRefresh: true,
                      canPullUp: true,
                      refreshController: vm.refreshController,
                      onRefresh: vm.fetchMyProducts,
                      onLoading: () => vm.fetchMyProducts(initialLoading: false),
                      isLoading: vm.isBusy,
                      dataSet: vm.products,
                      hasError: vm.hasError,
                      errorWidget: LoadingError(
                        onrefresh: vm.fetchMyProducts,
                      ),
                      //
                      emptyWidget: EmptyProduct(),
                      itemBuilder: (context, index) {
                        //
                        final product = vm.products[index];
                        return ManageProductListItem(
                          product,
                          isLoading: vm.busy(product.id),
                          onPressed: vm.openProductDetails,
                          onEditPressed: vm.editProduct,
                          onToggleStatusPressed: vm.changeProductStatus,
                          onDeletePressed: vm.deleteProduct,
                        );
                      },
                    ).expand(),
                  ],
                ).px20(),
            
          );
        },
      ),
    );
  }

  @override
  bool get wantKeepAlive => true;
}
