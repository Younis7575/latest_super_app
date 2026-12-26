// ignore_for_file: must_be_immutable

import 'package:fuodz/constants/api.dart';
import 'package:fuodz/constants/app_colors.dart';
import 'package:fuodz/constants/ui_data/custom_outline.dart';
import 'package:fuodz/constants/ui_data/ui_bg.dart';
import 'package:fuodz/constants/ui_data/custom_outline.dart';
import 'package:fuodz/constants/ui_data/custom_outline.dart';
import 'package:fuodz/constants/ui_data/ui_color.dart';
import 'package:fuodz/fundraising/backend/utils/custom_loading_api.dart';
import 'package:flutter/material.dart';
import 'package:fuodz/fundraising/controller/drawer/event_details_controller.dart';
import 'package:fuodz/fundraising/views/screens/drawer/events/events_details_screen.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:fuodz/fundraising/controller/drawer/event_controller.dart';
import 'package:fuodz/fundraising/utils/custom_color.dart';
import 'package:fuodz/fundraising/utils/custom_style.dart';
import 'package:fuodz/fundraising/utils/dimensions.dart';
import 'package:fuodz/fundraising/utils/size.dart';
import 'package:fuodz/fundraising/utils/strings.dart';
import 'package:fuodz/fundraising/widgets/events/events_widget.dart';
import 'package:fuodz/fundraising/widgets/others/custom_appbar.dart';
import 'package:intl/intl.dart';
 

class EventsScreen extends StatelessWidget {
  EventsScreen({Key? key}) : super(key: key);
  final controller = Get.put(EventsController());
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: PaintColor.bgColor,
      appBar: CustomAppBar(centerTitle: true, Strings.events),
      body:  
          Obx(
            () => controller.isLoading
                ? CustomLoadingAPI()
                : _bodyWidget(context),
          ),
        
    );
  }

  _bodyWidget(BuildContext context) {
    return ListView(
      physics: const BouncingScrollPhysics(),
      children: [
        _eventsWidget(context),
        // _recentPostWidget(context),
        _bottomWidget(context),
      ],
    );
  }

  _eventsWidget(BuildContext context) {
    var data = controller.eventModel.data.categories;
    return SizedBox(
      height: MediaQuery.of(context).size.height * 0.1,
      width: MediaQuery.of(context).size.height * 0.7,
      child: ListView.builder(
          scrollDirection: Axis.horizontal,
          physics: const BouncingScrollPhysics(),
          itemCount: data.length,
          itemBuilder: (context, index) {
            return _events(
                title: data[index].name, id: data[index].id.toString());
          }),
    );
  }

  _events({required String title, required id}) {
    return InkWell(
      onTap: () {
        if (id == controller.id.value) {
          controller.updateCategoryId('0');
        } else {
          controller.updateCategoryId(id);
        }
      },
      child: Padding(
        padding: const EdgeInsets.all(8.0),
        child: CustomOutline(
          child: Container(
            margin: EdgeInsets.only(left: Dimensions.marginSize * 0.5),
            height: Dimensions.heightSize * 7,
            width: 250,
            alignment: Alignment.center,
            padding: const EdgeInsets.symmetric(
              vertical: 13,
              horizontal: 20,
            ),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.zero, 
            ),
            child: Text(
              title,
              maxLines: 1,
              style: TextStyle(
                color: AppColor.primaryColor,
                fontSize: Dimensions.largeTextSize,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
        ),
      ),
    );
  }

  _recentPostWidget(BuildContext context) {
    var data = controller.eventModel.data.recentEvents.events;
    var imgPath = controller.eventModel.data.recentEvents.imagePath;
    return Column(
      crossAxisAlignment: crossStart,
      children: [
        Padding(
          padding: EdgeInsets.only(
            left: 20,
            right: Dimensions.defaultPaddingSize * 0.3,
            bottom: Dimensions.defaultPaddingSize * 0.2,
            top: Dimensions.defaultPaddingSize * 0.3,
          ),
          child: Text(Strings.recentPosts,
              style: TextStyle(color: Theme.of(context).textTheme.bodyMedium!.color)
              ),
        ),
        SizedBox(
          height: MediaQuery.of(context).size.height * 0.13,
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            physics: const BouncingScrollPhysics(),
            itemCount: data.length,
            itemBuilder: (BuildContext context, int index) {
              return _recentPost(
                img:
                    "${Api.baseUrl}/$imgPath/${data[index].image}",
                title: data[index].title,
                date: DateFormat("d MMM")
                    .format(data[index].createdAt)
                    .toString(),
                year: DateFormat.y().format(data[index].createdAt).toString(),
              );
            },
          ),
        ),
      ],
    );
  }

  _recentPost(
      {required String img,
      required String title,
      required String date,
      required String year}) {
    return Padding(
      padding: const EdgeInsets.all(8.0),
      child: CustomOutline(
        child: Container(
        
          height: 182,
          width: 340,
          alignment: Alignment.center,
          margin: const EdgeInsets.all(5),
          padding: const EdgeInsets.all(5),
          decoration: BoxDecoration(
            // color: Colors.amber,
            borderRadius: BorderRadius.zero,
          ),
          child: Row(
            crossAxisAlignment: crossCenter,
            mainAxisAlignment: mainCenter,
            children: [
              Expanded(
                flex: 1,
                child: ClipRRect(
                  borderRadius: BorderRadius.zero,
                  child: Container(
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.zero,
                      image: DecorationImage(
                        image: NetworkImage(img),
                        fit: BoxFit.cover,
                      ),
                    ),
                  ),
                ),
              ),
              addHorizontalSpace(Dimensions.widthSize),
              Expanded(
                flex: 2,
                child: Column(
                  mainAxisAlignment: mainCenter,
                  crossAxisAlignment: crossStart,
                  children: [
                    Text(title,
                        maxLines: 2,
                        textAlign: TextAlign.start,
                        style: TextStyle(color: AppColor.primaryColor)),
                    addVerticalSpace(Dimensions.heightSize * 0.5),
                    Text(
                      "$date, $year",
                      textAlign: TextAlign.start,
                      style: CustomStyle.defaultSubTitleStyle,
                    ),
                  ],
                ),
              )
            ],
          ),
        ),
      ),
    );
  }

  _bottomWidget(BuildContext context) {
    var data = controller.eventModel.data.events.events;
    var imgPath = controller.eventModel.data.events.imagePath;
    return Padding(
      padding: EdgeInsets.only(top: Dimensions.defaultPaddingSize * 0.5),
      child: SizedBox(
        height: MediaQuery.of(context).size.height * 0.36,
        width: MediaQuery.of(context).size.width * 0.88,
        child: ListView.builder(
          scrollDirection: Axis.horizontal,
          physics: const BouncingScrollPhysics(),
          itemCount: data.length,
          itemBuilder: (BuildContext context, int index) {
            return EventsWidget(
              onTap: () {
                controller.id.value = controller
                    .eventModel.data.events.events[index].id
                    .toString();
                Get.to(() => EventsDetailsScreen());
                Get.put(() => EventDetailsController());
              },
              img:
                  "${Api.baseUrl}/$imgPath/${data[index].image}",
              tag: '',
              title: data[index].title,
              details: (data[index].details).length > 34
                  ? data[index].details.substring(0, 34) + "…"
                  : data[index].details,
              date:
                  DateFormat("d MMM").format(data[index].createdAt).toString(),
              year: DateFormat.y().format(data[index].createdAt).toString(),
            );
          },
        ),
      ),
    );
  }
}
