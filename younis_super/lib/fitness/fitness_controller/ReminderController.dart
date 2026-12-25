import 'package:get/get.dart';
import 'package:fuodz/fitness/models/reminder_model.dart';
import 'package:awesome_notifications/awesome_notifications.dart';

class ReminderController extends GetxController {
  var mRemindList = <ReminderModel>[].obs;

  @override
  void onInit() {
    super.onInit();
    // Initialize or fetch the list of reminders
    init();
  }

  // Initialize or fetch reminders data
  void init() {
    // Add example data or fetch reminders from a local database/API here
    mRemindList.addAll([
      ReminderModel(id: 1, title: 'Morning Exercise', duration: '2023-10-06 08:00:00', week: '0', subTitle: 'Start the day fresh!'),
      ReminderModel(id: 2, title: 'Evening Yoga', duration: '2023-10-06 18:00:00', week: '2', subTitle: 'Relax and breathe.'),
    ]);
  }

  // Remove a reminder from the list and cancel the notification
  void removeReminder(ReminderModel reminder) {
    AwesomeNotifications().cancel(reminder.id!);
    mRemindList.remove(reminder);
  }
}
