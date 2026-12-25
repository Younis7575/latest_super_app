import 'package:get/get.dart';
import 'package:fuodz/fitness/models/blog_response.dart';
import 'package:fuodz/fitness/network/rest_api.dart';

class ViewAllBlogController extends GetxController {
  var mBlogList = <BlogModel>[].obs;
  var page = 1.obs;
  var numPage = 0.obs;
  var isLoading = false.obs;
  var isLastPage = false.obs;

  final bool isFeatured;

  ViewAllBlogController(this.isFeatured);

  @override
  void onInit() {
    super.onInit();
    fetchBlogData();

    // ScrollController is managed in the widget
  }

  Future<void> fetchBlogData() async {
    isLoading.value = true; // Start loading
    try {
      var response = await getBlogApi(isFeatured ? "yes" : "no", page: page.value);
      numPage.value = response.pagination!.totalPages!;
      isLastPage.value = false;

      if (page.value == 1) {
        mBlogList.clear();
      }

      mBlogList.addAll(response.data!);
    } catch (e) {
      isLastPage.value = true;
    } finally {
      isLoading.value = false;
    }
  }

  void loadMoreBlogs() {
    if (!isLastPage.value && !isLoading.value) {
      page.value++;
      fetchBlogData();
    }
  }
}
