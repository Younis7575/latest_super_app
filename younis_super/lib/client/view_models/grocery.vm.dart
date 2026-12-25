import 'dart:async';
import 'package:flutter/material.dart';
import 'package:fuodz/client/models/product.dart';
import 'package:fuodz/client/models/user.dart';
import 'package:fuodz/client/models/vendor_type.dart';
import 'package:fuodz/client/requests/product.request.dart';
import 'package:fuodz/services/auth.service.dart';
import 'package:fuodz/services/location.service.dart';
import 'package:fuodz/client/view_models/base.view_model.dart';
import 'package:pull_to_refresh_flutter3/pull_to_refresh_flutter3.dart';



//
// class GroceryViewModel extends MyBaseViewModel {
//   //
//   GroceryViewModel(BuildContext context, VendorType vendorType) {
//     this.viewContext = context;
//     this.vendorType = vendorType;
//   }
//
//   //
//   User? currentUser;
//   StreamSubscription? currentLocationChangeStream;
//
//   //
//   ProductRequest productRequest = ProductRequest();
//   RefreshController refreshController = RefreshController();
//   List<Product> productPicks = [];
//
//   void initialise() async {
//     //
//     if (AuthServices.authenticated()) {
//       currentUser = await AuthServices.getCurrentUser(force: true);
//       notifyListeners();
//     }
//
//     //listen to user location change
//     currentLocationChangeStream =
//         LocationService.currenctAddressSubject.stream.listen(
//       (location) {
//         //
//
//         deliveryaddress?.address = location.addressLine;
//         deliveryaddress?.latitude = location.coordinates?.latitude;
//         deliveryaddress?.longitude = location.coordinates?.longitude;
//         notifyListeners();
//       },
//     );
//
//     //get today picks
//     getTodayPicks();
//   }
//
//   //
//   dispose() {
//     super.dispose();
//     currentLocationChangeStream?.cancel();
//   }
//
//   //
//   getTodayPicks() async {
//     //
//     setBusyForObject(productPicks, true);
//     try {
//       productPicks = await productRequest.getProdcuts(
//         queryParams: {
//           "vendor_type_id": vendorType?.id,
//           "type": "best",
//         },
//       );
//     } catch (error) {
//       print("getTodayPicks Error ==> $error");
//     }
//     setBusyForObject(productPicks, false);
//   }
// }


class GroceryViewModel extends MyBaseViewModel {
  GroceryViewModel(BuildContext context, VendorType vendorType) {
    this.viewContext = context;
    this.vendorType = vendorType;
  }

  User? currentUser;
  StreamSubscription? currentLocationChangeStream;
  ProductRequest productRequest = ProductRequest();
  RefreshController refreshController = RefreshController();
  List<Product> productPicks = [];

  void initialise() async {
    // Authenticate and get current user if authenticated
    if (AuthServices.authenticated()) {
      currentUser = await AuthServices.getCurrentUser(force: true);
      notifyListeners();
    }

    // Listen to location changes
    currentLocationChangeStream = LocationService.currenctAddressSubject.stream.listen(
          (location) {
        deliveryaddress?.address = location.addressLine;
        deliveryaddress?.latitude = location.coordinates?.latitude;
        deliveryaddress?.longitude = location.coordinates?.longitude;
        notifyListeners();
      },
    );

    // Fetch today picks
    await getTodayPicks();
    notifyListeners();  // Notify UI to rebuild after initialization
  }

  @override
  void dispose() {
    super.dispose();
    currentLocationChangeStream?.cancel();
  }

  Future<void> getTodayPicks() async {
    // Set loading state for productPicks
    setBusyForObject(productPicks, true);

    try {
      productPicks = await productRequest.getProdcuts(
        queryParams: {
          "vendor_type_id": vendorType?.id,
          "type": "best",
        },
      );
    } catch (error) {
      print("getTodayPicks Error ==> $error");
    }

    // Set loading state to false after fetching data
    setBusyForObject(productPicks, false);

    // Notify UI to update with fetched data
    notifyListeners();
  }
}
