import 'package:fuodz/utils/safe.dart';
import 'package:fuodz/constants/driver_api.dart';
import 'package:fuodz/client/models/api_response.dart';
import 'package:fuodz/driver/models/currency.dart';
import 'package:fuodz/driver/models/earning.dart';
import 'package:fuodz/services/http.service.dart';

class EarningRequest extends HttpService {
  //
  Future<List<dynamic>> getEarning() async {
    final apiResult = await get(DriverApi.earning);

    //
    final apiResponse = ApiResponse.fromResponse(apiResult);
    if (apiResponse.allGood) {
      return [
        Currency.fromJSON(apiResponse.body["currency"]),
        Earning.fromJson(Safe.map(apiResponse.body["earning"])),
      ];
    } else {
      throw "${apiResponse.message}";
    }
  }
}
