import 'package:flutter/material.dart';
import 'package:fuodz/constants/app_colors.dart';
import 'package:fuodz/constants/ui_data/custom_elevated_button.dart';
import 'package:get/get.dart';
import 'package:fuodz/betting/app/routes/app_pages.dart';
import '../../../../../constants/app_text_styles.dart';
import '../../../../utils/bet_comment_widget.dart';
import '../controllers/bet_comment_sc_controller.dart';

class BetCommentScreenView extends GetView<BetCommentScreenController> {
  const BetCommentScreenView({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Scaffold(
        bottomNavigationBar: Container(
          child: Padding(
            padding: const EdgeInsets.all(20.0),
            child: SuperButton(
                      title: 'Write A Comment', 
                      onPressed: () { Get.toNamed(Routes.CREATE_BET_COMMENT_SCREEN); },
                      ), 
          ),
        ),
        body: SingleChildScrollView(
          child: Column(
            children: [
              Container(
                width: Get.width,
                padding: const EdgeInsets.all(20.0),
                decoration: BoxDecoration(

                  color: Theme.of(context).textTheme.bodyLarge!.color,
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    InkWell(
                      onTap: () => Get.back(),
                      child: Icon(
                        Icons.arrow_back,
                        color: AppColor.shimmerBaseColor
                      ),
                    ),
                    Text(
                      'Comments',
                      style: AppTextStyle.head1TextStyle(context)
                    ),
                    Icon(
                      Icons.search,
                      color: AppColor.shimmerBaseColor
                    ),
                  ],
                ),
              ),
              Column(
                children: [
                  Padding(
                    padding: const EdgeInsets.all(10.0),
                    child: Row(
                      children: [
                        Text(
                          'Total 27 Comments',
                          style: AppTextStyle.head7TextStyle(context),
                        ),
                      ],
                    ),
                  ),
                  ListView.builder(
                      padding: EdgeInsets.zero,
                      itemCount: 10,
                      physics: const NeverScrollableScrollPhysics(),
                      shrinkWrap: true,
                      itemBuilder: (_, i) {
                        return const BetCommentWidget();
                      }),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
