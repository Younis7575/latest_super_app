import 'package:fuodz/utils/safe.dart';
import 'package:fuodz/client/models/user.dart';
import 'package:fuodz/services/auth.service.dart';

import '../../helper/imports/common_import.dart';
import '../../model/api_meta_data.dart';
import '../../model/live_model.dart';
import '../api_wrapper.dart';

class LiveStreamingApi {
  static getAllLiveUsers(
      {String? name,
      String? profileCategoryType,
      bool? isFollowing,
      required Function(List<UserLiveCallDetail>) resultCallback}) {
    var url =
        '${NetworkConstantsUtil.liveUsers}?expand=userdetails&name=&profile_category_type=&is_following=';

    Get.snackbar('', loadingString.tr);
    ApiWrapper().getApi(url: url).then((result) {
      Get.back();
      if (result?.success == true) {
        final liverStreamUser = result!.data['liveStreamUser']['items'];
        // model.totalLiveUsers = int.parse(data['total_live_users'] ?? '0');
        resultCallback(
            List<UserLiveCallDetail>.from(Safe.list(liverStreamUser).map((user) {
          final item = UserLiveCallDetail.fromJson(user);
          return item;
        })));
      }
    });
  }

  static getCurrentLiveUsers(
      {required Function(List<User>) resultCallback}) async {
    //
    var url =
        '${NetworkConstantsUtil.currentLiveUsers}${AuthServices.currentUser!.id}';

    ApiWrapper().getApi(url: url).then((result) {
      if (result?.success == true) {
        var items = (Safe.list(result!.data['following']))
            .map((e) => e['followingUserDetail'])
            .toList();
        if (items.isNotEmpty) {
          resultCallback(List<User>.from(items.map((x) => User.fromJson(x))));
        }
      }
    });
  }

  // static getRandomLiveUsers(
  //     {required Function(List<User>, APIMetaData) resultCallback}) async {
  //   var url = NetworkConstantsUtil.randomLives;
  //
  //   ApiWrapper().getApi(url: url).then((result) {
  //     if (result?.success == true) {
  //       var items = result!.data['user']['items'];
  //
  //       resultCallback(
  //           List<User>.from(items.map((x) => User.fromJson(x))),
  //           APIMetaData.fromJson(result.data['user']['_meta']));
  //     }
  //   });
  // }

  static getLiveHistory(
      {required int page,
      required Function(List<LiveModel>, APIMetaData) resultCallback}) async {
    var url = '${NetworkConstantsUtil.liveHistory}&page=$page';

    ApiWrapper().getApi(url: url).then((result) {
      if (result?.success == true) {
        var items = result!.data['live_history']['items'];
        resultCallback(
            List<LiveModel>.from(Safe.list(items).map((x) => LiveModel.fromJson(x))),
            APIMetaData.fromJson(Safe.map(result.data['live_history']['_meta'])));
      }
    });
  }
}
