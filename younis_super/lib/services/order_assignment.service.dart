import 'package:fuodz/driver/requests/taxi.request.dart';
import 'package:fuodz/services/auth.service.dart';

class OrderAssignmentService {
  //the driver did not take the order: the backend offers it to the next one
  static Future<void> releaseOrderForotherDrivers(int? orderId) async {
    try {
      final driver = await AuthServices.getCurrentUser();
      await TaxiRequest().rejectAssignment(orderId!, driver.id);
    } catch (error) {
      print("release order ==> $error");
    }
  }
}
