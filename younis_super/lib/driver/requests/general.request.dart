import 'package:fuodz/utils/safe.dart';
import 'package:fuodz/constants/driver_api.dart';
import 'package:fuodz/client/models/api_response.dart';
import 'package:fuodz/driver/models/vehicle.dart';
import 'package:fuodz/services/http.service.dart';

class GeneralRequest extends HttpService {
  //
  Future<List<VehicleType>> getVehicleTypes() async {
    final apiResult = await get(DriverApi.vehicleTypes);

    final apiResponse = ApiResponse.fromResponse(apiResult);

    if (apiResponse.allGood) {
      return (Safe.list(apiResponse.body)).map((jsonObject) {
        return VehicleType.fromJson(jsonObject);
      }).toList();
    } else {
      throw "${apiResponse.message}";
    }
  }

  Future<List<CarMake>> getCarMakes() async {
    final apiResult = await get(
      DriverApi.carMakes,
    );

    //
    final apiResponse = ApiResponse.fromResponse(apiResult);
    if (apiResponse.allGood) {
      return (Safe.list(apiResponse.body)).map((jsonObject) {
        return CarMake.fromJson(jsonObject);
      }).toList();
    } else {
      throw "${apiResponse.message}";
    }
  }

  Future<List<CarModel>> getCarModels({
    int? carMakeId,
  }) async {
    final apiResult = await get(
      DriverApi.carModels,
      queryParameters: {
        "car_make_id": carMakeId,
      },
    );

    //
    final apiResponse = ApiResponse.fromResponse(apiResult);
    if (apiResponse.allGood) {
      return (Safe.list(apiResponse.body)).map((jsonObject) {
        return CarModel.fromJson(jsonObject);
      }).toList();
    } else {
      throw "${apiResponse.message}";
    }
  }
}
