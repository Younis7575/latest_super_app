import 'package:flutter/material.dart';
import 'package:fuodz/constants/app_strings.dart';
import 'package:fuodz/client/models/service.dart';
import 'package:fuodz/client/models/vendor_type.dart';
import 'package:fuodz/client/requests/service.request.dart';
import 'package:fuodz/client/view_models/base.view_model.dart';
import 'package:fuodz/client/views/pages/service/service_details.page.dart';
import 'package:velocity_x/velocity_x.dart';



//
// class PopularServicesViewModel extends MyBaseViewModel {
//   //
//   ServiceRequest _serviceRequest = ServiceRequest();
//   //
//   List<Service> services = [];
//   VendorType? vendorType;
//
//   PopularServicesViewModel(BuildContext context, this.vendorType) {
//     this.viewContext = context;
//   }
//
//   //
//   initialise() async {
//     // setBusy(true);
//     // try {
//       services = await _serviceRequest.getServices(
//         byLocation: AppStrings.enableFatchByLocation,
//         queryParams: {
//           "vendor_type_id": vendorType?.id,
//         },
//       );
//       print("Popular Service data : ${services}");
//       // clearErrors();
//     // } catch (error) {
//     //   print("PopularServicesViewModel Error ==> $error");
//     //   setError(error);
//     // }
//     // setBusy(false);
//   }
//
//   //
//   serviceSelected(Service service) {
//     viewContext.push(
//       (context) => ServiceDetailsPage(service),
//     );
//   }
// }


class PopularServicesViewModel extends MyBaseViewModel {
  //
  ServiceRequest _serviceRequest = ServiceRequest();
  //
  List<Service> services = [];
  VendorType? vendorType;

  PopularServicesViewModel(BuildContext context, this.vendorType) {
    this.viewContext = context;
  }

  //
  // initialise() async {
  //   setBusy(true); // Show loader
  //   try {
  //     services = await _serviceRequest.getServices(
  //       byLocation: AppStrings.enableFatchByLocation,
  //       queryParams: {
  //         "vendor_type_id": vendorType?.id,
  //       },
  //     );
  //     print("Popular Service data: $services");
  //     notifyListeners(); // Notify UI about the data change
  //   } catch (error) {
  //     print("PopularServicesViewModel Error ==> $error");
  //     setError(error);
  //   }
  //   setBusy(false); // Hide loader
  // }
  initialise() async {
    setBusy(true);
    try {
      print("Initialising PopularServicesViewModel");
      services = await _serviceRequest.getServices(
        byLocation: AppStrings.enableFatchByLocation,
        queryParams: {
          "vendor_type_id": vendorType?.id,
        },
      );
      print("Popular Service data: $services");
      clearErrors();
    } catch (error) {
      print("PopularServicesViewModel Error ==> $error");
      setError(error);
    }
    setBusy(false);
  }

  //
  serviceSelected(Service service) {
    viewContext.push(
          (context) => ServiceDetailsPage(service),
    );
  }
}
