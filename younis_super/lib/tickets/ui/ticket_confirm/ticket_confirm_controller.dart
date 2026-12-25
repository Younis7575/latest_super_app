import 'dart:convert';
import 'package:fuodz/fundraising/backend/utils/api_method.dart';
import 'package:fuodz/betting/app/services/api_call_status.dart';
import 'package:fuodz/client/requests/movies.request.dart';
import 'package:fuodz/constants/api.dart';
import 'package:fuodz/services/auth.service.dart';
import 'package:get/get.dart';
import 'package:http/http.dart';
import '../../../client/models/api_response.dart';

class TicketConfirmController extends GetxController {
  MoviesRequest moviesRequest = MoviesRequest();
  ApiCallStatus apiCallStatus = ApiCallStatus.success;

  @override
  void onInit() {
    super.onInit();
  }

  addTicket({
    required String session,
    required List chairs,
    required int movieId,
    required int room,
    String? history,
  }) async {
    var user = await AuthServices.getCurrentUser();

    var seats = chairs.join(',');

    final url = '${Api.baseUrl}${Api.addTicket}';
    final apiResult =
        await post(Uri.parse(url), headers: await ownServerAuth(url), body: {
      "session": session.toString(),
      "user_id": user.id.toString(),
      "history": history.toString(),
      "movie_id": movieId.toString(),
      "chair": seats,
      "room_id": room.toString(),
    });
    print("Booked Ticket ${apiResult.body.toString()}");
    print("Booked Ticket2 $apiResult");
    //
    // package:http has no `.data`, so ApiResponse.fromResponse cannot read this one.
    final body = jsonDecode(apiResult.body);
    final message = "${body["message"] ?? ""}";
    return ApiResponse(
      code: apiResult.statusCode,
      message: message,
      body: body,
      errors: apiResult.statusCode == 200 ? [] : [message],
    );
  }
}
