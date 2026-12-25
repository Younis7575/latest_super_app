import 'package:flutter/material.dart';
import 'package:fuodz/constants/app_colors.dart';
import 'package:get/get.dart';
import '../../../../../constants/app_text_styles.dart';
import '../controllers/bet_partcontroller.dart';


class BetParticipantListScreenView
    extends GetView<BetParticipantListScreenController> {
  const BetParticipantListScreenView({Key? key}) : super(key: key);
  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Scaffold(
        body: SingleChildScrollView(
          child: Column(
            children: [
              Container(
                width: Get.width,
                padding: const EdgeInsets.all(20.0),
                decoration: BoxDecoration(
                  color: Theme.of(context).primaryColor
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
                      'Participated',
                      style: AppTextStyle.head2TextStyle(context),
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
                          'Total 80 Participated',
                          style: AppTextStyle.head3TextStyle(context),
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
                        return Container(
                          margin: const EdgeInsets.all(10.0),
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(10.0),
                            color: Theme.of(context).cardColor
                          ),
                          child: ListTile(
                            leading: CircleAvatar(
                              backgroundColor: Theme.of(context).cardColor,
                              // backgroundImage:
                              //     AssetImage(ImageLocations.personImage),
                            ),
                            title: Text(
                              'Kristin Watson',
                              style: AppTextStyle.head3TextStyle(context),
                            ),
                            subtitle: Text(
                              '29 mins ago',
                              style: AppTextStyle.head3TextStyle(context),
                            ),
                            trailing: Text(
                              '\$120',
                              style: AppTextStyle.head6TextStyle(context),
                            ),
                          ),
                        );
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
