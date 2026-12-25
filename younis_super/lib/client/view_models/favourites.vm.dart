import 'package:flutter/material.dart';
import 'package:cool_alert/cool_alert.dart';
import 'package:fuodz/constants/app_colors.dart';
import 'package:fuodz/constants/app_routes.dart';
import 'package:fuodz/client/models/product.dart';
import 'package:fuodz/client/requests/favourite.request.dart';
import 'package:fuodz/client/view_models/base.view_model.dart';
import 'package:fuodz/constants/ui_data/custom_elevated_button.dart';
import 'package:localize_and_translate/localize_and_translate.dart';

class FavouritesViewModel extends MyBaseViewModel {
  //
  FavouriteRequest favouriteRequest = FavouriteRequest();
  List<Product> products = [];

  //
  FavouritesViewModel(BuildContext context) {
    this.viewContext = context;
  }

  //
  void initialise() {
    //
    fetchProducts();
  }

  //
  fetchProducts() async {
    //
    setBusyForObject(products, true);
    try {
      products = await favouriteRequest.favourites();
      clearErrors();
    } catch (error) {
      setError(error);
    }
    setBusyForObject(products, false);
  }

  //
  removeFavourite(Product product) {
    //
    showDialog(
      context: viewContext,
      builder: (BuildContext context) {
        return AlertDialog(
          backgroundColor: Theme.of(context).cardColor,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.zero,
          ),
          title: Text(
            "Remove Product From Favourite".tr(),
            style: TextStyle(color: AppColor.shimmerBaseColor),
          ),
          content: Text(
              "Are you sure you want to remove this product from your favourite list?"
                  .tr()),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(viewContext);
              },
              child: Text(
                "Cancel".tr(),
                style: TextStyle(color: AppColor.primaryColor),
              ),
            ),
            SuperButton(
                      title: "Remove".tr(), 
                       onPressed: () {
                Navigator.pop(viewContext);
                processRemove(product);
              },
                      ), 
          ],
        );
      },
    );
  }

  //
  processRemove(Product product) async {
    setBusy(true);
    //
    final apiResponse = await favouriteRequest.removeFavourite(
      product.id,
    );

    //remove from list
    if (apiResponse.allGood) {
      products.remove(product);
    }

    setBusy(false);

    CoolAlert.show(
      borderRadius: 0.0,
      context: viewContext,
      type: apiResponse.allGood ? CoolAlertType.success : CoolAlertType.error,
      title: "Remove Product From Favourite".tr(),
      text: apiResponse.message,
    );
  }

  openProductDetails(Product product) {
    Navigator.of(viewContext).pushNamed(
      AppRoutes.product,
      arguments: product,
    );
  }
}
