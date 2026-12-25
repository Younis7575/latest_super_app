import 'dart:async';

import 'package:fuodz/constants/app_strings.dart';
import 'package:fuodz/driver/models/new_order.dart';
import 'package:fuodz/driver/models/new_taxi_order.dart';
import 'package:fuodz/services/background_order.service.dart';
import 'package:fuodz/services/live.service.dart';
import 'package:fuodz/services/local_storage.service.dart';
import 'package:fuodz/services/location.service.dart';
import 'package:fuodz/services/taxi_background_order.service.dart';
import 'package:singleton/singleton.dart';

import 'app.service.dart';

class OrderManagerService {
  //
  /// Factory method that reuse same instance automatically
  factory OrderManagerService() =>
      Singleton.lazy(() => OrderManagerService._());

  /// Private constructor
  OrderManagerService._() {}

  StreamSubscription? _newOrders;
  StreamSubscription? _myLocation;

  //new orders come from the backend; the driver's position goes to it
  startListener() async {
    stopListener();
    _newOrders = LiveService().newOrder().listen((alert) {
      if (alert.containsKey("vehicle_type_id")) {
        TaxiBackgroundOrderService()
            .processOrderNotification(NewTaxiOrder.fromJson(alert));
      } else {
        BackgroundOrderService()
            .processOrderNotification(NewOrder.fromJson(alert));
      }
    });
    _myLocation = LocationService().getNewLocationStream().listen(
      (position) => LocationService().syncLocation(position),
      onError: (error) => print("driver location ==> $error"),
    );
  }

  //stop
  bool stopListener() {
    _newOrders?.cancel();
    _myLocation?.cancel();
    return true;
  }

  //the backend knows whether this driver is online
  monitorOnlineStatusListener({
    AppService? appService,
  }) async {
    try {
      final online = (await LiveService().me())["online"] == 1;
      await LocalStorageService.prefs!.setBool(AppStrings.onlineOnApp, online);
      (appService ?? AppService()).driverIsOnline = online;
    } catch (error) {
      print("driver online status ==> $error");
    }
  }
}
