
import 'package:flutter/material.dart';
import 'package:fuodz/spotify/utils/sharedpre.dart';
import 'package:get/get.dart';

import '../model/genresmodel.dart';
import '../model/langaugemodel.dart';
import '../model/sectiontypemodel.dart';
import '../model/successmodel.dart';
import '../webservice/apiservices.dart';

class FindController extends GetxController {
  var successModel = SuccessModel().obs;
  var sectionTypeModel = SectionTypeModel().obs;
  var langaugeModel = LangaugeModel().obs;
  var genresModel = GenresModel().obs;

  var loading = false.obs;
  var isGenSeeMore = true.obs;
  var isLangSeeMore = true.obs;
  var setLanguageSize = 5.obs;
  var setGenresSize = 5.obs;

  SharedPre sharePref = SharedPre();

  void setLoading(bool isLoading) {
    loading.value = isLoading;
  }

  Future<void> getSectionType() async {
    setLoading(true);
    sectionTypeModel.value = await ApiService().sectionType();
    debugPrint("get_type status :==> ${sectionTypeModel.value.status}");
    debugPrint("get_type message :==> ${sectionTypeModel.value.message}");
    setLoading(false);
  }

  Future<void> getGenres() async {
    setLoading(true);
    genresModel.value = await ApiService().genres();
    debugPrint("get_category status :==> ${genresModel.value.status}");
    debugPrint("get_category message :==> ${genresModel.value.message}");
    setLoading(false);
  }

  Future<void> getLanguage() async {
    setLoading(true);
    langaugeModel.value = await ApiService().language();
    debugPrint("get_language status :==> ${langaugeModel.value.status}");
    debugPrint("get_language message :==> ${langaugeModel.value.message}");
    setLoading(false);
  }

  void setLanguageListSize(int setNewSize) {
    setLanguageSize.value = setNewSize;
  }

  void setGenresListSize(int setNewSize) {
    setGenresSize.value = setNewSize;
  }

  void setLangSeeMore(bool isVisible) {
    isLangSeeMore.value = isVisible;
  }

  void setGenSeeMore(bool isVisible) {
    isGenSeeMore.value = isVisible;
  }

  void clearController() {
    debugPrint("============ clearProvider ============");
    successModel.value = SuccessModel();
    sectionTypeModel.value = SectionTypeModel();
    langaugeModel.value = LangaugeModel();
    genresModel.value = GenresModel();

    isGenSeeMore.value = true;
    isLangSeeMore.value = true;
    setLanguageSize.value = 5;
    setGenresSize.value = 5;
  }
}
