import 'package:fuodz/social/apiHandler/apis/club_api.dart';
import 'package:fuodz/social/apiHandler/apis/users_api.dart';
import 'package:get/get.dart';
import 'package:fuodz/services/auth.service.dart';
import 'package:fuodz/client/models/user.dart';
import 'package:fuodz/social/helper/list_extension.dart';

class InviteFriendsToClubController extends GetxController {
  RxList<User> following = <User>[].obs;
  RxList<User> selectedFriends = <User>[].obs;
  String searchText = '';

  RxBool isLoading = true.obs;
  int page = 1;
  bool canLoadMore = true;

  clear() {
    page = 1;
    canLoadMore = true;
    isLoading.value = false;

    following.value = [];
  }

  getFollowingUsers() {
    if (canLoadMore) {
      isLoading.value = true;
      UsersApi.getFollowingUsers(
          page: page,
          userId: AuthServices.currentUser!.id,
          resultCallback: (result, metadata) {
            isLoading.value = false;
            following.addAll(result);
            following.unique((e) => e.id);

            page += 1;
            canLoadMore = result.length >= metadata.perPage;

            update();
          });
    }
  }

  sendClubJoinInvite(int clubId) {
    if (selectedFriends.isNotEmpty) {
      ClubApi.sendClubInvite(
          clubId: clubId,
          userIds:
              selectedFriends.map((element) => element.id).toList().join(','),
          message: '');
      Get.back();
    }
  }

  searchTextChanged(String text) {
    searchText = text;
  }

  selectFriend(User user) {
    if (selectedFriends.contains(user)) {
      selectedFriends.remove(user);
    } else {
      selectedFriends.add(user);
    }
    update();
  }
}
