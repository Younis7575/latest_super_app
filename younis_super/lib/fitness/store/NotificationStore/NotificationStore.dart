import 'dart:convert';
import 'package:fuodz/fitness/extensions/system_utils.dart';
import 'package:get/get.dart';
import 'package:fuodz/fitness/extensions/shared_pref.dart';
import 'package:fuodz/fitness/models/reminder_model.dart';
import 'package:fuodz/fitness/utils/app_constants.dart';

class NotificationController extends GetxController {
  // Observable list for reminders
  var mRemindList = <ReminderModel>[].obs;

  // Add or remove reminder
  Future<void> addToReminder(ReminderModel data) async {
    if (mRemindList.any((element) => element.id == data.id)) {
      // Remove the reminder if it already exists
      mRemindList.removeWhere((element) => element.id == data.id);
    } else {
      // Add new reminder
      mRemindList.add(data);
    }
    await storeNotificationData(); // Update stored notification data
  }

  // Store notification data in shared preferences
  Future<void> storeNotificationData() async {
    // if (mRemindList.isNotEmpty) {
    //   await setValue(NOTIFICATION_DETAIL, jsonEncode(mRemindList));
    //   log(getStringAsync(NOTIFICATION_DETAIL)); // Log the stored data
    // } else {
    //   await setValue(NOTIFICATION_DETAIL, ''); // Clear if empty
    // }
  }

  // Clear all reminders
  Future<void> clearReminder() async {
    mRemindList.clear(); // Clear the observable list
    await storeNotificationData(); // Update stored notification data
  }

  // Add multiple reminders
  void addAllReminderListItem(List<ReminderModel> reminderList) {
    mRemindList.addAll(reminderList); // Add all reminders to the list
  }

  // Remove a specific reminder
  Future<void> removeToReminder(ReminderModel data) async {
    mRemindList.removeWhere((element) => element.id == data.id); // Remove the reminder
    await storeNotificationData(); // Update stored notification data
  }
}
