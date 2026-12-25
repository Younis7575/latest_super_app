import 'package:get/get.dart';
import 'package:fuodz/fitness/models/notification_response.dart';
import 'package:fuodz/fitness/network/rest_api.dart';

class NotificationController extends GetxController {
  var isLoading = true.obs;
  var notificationList = <NotificationData>[].obs;

  @override
  void onInit() {
    super.onInit();
    fetchNotifications();
  }

  Future<void> fetchNotifications() async {
    isLoading(true);
    try {
      final response = await notificationApi();
      if (response.notificationData != null) {
        notificationList.value = response.notificationData!;
      }
    } catch (e) {
      // Handle error
    } finally {
      isLoading(false);
    }
  }

  Future<void> updateNotificationStatus(String id) async {
    await notificationStatusApi(id);
    fetchNotifications(); // Refresh notifications after updating
  }
}
