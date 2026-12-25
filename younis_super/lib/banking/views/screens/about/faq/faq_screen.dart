import 'package:flutter/material.dart';
import 'package:fuodz/constants/ui_data/ui_bg.dart';
import 'package:get/get.dart';
import 'package:fuodz/banking/core/utils/dimensions.dart';
import 'package:fuodz/banking/core/utils/my_color.dart';
import 'package:fuodz/banking/core/utils/my_strings.dart';
import 'package:fuodz/banking/data/controller/faq_controller/faq_controller.dart';
import 'package:fuodz/banking/data/repo/faq_repo/faq_repo.dart';
import 'package:fuodz/banking/data/services/api_service.dart';
import 'package:fuodz/banking/views/components/appbar/custom_appbar.dart';
import 'package:fuodz/banking/views/components/custom_loader.dart';
import 'package:fuodz/banking/views/screens/about/faq/faq_widget.dart';

class FaqScreen extends StatefulWidget {
  const FaqScreen({Key? key}) : super(key: key);

  @override
  State<FaqScreen> createState() => _FaqScreenState();
}

class _FaqScreenState extends State<FaqScreen> {
  @override
  void initState() {
    Get.put(ApiClient(sharedPreferences: Get.find()));
    Get.put(FaqRepo(apiClient: Get.find()));
    final controller = Get.put(FaqController(faqRepo: Get.find()));
    super.initState();

    WidgetsBinding.instance.addPostFrameCallback((timeStamp) {
      controller.loadData();
    });
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Scaffold( 
          appBar: CustomAppBar(
              isShowBackBtn: true,
              title: MyStrings.faq.tr,
              bgColor: MyColor.getAppbarBgColor()),
          body:  
   GetBuilder<FaqController>(
              builder: (controller) => controller.isLoading
                  ? const CustomLoader()
                  : SingleChildScrollView(
                      padding: Dimensions.screenPaddingHV,
                      physics: const BouncingScrollPhysics(),
                      child: ListView.separated(
                        shrinkWrap: true,
                        scrollDirection: Axis.vertical,
                        physics: const NeverScrollableScrollPhysics(),
                        itemCount: controller.faqList.length,
                        separatorBuilder: (context, index) =>
                            const SizedBox(height: Dimensions.space10),
                        itemBuilder: (context, index) => FaqListItem(
                            answer:
                                (controller.faqList[index].dataValues?.answer ??
                                        '')
                                    .tr,
                            question:
                                (controller.faqList[index].dataValues?.question ??
                                        '')
                                    .tr,
                            index: index,
                            press: () {
                              controller.changeSelectedIndex(index);
                            },
                            selectedIndex: controller.selectedIndex),
                      ),
                    ),
            ),
         
          ),
    );
  }
}
