import 'package:fuodz/zocdoc/en.dart';
import 'package:fuodz/zocdoc/modals/SpecialityClass.dart';
import 'package:get/get.dart';
import 'package:flutter/material.dart';
import 'dart:convert';
import 'package:http/http.dart'; 

class SpecialityController extends GetxController {
  SpecialityClass? specialityClass;
  var isLoading = true.obs;
  var isErrorInLoading = false.obs;
  var isLoadingMore = false.obs;
  ScrollController scrollController = ScrollController();
  var list = <Speciality>[].obs;
  String? nextUrl = "";

  @override
  void onInit() {
    super.onInit();
    getSpeciality();
    scrollController.addListener(() {
      if (scrollController.position.pixels ==
          scrollController.position.maxScrollExtent) {
        if (nextUrl != null && !isLoadingMore.value) {
          loadMore();
        }
      }
    });
  }

  getSpeciality() async {
    isLoading.value = true;
    try {
      final response = await get(Uri.parse("$SERVER_ADDRESS/getspeciality"));
      if (response.statusCode == 200) {
        final jsonResponse = jsonDecode(response.body);
        specialityClass = SpecialityClass.fromJson(jsonResponse);
        list.addAll(specialityClass!.data!);
        nextUrl = null; // specialityClass.data.links.last.url;
        isLoading.value = false;
      } else {
        isErrorInLoading.value = true;
      }
    } catch (e) {
      isErrorInLoading.value = true;
    }
  }

  loadMore() async {
    if (nextUrl != null) {
      isLoadingMore.value = true;
      final response = await get(Uri.parse(nextUrl!));
      if (response.statusCode == 200) {
        final jsonResponse = jsonDecode(response.body);
        specialityClass = SpecialityClass.fromJson(jsonResponse);
        nextUrl = jsonResponse["next_page_url"];
        list.addAll(specialityClass!.data!);
        isLoadingMore.value = false;
      }
    }
  }

  @override
  void onClose() {
    scrollController.dispose();
    super.onClose();
  }
}
