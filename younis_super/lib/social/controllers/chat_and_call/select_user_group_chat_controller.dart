import 'package:fuodz/client/models/user.dart';
import 'package:fuodz/social/apiHandler/apis/users_api.dart';
import 'package:get/get.dart';
import 'package:fuodz/social/helper/list_extension.dart';

class SelectUserForGroupChatController extends GetxController {
  RxList<User> friends = <User>[].obs;
  RxList<User> selectedFriends = <User>[].obs;

  int page = 1;
  bool canLoadMore = true;
  bool isLoading = false;

  String searchText = '';

  clear() {
    page = 1;
    canLoadMore = true;
    isLoading = false;
    selectedFriends.clear();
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

  getFriends() {
    if (canLoadMore) {
      isLoading = true;
      UsersApi.getFollowingUsers(
          page: page,
          resultCallback: (result, metadata) {
            isLoading = false;
            friends.addAll(result);
            friends.unique((e) => e.id);

            page += 1;
            canLoadMore = result.length >= metadata.perPage;

            update();
          });
    }
  }
}
