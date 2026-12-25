import 'package:get/get.dart';
import 'package:fuodz/fitness/models/graph_response.dart';
import 'package:fuodz/fitness/network/rest_api.dart';

class ProgressDetailController extends GetxController {
  var mGraphModel = Rxn<GraphResponse>();
  var isLoading = false.obs;
  var page = 1;
  var numPage = 1.obs;
  var isLastPage = false.obs;

  final String? mType;

  ProgressDetailController(this.mType);

  @override
  void onInit() {
    super.onInit();
    init();
  }

  void init({bool isFilter = false, String? isFilterType}) async {
    isLoading(true);
    try {
      GraphResponse response = await getProgressApi(mType, isFilter: isFilter, isFilterType: isFilterType);
      mGraphModel.value = response;
      numPage.value = response.pagination?.totalPages ?? 1;
      isLastPage(false);
    } catch (e) {
      print('Error loading data: $e');
    } finally {
      isLoading(false);
    }
  }

  void loadMore() async {
    if (page < numPage.value && !isLoading.value) {
      page++;
      init();
    }
  }
}
