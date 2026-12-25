

import '../../social/helper/imports/common_import.dart';
import '../model/channelsectionmodel.dart';
import '../webservice/apiservices.dart';

class ChannelSectionController extends GetxController {
  var channelSectionModel = ChannelSectionModel().obs; // Observable ChannelSectionModel
  var loading = false.obs; // Observable for loading state
  var cBannerIndex = 0.obs; // Observable for banner index

  @override
  void onInit() {
    super.onInit();
    getChannelSection(); // Fetch channel section when the controller is initialized
  }

  Future<void> getChannelSection() async {
    loading.value = true; // Set loading to true
    channelSectionModel.value = await ApiService().channelSectionList(); // Fetch data from API
    debugPrint("getChannelSection status :==> ${channelSectionModel.value.status}");
    debugPrint("getChannelSection message :==> ${channelSectionModel.value.message}");
    loading.value = false; // Set loading to false
  }

  void setCurrentBanner(int index) {
    cBannerIndex.value = index; // Update the current banner index
  }

  void updatePremiumPurchase() {
    if (channelSectionModel.value.result != null) {
      for (var i = 0; i < (channelSectionModel.value.liveUrl?.length ?? 0); i++) {
        channelSectionModel.value.liveUrl?[i].isBuy = 1; // Update purchase status
      }
    }
  }

  void clearController() {
    debugPrint("<================ clearProvider ================>");
    channelSectionModel.value = ChannelSectionModel(); // Reset channelSectionModel
  }
}
