import 'package:fuodz/utils/safe.dart';
import 'dart:io';

import 'package:dio/dio.dart';
import 'package:fuodz/constants/vendor_api.dart';
import 'package:fuodz/client/models/api_response.dart';
import 'package:fuodz/vendor/models/service.dart';
import 'package:fuodz/services/auth.service.dart';
import 'package:fuodz/services/http.service.dart';

class ServiceRequest extends HttpService {
  //
  Future<List<Service>> getServices({
    Map<String, dynamic>? queryParams,
    int? page = 1,
  }) async {
    final apiResult = await get(
      VendorApi.services,
      queryParameters: {
        ...(queryParams != null ? queryParams : {}),
        "page": "$page",
      },
    );

    final apiResponse = ApiResponse.fromResponse(apiResult);
    if (apiResponse.allGood) {
      if (page == null || page == 0) {
        return (Safe.list(apiResponse.body))
            .map((jsonObject) => Service.fromJson(jsonObject))
            .toList();
      } else {
        return apiResponse.data
            .map((jsonObject) => Service.fromJson(jsonObject))
            .toList();
      }
    }

    throw apiResponse.message!;
  }

  //
  Future<Service> serviceDetails(int id) async {
    //
    final apiResult = await get("${VendorApi.services}/$id");
    final apiResponse = ApiResponse.fromResponse(apiResult);
    if (apiResponse.allGood) {
      return Service.fromJson(apiResponse.body);
    }

    throw apiResponse.message!;
  }

  Future<ApiResponse> deleteService(Service service) async {
    final apiResult = await delete(
      VendorApi.services + "/${service.id}",
    );
    //
    return ApiResponse.fromResponse(apiResult);
  }

  Future<ApiResponse> updateService(
    Service service, {
    Map<String, dynamic>? data,
    List<File>? photos,
  }) async {
    final postBody = {
      "_method": "PUT",
      ...(data == null ? service.toJson() : data),
      "vendor_id": (await AuthServices.getCurrentVendor(force: true)).id,
    };

    FormData formData = FormData.fromMap(postBody);
    for (File file in photos ?? []) {
      formData.files.addAll([
        MapEntry("photos[]", await MultipartFile.fromFile(file.path)),
      ]);
    }

    final apiResult = await postWithFiles(
      VendorApi.services + "/${service.id}",
      null,
      formData: formData,
    );

    //
    return ApiResponse.fromResponse(apiResult);
  }

  Future<ApiResponse> newService({
    required Map<String, dynamic> data,
    List<File>? photos,
  }) async {
    final postBody = {
      ...data,
      "vendor_id": (await AuthServices.getCurrentVendor(force: true)).id,
    };

    FormData formData = FormData.fromMap(postBody);
    for (File file in photos ?? []) {
      formData.files.addAll([
        MapEntry("photos[]", await MultipartFile.fromFile(file.path)),
      ]);
    }

    final apiResult = await postWithFiles(
      VendorApi.services,
      null,
      formData: formData,
    );
    //
    return ApiResponse.fromResponse(apiResult);
  }

  Future<List<String>> getServiceDurations() async {
    final apiResult = await get(VendorApi.serviceDurations);

    final apiResponse = ApiResponse.fromResponse(apiResult);
    if (apiResponse.allGood) {
      return (Safe.list(apiResponse.body)).map((e) => e.toString()).toList();
    }

    throw apiResponse.message!;
  }
}
