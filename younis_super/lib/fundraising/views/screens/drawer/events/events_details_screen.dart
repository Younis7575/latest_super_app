// import 'package:fuodz/constants/ui_data/ui_bg.dart';
// import 'package:fuodz/fundraising/backend/utils/custom_loading_api.dart';
// import 'package:flutter/material.dart';
// import 'package:get/get.dart';
// import 'package:fuodz/fundraising/controller/drawer/event_details_controller.dart';
// import 'package:fuodz/fundraising/utils/custom_color.dart';
// import 'package:fuodz/fundraising/utils/strings.dart';
// import 'package:fuodz/fundraising/widgets/events/event_details_widget.dart';
// import 'package:fuodz/fundraising/widgets/others/custom_appbar.dart';
// import 'package:intl/intl.dart';

// class EventsDetailsScreen extends StatelessWidget {
//   EventsDetailsScreen({Key? key}) : super(key: key);
//   final controller = Get.put(EventDetailsController());
//   // final EventDetailsController controller = Get.find<EventDetailsController>();

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       backgroundColor: PainColor.bgColor,
//       appBar: CustomAppBar(
//         centerTitle: true,
//         Strings.eventsDetails,
//       ),
//       body:  
//           // Obx(
//           //   () => controller.isLoading
//           //       ? CustomLoadingAPI()
//           //       : 
//                 _bodyWidget(context),
//           // ),
         
//     );
//   }

//   _bodyWidget(BuildContext context) {
//     return SingleChildScrollView(
//       child: _eventsWidget(context),
//     );
//   }

//   _eventsWidget(BuildContext context) {
//     var data = controller.eventDetailsModel!.data.event;
//     var imgPath = controller.eventDetailsModel!.data.imagePath;
//     return SizedBox(
//       height: MediaQuery.of(context).size.height * 1.7,
//       child: EventDetailsWidget(
//         img:
//             "https://sohag.appdevs.net/fuodz/fundraising/$imgPath/${data.image}",
//         tag: '',
//         title: data.title,
//         details: data.details,
//         date: DateFormat("d MMM").format(data.createdAt).toString(),
//         year: DateFormat.y().format(data.createdAt).toString(),
//       ),
//     );
//   }
// }




import 'package:fuodz/constants/api.dart';
import 'package:fuodz/constants/ui_data/ui_bg.dart';
import 'package:fuodz/constants/ui_data/ui_color.dart';
import 'package:fuodz/fundraising/backend/utils/custom_loading_api.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:fuodz/fundraising/controller/drawer/event_details_controller.dart';
import 'package:fuodz/fundraising/utils/custom_color.dart';
import 'package:fuodz/fundraising/utils/strings.dart';
import 'package:fuodz/fundraising/widgets/events/event_details_widget.dart';
import 'package:fuodz/fundraising/widgets/others/custom_appbar.dart';
import 'package:intl/intl.dart';

class EventsDetailsScreen extends StatelessWidget {
  EventsDetailsScreen({Key? key}) : super(key: key);
  final controller = Get.put(EventDetailsController());

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: PaintColor.bgColor,
      appBar: CustomAppBar(
        centerTitle: true,
        Strings.eventsDetails,
      ),
      body: Obx(() {
        if (controller.isLoading) {
          return Center(child: CustomLoadingAPI());
        } else if (controller.eventDetailsModel == null) {
          return Center(child: Text("No event details available"));
        } else {
          return _bodyWidget(context);
        }
      }),
    );
  }

  Widget _bodyWidget(BuildContext context) {
    return SingleChildScrollView(
      child: _eventsWidget(context),
    );
  }

  Widget _eventsWidget(BuildContext context) {
    var data = controller.eventDetailsModel!.data.event;
    var imgPath = controller.eventDetailsModel!.data.imagePath;

    return SizedBox(
      height: MediaQuery.of(context).size.height * 1.7,
      child: EventDetailsWidget(
        img: "${Api.baseUrl}/$imgPath/${data.image}",
        tag: '',
        title: data.title,
        details: data.details,
        date: DateFormat("d MMM").format(data.createdAt).toString(),
        year: DateFormat.y().format(data.createdAt).toString(),
      ),
    );
  }
}
