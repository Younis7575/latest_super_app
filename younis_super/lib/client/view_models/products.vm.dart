import 'package:dartx/dartx.dart';
import 'package:flutter/material.dart';
import 'package:fuodz/constants/app_strings.dart';
import 'package:fuodz/client/enums/product_fetch_data_type.enum.dart';
import 'package:fuodz/client/models/product.dart';
import 'package:fuodz/client/models/user.dart';
import 'package:fuodz/client/models/vendor_type.dart';
import 'package:fuodz/client/requests/product.request.dart';
import 'package:fuodz/services/auth.service.dart';
import 'package:fuodz/services/location.service.dart';
import 'package:fuodz/client/view_models/base.view_model.dart';
//
// class ProductsViewModel extends MyBaseViewModel {
//   //
//   ProductsViewModel(
//     BuildContext context,
//     this.vendorType,
//     this.type, {
//     this.categoryId,
//     this.byLocation = true,
//   }) {
//     this.viewContext = context;
//     this.byLocation = AppStrings.enableFatchByLocation;
//   }
//
//   //
//   User? currentUser;
//
//   //
//   VendorType? vendorType;
//   int? categoryId;
//   ProductFetchDataType type;
//   ProductRequest productRequest = ProductRequest();
//   List<Product> products = [];
//   bool byLocation;
//
//   bool get anyProductWithOptions {
//     // try {
//       return products.firstOrNullWhere(
//             (e) =>
//                 e.optionGroups.isNotEmpty &&
//                 e.optionGroups.first.options.isNotEmpty,
//           ) !=
//           null;
//     // } catch (error) {
//     //   return false;
//     // }
//   }
//
//   void initialise() async {
//     //
//     if (AuthServices.authenticated()) {
//       currentUser = await AuthServices.getCurrentUser(force: true);
//       notifyListeners();
//     }
//
//     deliveryaddress?.address = LocationService.currenctAddress?.addressLine;
//     deliveryaddress?.latitude =
//         LocationService.currenctAddress?.coordinates?.latitude;
//     deliveryaddress?.longitude =
//         LocationService.currenctAddress?.coordinates?.longitude;
//
//     //get today picks
//     fetchProducts();
//   }
//
//   //
//   fetchProducts() async {
//     //
//     // try {
//       Map<String, dynamic> queryParams = {
//         "category_id": categoryId,
//         "vendor_type_id": vendorType?.id,
//         "type": type.name.toLowerCase(),
//       };
//
//       if (byLocation && deliveryaddress?.latitude != null) {
//         queryParams.addAll({
//           "latitude": deliveryaddress?.latitude,
//           "longitude": deliveryaddress?.longitude,
//         });
//       }
//
//       products = await productRequest.getProdcuts(
//         queryParams: queryParams,
//       );
//       print("Prducts Data are ${products}");
//     // } catch (error) {
//     //   print("fetchProducts Error ==> $error");
//     // }
//     setBusy(false);
//   }
// }


class ProductsViewModel extends MyBaseViewModel {
  ProductsViewModel(
      BuildContext context,
      this.vendorType,
      this.type, {
        this.categoryId,
        this.byLocation = true,
      }) {
    this.viewContext = context;
    this.byLocation = AppStrings.enableFatchByLocation;
  }

  //
  User? currentUser;
  VendorType? vendorType;
  int? categoryId;
  ProductFetchDataType type;
  ProductRequest productRequest = ProductRequest();
  List<Product> products = [];
  bool byLocation;

  bool get anyProductWithOptions {
    return products.firstOrNullWhere(
          (e) =>
      e.optionGroups.isNotEmpty &&
          e.optionGroups.first.options.isNotEmpty,
    ) !=
        null;
  }

  void initialise() async {
    // Set busy state to true while data is being loaded
    setBusy(true);

    if (AuthServices.authenticated()) {
      currentUser = await AuthServices.getCurrentUser(force: true);
      notifyListeners();
    }

    // Update location details if available
    deliveryaddress?.address = LocationService.currenctAddress?.addressLine;
    deliveryaddress?.latitude =
        LocationService.currenctAddress?.coordinates?.latitude;
    deliveryaddress?.longitude =
        LocationService.currenctAddress?.coordinates?.longitude;

    // Fetch products data
    await fetchProducts();

    // Notify listeners when data is loaded
    notifyListeners();
  }

  Future<void> fetchProducts() async {
    try {
      Map<String, dynamic> queryParams = {
        "category_id": categoryId,
        "vendor_type_id": vendorType?.id,
        "type": type.name.toLowerCase(),
      };

      // If fetching by location is enabled, add location details to query
      if (byLocation && deliveryaddress?.latitude != null) {
        queryParams.addAll({
          "latitude": deliveryaddress?.latitude,
          "longitude": deliveryaddress?.longitude,
        });
      }

      // Fetch products from the API
      products = await productRequest.getProdcuts(queryParams: queryParams);
      print("Products Data are: $products");

    } catch (error) {
      print("fetchProducts Error ==> $error");
    }

    // Set busy state to false after data is fetched
    setBusy(false);

    // Notify listeners to rebuild the UI
    notifyListeners();
  }
}
