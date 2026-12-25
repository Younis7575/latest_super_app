// ignore_for_file: must_be_immutable
import 'package:fuodz/constants/ui_data/cut_card.dart';
import 'package:fuodz/constants/ui_data/custom_outline.dart';
import 'package:fuodz/constants/ui_data/rectangle_card.dart';
import 'package:fuodz/constants/ui_data/square_card.dart';
import 'package:fuodz/constants/ui_data/ui_bg.dart';
import 'package:fuodz/constants/ui_data/ui_color.dart';
import 'package:fuodz/fundraising/backend/utils/custom_loading_api.dart';
import 'package:flutter/material.dart';
import 'package:flutter_html/flutter_html.dart';
import 'package:fuodz/fundraising/views/screens/donate_process/donate_now_screen.dart';
import 'package:get/get.dart';
import 'package:fuodz/fundraising/controller/campaigns_details_controller.dart';
import 'package:fuodz/fundraising/utils/custom_color.dart';
import 'package:fuodz/fundraising/utils/dimensions.dart';
import 'package:fuodz/fundraising/utils/size.dart';
import 'package:fuodz/fundraising/utils/strings.dart';
import 'package:fuodz/fundraising/widgets/buttons/primary_button_widget.dart';
import 'package:fuodz/fundraising/widgets/dashboard/donate_widgets.dart';
import 'package:fuodz/fundraising/widgets/others/custom_appbar.dart';

class CampaignsDetailsScreen extends StatelessWidget {
  CampaignsDetailsScreen({Key? key}) : super(key: key);
  final controller = Get.put(CampaigngDetailsController());

  final donateList = Get.arguments;
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: PaintColor.bgColor,
      appBar: CustomAppBar(Strings.campaignDetails),
      body:  
          Obx(
            () => controller.isLoading ? CustomLoadingAPI() : _bodyWidget(context),
          ),
       
    );
  }

  _bodyWidget(BuildContext context) {
    var data = controller.campaignDetailsModel.data.campaign;
    return Obx(() => SizedBox(
          height: 1853,
          child: ListView(
            physics: BouncingScrollPhysics(),
            children: [
              Padding(
                padding: const EdgeInsets.all(8.0),
                child: CutCard(
                  painter: RectangleCard(),
                  child: Container(
                    width: 340,
                    margin: const EdgeInsets.all(10),
                    padding: EdgeInsets.symmetric(
                        vertical: Dimensions.defaultPaddingSize * 0.5),
                    decoration: BoxDecoration(
                      // border: Border.all(
                      //     color: CustomColor.secondaryColor.withOpacity(0.50)),
                      // borderRadius: BorderRadius.circular(Dimensions.radius * 1.5),
                    ),
                    child: Column(
                      children: [
                        // marginWidget(
                        //   child: topImageWidget(
                        //     context,
                        //     "https://sohag.appdevs.net/fuodz/fundraising/$imgPath/${data.image}",
                        //     Strings.life,
                        //   ),
                        // ),
                        Column(
                          children: [
                            marginWidget(
                              child: titleAndSubtitleWidget(
                                context,
                                title: data.title,
                                subTitle: data.desc,
                                subtile: false,
                              ),
                            ),
                            marginWidget(
                              child: ourGoalWidget(
                                context,
                                double.parse(
                                  data.ourGoal,
                                ),
                                double.parse(
                                  data.raised,
                                ),
                              ),
                            ),
                            marginWidget(
                              child: Divider(
                                  thickness: 1.5,
                                  color:
                                      CustomColor.secondaryColor.withOpacity(0.50)),
                            ),
                            _campaignDescriptionWidget(context),
                            _donateNowButton()
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ));
  }

  _campaignDescriptionWidget(BuildContext context) {
    var data = controller.campaignDetailsModel.data.campaign;
    return Column(
      crossAxisAlignment: crossStart,
      children: [
        Html(
          data: data.desc,
        ),
      ],
    );
  }

  marginWidget({child}) {
    return Container(
      margin:
          EdgeInsets.symmetric(horizontal: Dimensions.defaultPaddingSize * 0.5),
      child: child,
    );
  }

  _donateNowButton() {
    return marginWidget(
      child: Padding(
        padding: EdgeInsets.only(
            top: controller.isViewMore.value
                ? 0
                : Dimensions.defaultPaddingSize * 1.5),
        child: PrimaryButtonWidget(
          text: Strings.donateNow,
          onPressed: () {
            Get.to(() => DonateNowScreen());
          },
        ),
      ),
    );
  }
}
