import 'package:date_time_format/date_time_format.dart';
import 'package:flutter/material.dart';
import 'package:fuodz/constants/ui_data/ui_color.dart';
import 'package:get/get.dart';
import '../../../../../constants/app_colors.dart';
import '../controllers/news_details_controller.dart';

class NewsDetailsScreenView extends GetView<NewsDetailsScreenController> {
  NewsDetailsScreenView({Key? key}) : super(key: key);
  final logic = Get.find<NewsDetailsScreenController>();

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Scaffold(
        backgroundColor: PaintColor.bgColor,
        body: Obx(() {
          return  
              SingleChildScrollView(
                child: Column(
                  children: [
                    Container(
                      width: Get.width,
                      height: 300.0,
                      decoration: BoxDecoration(
                          image: DecorationImage(
                              image: NetworkImage(logic.news.value.imageUrl ?? ''),
                              fit: BoxFit.fill)),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Padding(
                            padding: const EdgeInsets.all(20.0),
                            child: InkWell(
                              onTap: () => Get.back(),
                              child: CircleAvatar(
                                backgroundColor: Theme.of(context).primaryColor,
                                radius: 20.0,
                                child: const Icon(Icons.arrow_back),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.all(20.0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            logic.news.value.title ?? '',
                           style: TextStyle(color: Theme.of(context).textTheme.bodyMedium!.color,),
                          ),
                          const SizedBox(
                            height: 10.0,
                          ),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Row(
                                children: [
                                  Icon(
                                    Icons.access_time_filled,
                                    color: Theme.of(context).brightness == Brightness.dark ? AppColor.shimmerBaseColor : Theme.of(context).primaryColor,
                                  ),
                                  const SizedBox(
                                    width: 6.0,
                                  ),
                                  Text(
                                    DateTimeFormat.format(
                                        DateTime.parse(
                                            logic.news.value.createdAt ?? ''),
                                        format: 'D, M j'),
                                    style: TextStyle(color: Theme.of(context).textTheme.bodyMedium!.color,),
                                  )
                                ],
                              ),
                            ],
                          ),
                          const SizedBox(
                            height: 10.0,
                          ),
                          Text(
                            logic.news.value.description ?? '',
                            maxLines: 500,
                           style: TextStyle(color: Theme.of(context).textTheme.bodyMedium!.color,),
                          )
                        ],
                      ),
                    ),
                  ],
                ),
              );
            
        }),
      ),
    );
  }
}
