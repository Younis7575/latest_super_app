import 'package:fuodz/fitness/models/blog_response.dart';
import 'package:get/get.dart';
import '../network/rest_api.dart';
import '../utils/app_common.dart';

class BlogDetailController extends GetxController {
  // Reactive variables
  var isLoading = false.obs;
  var mBlog = Rxn<BlogModel>();

  // Method to fetch blog details
  void fetchBlogDetails(Map req) async {
    isLoading.value = true;
    try {
      var response = await getBlogDetailApi(req);
      mBlog.value = response.data;
    } catch (e) {
      print(e);
      // showToast(e.toString()); // Handle error and show toast if necessary
    } finally {
      isLoading.value = false;
    }
  }
}
