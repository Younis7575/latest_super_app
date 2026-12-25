import 'package:fuodz/client/models/address.dart';
import 'package:fuodz/client/models/coordinates.dart';
import 'package:fuodz/client/models/address.dart';
import 'package:fuodz/client/models/coordinates.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:fuodz/fitness/models/blog_response.dart';
import 'package:fuodz/fitness/network/rest_api.dart';

class BlogController extends GetxController {
  var featuredBlogList = <BlogModel>[].obs;
  var otherBlogList = <BlogModel>[].obs;
  var searchBlogList = <BlogModel>[].obs;

  var isLoading = false.obs;
  var numPage = 0;
  var page = 1;
  var currentIndex = 0;
  var isLastPage = false;

  final TextEditingController searchController = TextEditingController();

  @override
  void onInit() {
    super.onInit();
    fetchBlogs();
    scrollListener();
    searchController.addListener(onSearchChanged);
  }

  void scrollListener() {
    // Implement scroll listener logic
  }

  void onSearchChanged() {
    // Call the search function here
    if (searchController.text.isNotEmpty) {
      fetchSearchBlogs();
    }
  }

  Future<void> fetchBlogs() async {
    isLoading.value = true;

    try {
      var featuredBlogs = await getBlogApi("yes");
      featuredBlogList.addAll(featuredBlogs.data!);

      var otherBlogs = await getBlogApi("no");
      numPage = otherBlogs.pagination!.totalPages!;
      isLastPage = false;

      if (page == 1) {
        otherBlogList.clear();
      }

      otherBlogList.addAll(otherBlogs.data!);
    } catch (e) {
      isLastPage = true;
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> fetchSearchBlogs() async {
    isLoading.value = true;

    try {
      var searchResults = await getSearchBlogApi(mSearch: searchController.text);
      numPage = searchResults.pagination!.totalPages!;
      searchBlogList.clear();
      searchBlogList.addAll(searchResults.data!);
    } catch (e) {
      // Handle error
    } finally {
      isLoading.value = false;
    }
  }
}
