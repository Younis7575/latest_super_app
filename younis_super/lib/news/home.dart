import 'package:flutter/material.dart';
import 'package:fuodz/constants/app_colors.dart';
import 'package:fuodz/constants/ui_data/ui_bg.dart';
import 'package:fuodz/constants/ui_data/ui_color.dart';
import 'package:fuodz/news/news_controller.dart';
import 'package:fuodz/news/pages/newLayoutDrawer.dart';
import 'package:get/get.dart';

class NewsHomeScreen extends StatefulWidget {
  @override
  _NewsHomeScreenState createState() => _NewsHomeScreenState();
}

class _NewsHomeScreenState extends State<NewsHomeScreen> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
       backgroundColor: PaintColor.bgColor,
      appBar: AppBar(
        backgroundColor: PaintColor.appBarColor,
        centerTitle: true,
        title: Text(
          "News",
          style: TextStyle(color: Theme.of(context).textTheme.bodyLarge!.color),
        ),
      ),
      body: GetBuilder<NewsController>(builder: (controller) {
        return controller.isLoading
            ? Column(
                children: <Widget>[
                  Center(
                      heightFactor: 15,
                      child: CircularProgressIndicator(
                          backgroundColor: AppColor.primaryColor)),
                ],
              )
            : ListView.builder(
                itemCount: controller.news.value.topNews?.length ?? 0,
                itemBuilder: (BuildContext context, index) {
                  return Column(children: [
                    for (final item in (controller.news.value.topNews![index].news ?? []).take(6)) ...[
                      NewsLayoutDrawer(item)
                    ]
                  ]);
                },
              );
      }),
    );
  }
}
