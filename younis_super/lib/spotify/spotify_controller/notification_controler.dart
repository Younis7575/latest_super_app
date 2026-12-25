

import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../model/getnotificationmodel.dart';
import '../model/successmodel.dart';
import '../webservice/apiservices.dart';

class NotificationController extends GetxController {
  var getNotificationModel = GetNotificationModel().obs;
  var successModel = SuccessModel().obs;
  var position = 0.obs;
  var isNotification = false.obs;
  var readNotificationLoading = false.obs;

  var notificationList = <Result>[].obs;
  var loadMore = false.obs;
  var loading = false.obs;
  var totalRows = 0.obs;
  var totalPage = 0.obs;
  var currentPage = 0.obs;
  var isMorePage = false.obs;

  Future<void> getNotification(int pageNo) async {
    loading.value = true;
    getNotificationModel.value = await ApiService().notification(pageNo);

    if (getNotificationModel.value.status == 200) {
      setPaginationData(
        getNotificationModel.value.totalRows,
        getNotificationModel.value.totalPage,
        getNotificationModel.value.currentPage,
        getNotificationModel.value.morePage,
      );

      if (getNotificationModel.value.result != null &&
          (getNotificationModel.value.result?.length ?? 0) > 0) {
        debugPrint(
            "followingModel length :==> ${(getNotificationModel.value.result?.length ?? 0)}");
        debugPrint('Now on page ==========> ${currentPage.value}');

        for (var item in getNotificationModel.value.result!) {
          notificationList.add(item);
        }

        // Remove duplicates
        final Map<int, Result> postMap = {};
        notificationList.forEach((item) {
          postMap[item.id ?? 0] = item;
        });
        notificationList.value = postMap.values.toList();
        debugPrint(
            "followFollowingList length :==> ${(notificationList.length)}");
        setLoadMore(false);
      }
    }
    loading.value = false;
  }

  void setPaginationData(
      int? totalRows, int? totalPage, int? currentPage, bool? morePage) {
    this.totalRows.value = totalRows ?? 0;
    this.totalPage.value = totalPage ?? 0;
    this.currentPage.value = currentPage ?? 0;
    isMorePage.value = morePage ?? false;
  }

  void setLoadMore(bool loadMore) {
    this.loadMore.value = loadMore;
  }

  Future<void> getReadNotification(
      int index, int notificationId, bool isNotification) async {
    position.value = index;
    this.isNotification.value = isNotification;
    setReadNotificationLoading(true);
    successModel.value = await ApiService().readNotification(notificationId);
    setReadNotificationLoading(false);
    notificationList.removeAt(index);
  }

  void setReadNotificationLoading(bool isSending) {
    debugPrint("isSending ==> $isSending");
    readNotificationLoading.value = isSending;
  }

  void clearController() {
    getNotificationModel.value = GetNotificationModel();
    loading.value = false;
    position.value = 0;
    notificationList.clear();
    loadMore.value = false;
    totalRows.value = 0;
    totalPage.value = 0;
    currentPage.value = 0;
    isMorePage.value = false;
  }
}
