// import 'package:fuodz/social/apiHandler/api_controller.dart';
// import 'package:fuodz/social/apiHandler/apis/live_streaming_api.dart';
// import 'package:fuodz/social/helper/imports/common_import.dart';
// import 'package:fuodz/social/model/user_model.dart';
// import 'package:get/get.dart';
//
// class RandomLivesController extends GetxController {
//   RxList<User> randomUsers = <User>[].obs;
//
//   int page = 1;
//   bool canLoadMore = true;
//
//   clear() {
//     randomUsers.clear();
//     canLoadMore = true;
//     page = 1;
//   }
//
//   // getAllRandomLives() {
//   //   if (canLoadMore) {
//   //     LiveStreamingApi.getRandomLiveUsers(resultCallback: (result, metadata) {
//   //       randomUsers.addAll(result);
//   //       randomUsers.refresh();
//   //
//   //       page += 1;
//   //       if (result.length == metadata.perPage) {
//   //         canLoadMore = true;
//   //       } else {
//   //         canLoadMore = false;
//   //       }
//   //     });
//   //   }
//   // }
// }
