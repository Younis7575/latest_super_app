import 'dart:developer';

import 'package:fuodz/betting/app/services/api_call_status.dart';
import 'package:fuodz/client/requests/movies.request.dart';
import 'package:fuodz/tickets/models/Chairs.dart';
import 'package:get/get.dart';
import '../../../client/models/api_response.dart';

class TicketSelectionController extends GetxController {
  MoviesRequest moviesRequest = MoviesRequest();
  ApiCallStatus apiCallStatus = ApiCallStatus.success;

  List<Chair> chairs = [];
  @override
  void onInit() {
    getChairs();
    super.onInit();
  }



  final selectedSeats = <String>[].obs;
  void addSeat(String seat) {
    selectedSeats.add(seat);
  }
  void removeSeat(String seat) {
    selectedSeats.remove(seat);
  }




  Future<List<Chair>?> getChairs() async {
    update();
    apiCallStatus = ApiCallStatus.loading;
    ApiResponse resp = await moviesRequest.getChairs();
    print("Select Api data ${resp.body}");
    print("Select Api Status $apiCallStatus");

    chairs = resp.data.map((jsonObject) => Chair.fromJson(jsonObject)).toList();

    apiCallStatus = ApiCallStatus.success;
    // update();
    log(chairs.toString());
    return chairs;
  }

  void toggleSeatSelection(int index) {
    chairs[index].isSelected = chairs[index].isSelected;
    update();
  }
}
