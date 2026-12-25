import 'package:fuodz/E-School/data/repositories/settingsRepository.dart';
import 'package:get/get.dart';

class NotificationSettingsController extends GetxController {
  final SettingsRepository _settingsRepository;

  // Reactive property to hold the notification setting state
  var allowNotifications = false.obs;

  NotificationSettingsController(this._settingsRepository) {
    // Initialize the allowNotifications variable from the repository
    allowNotifications.value = _settingsRepository.getAllowNotification();
  }

  void changeLanguage(bool value) {
    // Update the repository and the reactive property
    _settingsRepository.setAllowNotification(value);
    allowNotifications.value = value;
  }
}
