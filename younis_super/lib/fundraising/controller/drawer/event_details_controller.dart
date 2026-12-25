import 'package:fuodz/fundraising/backend/model/drawer/event_details_model.dart';
import 'package:fuodz/fundraising/controller/drawer/event_controller.dart';
import 'package:get/get.dart';
import '../../backend/services/api_services.dart';

// class EventDetailsController extends GetxController {
//   final controller = Get.put(EventsController());

//   @override
//   void onInit() {
//     eventDetailsGet();
//     super.onInit();
//   }

//   final _isLoading = false.obs;

//   bool get isLoading => _isLoading.value;

//   late EventDetailsModel _eventDetailsModel ;

//   EventDetailsModel get eventDetailsModel => _eventDetailsModel;

//   // --------------------------- Api function ----------------------------------
//   // profile process function
//   Future<EventDetailsModel> eventDetailsGet() async {
//     _isLoading.value = true;
//     update();
//     await ApiServices.eventsDetailsApi(controller.id.value, "en").then((value) {
//       _eventDetailsModel = value!;
//       _isLoading.value = false;
//       update();
//     }).catchError((onError) {
//       print(onError);
//     });

//     _isLoading.value = false;
//     update();
//     return _eventDetailsModel;
//   }
// }

 

class EventDetailsController extends GetxController {
  final controller = Get.put(EventsController());

  final _isLoading = false.obs;
  final Rx<EventDetailsModel?> _eventDetailsModel = Rx<EventDetailsModel?>(null);

  bool get isLoading => _isLoading.value;
  EventDetailsModel? get eventDetailsModel => _eventDetailsModel.value;

  @override
  void onInit() {
    eventDetailsGet();
    super.onInit();
  }

  // API function to fetch event details
  Future<void> eventDetailsGet() async {
    _isLoading.value = true;
    update();
    // try {
      final value = await ApiServices.eventsDetailsApi(controller.id.value, "en");
      _eventDetailsModel.value = value;
      _isLoading.value = false;
      update();
      print(value);
    // } catch (error) {
    //   print("Error fetching event details: $error");
    // } finally {
    //   _isLoading.value = false;
    //   update();
    // }
  }
}
