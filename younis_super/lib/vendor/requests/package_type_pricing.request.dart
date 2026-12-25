import 'dart:developer';

import 'package:fuodz/constants/vendor_api.dart';
import 'package:fuodz/client/models/api_response.dart';
import 'package:fuodz/vendor/models/package_type.dart';
import 'package:fuodz/vendor/models/package_type_pricing.dart';
import 'package:fuodz/services/auth.service.dart';
import 'package:fuodz/services/http.service.dart';

class PackageTypePricingRequest extends HttpService {
  //
  Future<List<PackageTypePricing>> getPricings() async {
    final apiResult = await get(VendorApi.packagePricing);
    //
    final apiResponse = ApiResponse.fromResponse(apiResult);
    log(apiResponse.data.toString());
    if (apiResponse.allGood) {
      return apiResponse.data
          .map((jsonObject) => PackageTypePricing.fromJson(jsonObject))
          .toList();
    } else {
      throw apiResponse.message!;
    }
  }

  //
  Future<ApiResponse> newPricing(Map<String, dynamic> data) async {
    final apiResult = await post(
      VendorApi.packagePricing,
      {...data, "vendor_id": AuthServices.currentVendor?.id},
    );
    //
    return ApiResponse.fromResponse(apiResult);
  }

  //
  Future<ApiResponse> updateDetails(
    PackageTypePricing packageTypePricing, {
    Map<String, dynamic>? data,
  }) async {
    final apiResult = await patch(
      VendorApi.packagePricing + "/${packageTypePricing.id}",
      data == null ? packageTypePricing.toJson() : data,
    );
    //
    return ApiResponse.fromResponse(apiResult);
  }

  //
  Future<ApiResponse> deletePricing(
    PackageTypePricing packageTypePricing,
  ) async {
    final apiResult = await delete(
      VendorApi.packagePricing + "/${packageTypePricing.id}",
    );
    //
    return ApiResponse.fromResponse(apiResult);
  }

  //
  Future<List<PackageType>> getPackageTypes() async {
    final apiResult = await get(VendorApi.packageTypes);
    //
    final apiResponse = ApiResponse.fromResponse(apiResult);
    if (apiResponse.allGood) {
      return apiResponse.data
          .map((jsonObject) => PackageType.fromJson(jsonObject))
          .toList();
    } else {
      throw apiResponse.message!;
    }
  }
}
