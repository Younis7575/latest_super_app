import 'package:get/get.dart';
import 'package:fuodz/E-School/data/repositories/systemInfoRepository.dart';

class AppSettingsController extends GetxController {
  final SystemRepository _systemRepository;
  var appSettingsResult = ''.obs;
  var isLoading = false.obs;
  var errorMessage = ''.obs;

  AppSettingsController(this._systemRepository);

  String get appSettings => appSettingsResult.value;

  Future<void> fetchAppSettings({required String type}) async {
    isLoading.value = true;
    errorMessage.value = '';
    try {
      final result = await _systemRepository.fetchSettings(type: type) ?? "";
      appSettingsResult.value = result;
    } catch (e) {
      errorMessage.value = e.toString();
    } finally {
      isLoading.value = false;
    }
  }
}
