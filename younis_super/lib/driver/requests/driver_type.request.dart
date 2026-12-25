import 'package:fuodz/constants/driver_api.dart';
import 'package:fuodz/client/models/api_response.dart';
import 'package:fuodz/services/http.service.dart';

class DriverTypeRequest extends HttpService {
  //
  Future<ApiResponse> switchType(Map payload) async {
    final apiResult = await post(DriverApi.driverTypeSwitch, payload);
    return ApiResponse.fromResponse(apiResult);
  }
}
