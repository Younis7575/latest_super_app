import 'package:fuodz/utils/safe.dart';
import 'dart:io';

import 'package:dio/dio.dart';
import 'package:fuodz/constants/driver_api.dart';
import 'package:fuodz/client/models/api_response.dart';
import 'package:fuodz/driver/models/vehicle.dart';
import 'package:fuodz/services/http.service.dart';

class VehicleRequest extends HttpService {
  //
  Future<List<Vehicle>> vehicles() async {
    final apiResult = await get(DriverApi.vehicles);
    final apiResponse = ApiResponse.fromResponse(apiResult);
    return (Safe.list(apiResponse.body)).map((e) => Vehicle.fromJson(e)).toList();
  }

  Future<ApiResponse> newVehicleRequest({
    required Map<String, dynamic> vals,
    List<File>? docs,
  }) async {
    final postBody = {
      ...vals,
    };

    FormData formData = FormData.fromMap(postBody);
    if ((docs ?? []).isNotEmpty) {
      for (File file in docs!) {
        formData.files.addAll([
          MapEntry("documents[]", await MultipartFile.fromFile(file.path)),
        ]);
      }
    }

    final apiResult = await postCustomFiles(
      DriverApi.driverVehicleRegister,
      null,
      formData: formData,
    );
    //
    return ApiResponse.fromResponse(apiResult);
  }

  Future<ApiResponse> makeActive(int id) async {
    final apiResult = await post(
      DriverApi.activateVehicle.replaceAll("{id}", "$id"),
      {},
    );
    final apiResponse = ApiResponse.fromResponse(apiResult);
    if (apiResponse.allGood) {
      return apiResponse;
    }
    throw "${apiResponse.message}";
  }
}
