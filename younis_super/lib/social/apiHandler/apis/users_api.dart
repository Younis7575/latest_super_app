import 'package:fuodz/utils/safe.dart';
import 'package:fuodz/client/models/user.dart';
import 'package:fuodz/services/auth.service.dart';
import 'package:fuodz/social/apiHandler/api_wrapper.dart';
import '../../helper/imports/common_import.dart';
import '../../model/api_meta_data.dart';
import '../../model/search_model.dart';

class UsersApi {
  static getSuggestedUsers(
      {required int page, required Function(List<User>) resultCallback}) {
    var url = '${NetworkConstantsUtil.getSuggestedUsers}&page=$page';

    ApiWrapper().getApi(url: url).then((result) {
      if (result?.success == true) {
        var topUsers = result!.data['topUser'];

        resultCallback(
          List<User>.from(Safe.list(topUsers).map((x) => User.fromJson(x))),
        );
      }
    });
  }

  static searchUsers(
      {required UserSearchModel searchModel,
      required int page,
      required Function(List<User>, APIMetaData) resultCallback}) async {
    var url = NetworkConstantsUtil.findFriends;
    //searchFrom  ----- 1=name,2=email,3=phone
    String searchFromValue = searchModel.searchFrom == null
        ? ''
        : searchModel.searchFrom == SearchFrom.name
            ? '1'
            : searchModel.searchFrom == SearchFrom.email
                ? '2'
                : '3';
    url =
        '${url}searchText=${searchModel.searchText ?? ''}&searchFrom=$searchFromValue&isExactMatch=${searchModel.isExactMatch ?? ''}&is_chat_user_online=${searchModel.isOnline == 1 ? '1' : ''}&page=$page';
    await ApiWrapper().getApi(url: url).then((result) {
      if (result?.success == true) {
        var topUsers = result!.data['user']['items'];
        resultCallback(List<User>.from(Safe.list(topUsers).map((x) => User.fromJson(x))),
            APIMetaData.fromJson(Safe.map(result.data['user']['_meta'])));
      }
    });
  }

  static Future<void> getOtherUser(
      {required int userId, required Function(User) resultCallback}) async {
    var url = NetworkConstantsUtil.otherUser;
    url = url.replaceFirst('{{id}}', userId.toString());

    await ApiWrapper().getApi(url: url).then((result) {
      if (result?.success == true) {
        resultCallback(User.fromJson(result!.data['user']));
        return;
      }
    });
  }

  static otherUserProfileView({required int refId, required int sourceType}) {
    var url = NetworkConstantsUtil.userView;

    ApiWrapper().postApi(url: url, param: {
      'reference_id': refId.toString(),
      'source_type': sourceType.toString()
    });
  }

  static Future<void> followUnfollowUser(
      {required bool isFollowing, required User user}) async {
    var url = (isFollowing
        ? user.isPrivate
            ? NetworkConstantsUtil.followRequest
            : NetworkConstantsUtil.followUser
        : NetworkConstantsUtil.unfollowUser);

    await ApiWrapper().postApi(url: url, param: {
      "user_id": user.id.toString(),
    }).then((result) {
      if (result?.success == true) {
        return;
      }
    });
  }

  static Future<void> followMultipleUsers({required String userIds}) async {
    var url = NetworkConstantsUtil.followMultipleUser;

    await ApiWrapper().postApi(url: url, param: {
      "user_ids": userIds,
    }).then((result) {
      if (result?.success == true) {
        return;
      }
    });
  }

  static Future<void> reportUser(
      {required int userId, required VoidCallback resultCallback}) async {
    var url = NetworkConstantsUtil.reportUser;
    Get.snackbar('', loadingString.tr);

    await ApiWrapper().postApi(
        url: url,
        param: {"report_to_user_id": userId.toString()}).then((result) {
      Get.back();

      if (result?.success == true) {
        resultCallback();
        return;
      }
    });
  }

  static Future<void> blockUser(
      {required int userId, required VoidCallback resultCallback}) async {
    var url = NetworkConstantsUtil.blockUser;
    Get.snackbar('', loadingString.tr);

    await ApiWrapper().postApi(
        url: url, param: {"blocked_user_id": userId.toString()}).then((result) {
      Get.back();

      if (result?.success == true) {
        resultCallback();
        return;
      }
    });
  }

  static Future<void> unBlockUser(
      {required int userId, required VoidCallback resultCallback}) async {
    var url = NetworkConstantsUtil.unBlockUser;
    Get.snackbar('', loadingString.tr);

    await ApiWrapper().postApi(
        url: url, param: {"blocked_user_id": userId.toString()}).then((result) {
      Get.back();

      if (result?.success == true) {
        resultCallback();
        return;
      }
    });
  }

  static getBlockedUsers(
      {required int page,
      required Function(List<User>, APIMetaData) resultCallback}) {
    var url = '${NetworkConstantsUtil.blockedUsers}&page=$page';

    Get.snackbar('', loadingString.tr);
    ApiWrapper().getApi(url: url).then((result) {
      Get.back();
      if (result?.success == true) {
        var blockedUser = result!.data['blockedUser']['items'];

        var items = (Safe.list(blockedUser))
            .where((element) => element['blockedUserDetail'] != null)
            .map((e) => e['blockedUserDetail'])
            .toList();

        // resultCallback(
        //     List<User>.from(items.map((x) => User.fromJson(x))),
        //     APIMetaData.fromJson(result.data['blockedUser']['_meta']));

        resultCallback(List<User>.from(items.map((x) => User.fromJson(x))),
            APIMetaData.fromJson(Safe.map(result.data['blockedUser']['_meta'])));
      }
    });
  }

  static getFollowerUsers(
      {required int? userId,
      int page = 1,
      required Function(List<User>, APIMetaData) resultCallback}) async {
    //

    var url =
        '${NetworkConstantsUtil.followers}${userId ?? AuthServices.currentUser!.id}&page=$page';

    ApiWrapper().getApi(url: url).then((result) {
      if (result?.success == true) {
        var items = (Safe.list(result!.data['follower']['items']))
            .map((e) => e['followerUserDetail'])
            .toList();
        resultCallback(List<User>.from(items.map((x) => User.fromJson(x))),
            APIMetaData.fromJson(Safe.map(result.data['follower']['_meta'])));
      }
    });
  }

  static getFollowingUsers(
      {int? userId,
      int page = 1,
      required Function(List<User>, APIMetaData) resultCallback}) async {
    //

    var url =
        '${NetworkConstantsUtil.following}${userId ?? AuthServices.currentUser!.id}&page=$page';

    ApiWrapper().getApi(url: url).then((result) {
      if (result?.success == true) {
        var items = (Safe.list(result!.data['following']['items']))
            .map((e) => e['followingUserDetail'])
            .toList();
        resultCallback(List<User>.from(items.map((x) => User.fromJson(x))),
            APIMetaData.fromJson(Safe.map(result.data['following']['_meta'])));
      }
    });
  }
}
