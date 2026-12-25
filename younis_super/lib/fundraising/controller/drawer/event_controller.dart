
import 'package:get/get.dart';

import '../../backend/model/drawer/events_model.dart';
import '../../backend/services/api_services.dart';



//
// class EventsController extends GetxController {
//   RxString id = ''.obs;
//
//   @override
//   void onInit() {
//     eventsGet();
//     super.onInit();
//   }
//
//   final _isLoading = false.obs;
//
//   bool get isLoading => _isLoading.value;
//
//   late EventsModel _eventModel;
//
//   EventsModel get eventModel => _eventModel;
//   late dynamic _eventDummyData;
//
//   dynamic get eventDummyData => _eventDummyData;
//
//   // --------------------------- Api function ----------------------------------
//   // profile process function
//   Future<EventsModel> eventsGet() async {
//     _isLoading.value = true;
//
//     update();
//     if (id.value == '') {
//       var res = await ApiServices.eventsApi();
//       _eventDummyData = res;
//       EventsModel eventsModel = EventsModel.fromJson(res, id.value);
//       _eventModel = eventsModel;
//       _isLoading.value = false;
//       update();
//     } else {
//       EventsModel eventsModel = EventsModel.fromJson(_eventDummyData, id.value);
//       _eventModel = eventsModel;
//       _isLoading.value = false;
//       update();
//     }
//     // }).catchError((onError) {
//     //   print(onError);
//     // });
//
//     _isLoading.value = false;
//     update();
//     return _eventModel;
//   }
//
//   updateCategoryId(String catId) {
//     id = catId.obs;
//     update();
//     eventsGet();
//   }
// }



class EventsController extends GetxController {
  RxString id = ''.obs;

  @override
  void onInit() {
    super.onInit();
    // Fetch the events when the controller is initialized
    eventsGet();
  }

  // Observables
  final _isLoading = false.obs;
  late EventsModel _eventModel;
  dynamic _eventDummyData;

  // Getters for observables
  bool get isLoading => _isLoading.value;
  EventsModel get eventModel => _eventModel;
  dynamic get eventDummyData => _eventDummyData;

  // --------------------------- API function ----------------------------------
  Future<void> eventsGet() async {
    try {
      _isLoading.value = true;
      update(); // Update UI

      // Fetch the data
      if (id.value.isEmpty) {
        var res = await ApiServices.eventsApi();
        if (res != null) {
          _eventDummyData = res;
          _eventModel = EventsModel.fromJson(res, id.value);
        }
      } else {
        _eventModel = EventsModel.fromJson(_eventDummyData, id.value);
      }
        _isLoading.value = false;
        update(); // Update UI

    } catch (error) {
      // Handle error (e.g., log it or show a snackbar)
      print("Error fetching events: $error");
    } finally {
      // Ensure loading is set to false after data is fetched or an error occurs
      _isLoading.value = false;
      update(); // Update UI
    }
  }

  // Update category ID and refetch events
  void updateCategoryId(String catId) {
    id.value = catId;
    update();
    eventsGet(); // Fetch events again when the category is updated
  }
}
