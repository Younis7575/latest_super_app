

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../betting/app/data/models/response/profile_model.dart';
import '../model/successmodel.dart';
import '../model/threadslistmodel.dart';
import '../utils/constant.dart';
import '../webservice/apiservices.dart';
  import 'package:fuodz/spotify/model/threadslistmodel.dart' as podcast;

class ProfileController extends GetxController {
  var profileModel = ProfileModel().obs;
  var otherUserProfileModel = ProfileModel().obs;
  var uploadImgModel = SuccessModel().obs;
  var deleteThreadsModel = SuccessModel().obs;
  var successModel = SuccessModel().obs;
  var threadByUserModel = ThreadsListModel().obs;
  var threadByUserList = <podcast.Result>[].obs;

  var totalRows = 0.obs;
  var totalPage = 0.obs;
  var currentPage = 0.obs;
  var isMorePage = true.obs;

  var loadMore = false.obs;
  var loading = false.obs;
  var loadingUpdate = false.obs;
  var threadLoading = false.obs;

  void setLoading(bool isLoading) {
    loading.value = isLoading;
    threadLoading.value = isLoading;
  }

  Future<void> getProfile(BuildContext context) async {
    debugPrint("getProfile userID :==> ${Constant.userID}");

    loading.value = true;
    profileModel.value = (await ApiService().profile()) as ProfileModel;
    debugPrint("get_profile status :==> ${profileModel.value.status}");
    debugPrint("get_profile message :==> ${profileModel.value.message}");
    debugPrint("get_profile message :==> ${profileModel.value.toJson()}");
    loading.value = false;
  }

  Future<void> getOtherProfile(String userID) async {
    loading.value = true;
    otherUserProfileModel.value =
        (await ApiService().getUserProfile(userID)) as ProfileModel;
    debugPrint(
        "otheruserprofilemodel status :==> ${otherUserProfileModel.value.status}");
    debugPrint(
        "otheruserprofilemodel message :==> ${otherUserProfileModel.value.message}");
    loading.value = false;
  }

  Future<void> getDeleteThreads(String threadsID) async {
    loading.value = true;
    deleteThreadsModel.value = await ApiService().deleteThreads(threadsID);
    debugPrint(
        "deleteThreadsModel status :==> ${deleteThreadsModel.value.status}");
    debugPrint(
        "deleteThreadsModel message :==> ${deleteThreadsModel.value.message}");
    loading.value = false;
  }

  Future<void> getThreadsByUserList(String userID, int pageNo) async {
    threadLoading.value = true;
    threadByUserModel.value = await ApiService().threadbyuser(userID, pageNo);
    debugPrint(
        "threadbyusermodel status :==> ${threadByUserModel.value.status}");
    debugPrint(
        "threadbyusermodel message :==> ${threadByUserModel.value.message}");

    if (threadByUserModel.value.status == 200) {
      setPodcastPaginationData(
          threadByUserModel.value.totalRows,
          threadByUserModel.value.totalPage,
          threadByUserModel.value.currentPage,
          threadByUserModel.value.morePage);
      if (threadByUserModel.value.result != null &&
          (threadByUserModel.value.result?.length ?? 0) > 0) {
        threadByUserList.addAll(threadByUserModel.value.result ?? []);
        final Map<int, podcast.Result> postMap = {};
        threadByUserList.forEach((item) {
          postMap[item.id ?? 0] = item;
        });
        threadByUserList.assignAll(postMap.values.toList());
        setLoadMore(false);
      }
    }
    threadLoading.value = false;
  }

  void setLoadMore(bool loadMore) {
    this.loadMore.value = loadMore;
  }

  void setPodcastPaginationData(
      int? totalRows, int? totalPage, int? currentPage, bool? isMorePage) {
    this.currentPage.value = currentPage ?? 0;
    this.totalRows.value = totalRows ?? 0;
    this.totalPage.value = totalPage ?? 0;
    this.isMorePage.value = isMorePage ?? false;
  }

  Future<void> getUpdateProfile(
    String fullName,
    String email,
    String mobileNumber,
    String aboutMe,
    String profileFrontImg,
  ) async {
    debugPrint("getUpdateProfile userID :==> ${Constant.userID}");

    loading.value = true;
    successModel.value = await ApiService().updateProfile(
      fullName,
      email,
      mobileNumber,
      aboutMe,
      profileFrontImg,
    );
    debugPrint("update_profile status :===> ${successModel.value.status}");
    debugPrint("update_profile message :==> ${successModel.value.message}");
    loading.value = false;
  }

  Future<void> getImageUpload(dynamic profileImg) async {
    debugPrint("getImageUpload userID :==> ${Constant.userID}");
    debugPrint("getImageUpload profileImg :==> ${profileImg.toString()}");

    loading.value = true;
    uploadImgModel.value = await ApiService().imageUpload(profileImg);
    debugPrint("image_upload status :==> ${uploadImgModel.value.status}");
    debugPrint("image_upload message :==> ${uploadImgModel.value.message}");
    loading.value = false;
  }

  Future<void> getUpdateDataForPayment(
      String fullName, String email, String mobileNumber) async {
    debugPrint("getUpdateDataForPayment fullname :==> $fullName");
    debugPrint("getUpdateDataForPayment email :=====> $email");
    debugPrint("getUpdateDataForPayment mobile :====> $mobileNumber");

    loadingUpdate.value = true;
    successModel.value =
        await ApiService().updateDataForPayment(fullName, email, mobileNumber);
    debugPrint(
        "getUpdateDataForPayment status :==> ${successModel.value.status}");
    debugPrint(
        "getUpdateDataForPayment message :==> ${successModel.value.message}");
    loadingUpdate.value = false;
  }

  void setUpdateLoading(bool isLoading) {
    loadingUpdate.value = isLoading;
  }

  void clearProvider() {
    profileModel.value = ProfileModel();
    successModel.value = SuccessModel();
    uploadImgModel.value = SuccessModel();
    threadByUserList.clear();
    loading.value = false;
    currentPage.value = 0;
    totalPage.value = 0;
  }
}
