import 'package:get/get.dart';
import 'package:fuodz/fitness/models/progress_setting_model.dart';
import 'package:fuodz/fitness/extensions/LiveStream.dart';
import 'package:fuodz/fitness/utils/app_constants.dart';

class ProgressSettingController extends GetxController {
  // Reactive list of progress settings
  var mProgressList = <ProgressSettingModel>[].obs;

  @override
  void onInit() {
    super.onInit();
    // Initialize or fetch progress list data
    init();
  }

  // Initialize the progress list with data or fetch from an API
  void init() {
    // Example: You can fetch data from API here or initialize with dummy data
    // This is just an example data
    mProgressList.value = [
      ProgressSettingModel(id: 1, name: 'Weight', isEnable: true),
      ProgressSettingModel(id: 2, name: 'Heart Rate', isEnable: false),
      ProgressSettingModel(id: 3, name: 'Push Up', isEnable: true),
    ];
  }

  // Update a progress setting in the list (toggle logic)
  void updateProgress(ProgressSettingModel newSetting) {
    // Find the item in the list by id
    var index = mProgressList.indexWhere((element) => element.id == newSetting.id);

    if (index != -1) {
      // Update the item's 'isEnable' value by toggling it
      mProgressList[index].isEnable = newSetting.isEnable;
      // Notify LiveStream about the change if required
      LiveStream().emit(PROGRESS_SETTING);
    }
  }

  // Toggle the 'isEnable' field for a specific setting
  void toggleProgressSetting(int id) {
    var index = mProgressList.indexWhere((element) => element.id == id);

    if (index != -1) {
      // Toggle the isEnable field
      bool currentStatus = mProgressList[index].isEnable ?? false;
      mProgressList[index] = mProgressList[index] ;
      // Emit event via LiveStream to notify other parts of the app
      LiveStream().emit(PROGRESS_SETTING);
    }
  }
}
