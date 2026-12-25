import 'package:flutter/material.dart';
import 'package:fuodz/constants/ui_data/ui_bg.dart';
import 'package:fuodz/constants/ui_data/ui_color.dart';
import 'package:get/get.dart';
import 'package:fuodz/banking/core/utils/dimensions.dart';
import 'package:fuodz/banking/core/utils/my_color.dart';
import 'package:fuodz/banking/data/controller/home/home_controller.dart';
import 'package:fuodz/banking/data/repo/home/home_repo.dart';
import 'package:fuodz/banking/data/services/api_service.dart';
import 'package:fuodz/banking/views/components/custom_loader.dart';
import 'package:fuodz/banking/views/components/no_data/no_data_found_screen.dart';
import 'package:fuodz/banking/views/screens/home/widget/home_screen_top.dart';
import 'package:shared_preferences/shared_preferences.dart';

class BankingHomeScreen extends StatefulWidget {
  const BankingHomeScreen({Key? key}) : super(key: key);

  @override
  State<BankingHomeScreen> createState() => _BankingHomeScreenState();
}

class _BankingHomeScreenState extends State<BankingHomeScreen> {
  @override
  void initState() {
    super.initState();
    getData();
  }

  getData() async {
    final sharedPreferences = await SharedPreferences.getInstance();
    Get.lazyPut(() => sharedPreferences, fenix: true);
    Get.put(ApiClient(sharedPreferences: Get.find()));
    Get.put(HomeRepo(apiClient: Get.find()));
    // Get.put(GeneralSettingRepo(apiClient: Get.find()));
    final controller = Get.put(BankingHomeController(
      repo: Get.find(),
    ));

    WidgetsBinding.instance.addPostFrameCallback((timeStamp) {
      controller.loadData();
    });
  }

  @override
  void dispose() {
    super.dispose();
  }

  final ScrollController scrollController = ScrollController();

  @override
  Widget build(BuildContext context) {
    return GetBuilder<BankingHomeController>(
      builder: (controller) => SafeArea(
        child: Scaffold(
          body: SizedBox(
            height: MediaQuery.of(context).size.height,
            width: MediaQuery.of(context).size.width,
            child: RefreshIndicator(
              color: MyColor.primaryColor,
              backgroundColor: MyColor.colorWhite,
              onRefresh: () async {
                await controller.loadData();
              },
              child: CustomScrollView(
                controller: scrollController,
                physics: const ClampingScrollPhysics(),
                slivers: [
                  SliverAppBar(
                    pinned: false,
                    elevation: 0,
                    automaticallyImplyLeading: false,
                    expandedHeight: 90,
                    flexibleSpace: FlexibleSpaceBar(
                      background: Container(
                        decoration: BoxDecoration(
                            color:
                                Theme.of(context).appBarTheme.backgroundColor,
                            borderRadius: BorderRadius.zero),
                        padding: const EdgeInsets.only(
                            left: Dimensions.space15,
                            right: Dimensions.space15,
                            top: Dimensions.space20),
                        child: const HomeScreenTop(),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
