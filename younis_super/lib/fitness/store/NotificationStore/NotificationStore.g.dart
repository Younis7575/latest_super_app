import 'package:fuodz/fitness/models/reminder_model.dart';
import 'package:get/get.dart';

class NotificationController extends GetxController {
  // Observable for the reminder list
  var mRemindList = <ReminderModel>[].obs;

  // Add a reminder
  Future<void> addToReminder(ReminderModel data) async {
    // Simulate a delay for async operation if needed
    await Future.delayed(Duration(milliseconds: 100));
    mRemindList.add(data); // Add the new reminder to the list
  }

  // Store notification data (implementation depends on your requirements)
  Future<void> storeNotificationData() async {
    // Your logic to store notification data goes here
    await Future.delayed(Duration(milliseconds: 100));
  }

  // Clear all reminders
  Future<void> clearReminder() async {
    // Simulate a delay for async operation if needed
    await Future.delayed(Duration(milliseconds: 100));
    mRemindList.clear(); // Clear the reminder list
  }

  // Remove a specific reminder
  Future<void> removeToReminder(ReminderModel data) async {
    // Simulate a delay for async operation if needed
    await Future.delayed(Duration(milliseconds: 100));
    mRemindList.remove(data); // Remove the reminder from the list
  }

  // Add multiple reminders
  void addAllReminderListItem(List<ReminderModel> reminderList) {
    mRemindList.addAll(reminderList); // Add all reminders to the list
  }
}
