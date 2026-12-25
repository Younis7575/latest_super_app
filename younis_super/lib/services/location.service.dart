import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:dartx/dartx.dart';
import 'package:fl_location/fl_location.dart' hide LocationAccuracy;
import 'package:fl_location_platform_interface/src/models/location_accuracy.dart'
    as FLAccuracy;
import 'package:fl_location_platform_interface/src/models/location.dart'
    as fLocation;
import 'package:flutter/material.dart';
import 'package:fuodz/services/live.service.dart';
import 'package:fuodz/constants/app_strings.dart';
import 'package:fuodz/client/models/delivery_address.dart';
import 'package:fuodz/services/app.service.dart';
import 'package:fuodz/services/auth.service.dart';
import 'package:fuodz/services/local_storage.service.dart';
import 'package:fuodz/widgets/bottomsheets/location_permission.bottomsheet.dart';
import 'package:geolocator/geolocator.dart' hide LocationPermission;
import 'package:georange/georange.dart';
import 'package:localize_and_translate/localize_and_translate.dart';
import 'package:location/location.dart';
import 'package:location/location.dart' as lc;
// import 'package:geocoder/geocoder.dart';
import 'package:rxdart/rxdart.dart';
import 'geocoder.service.dart';
import 'geocoder.service.dart' as sv;

class LocationService {
  //
  static lc.Location location = new lc.Location();

  static bool? serviceEnabled;
  fLocation.Location? currentLocationData;
  GeoRange georange = GeoRange();
  static PermissionStatus? _permissionGranted;
  static LocationData? _locationData;
  static Address? currenctAddress;
  DeliveryAddress? currentLocation;
  static DeliveryAddress? deliveryaddress;
  static StreamSubscription? currentLocationListener;

  //
  BehaviorSubject<bool> locationDataAvailable =
      BehaviorSubject<bool>.seeded(false);
  int lastUpdated = 0;
  static BehaviorSubject<Address> currenctAddressSubject =
      BehaviorSubject<Address>();
  // static Stream<Address> get currenctAddressStream =>
  //     _currenctAddressSubject.stream;

  static Future<void> prepareLocationListener() async {
    _permissionGranted = await location.hasPermission();
    if (_permissionGranted == PermissionStatus.denied) {
      //
      bool requestPermission = true;
      if (!Platform.isIOS) {
        requestPermission = await showRequestDialog();
      }
      if (requestPermission) {
        _permissionGranted = await location.requestPermission();
        if (_permissionGranted != PermissionStatus.granted) {
          return;
        }
      }
    }

    serviceEnabled = await location.serviceEnabled();
    if (serviceEnabled == null || serviceEnabled! == false) {
      serviceEnabled = await location.requestService();
      if (serviceEnabled == null || serviceEnabled! == false) {
        return;
      }
    }

    _startLocationListner();
  }

  Future<void> prepareLocationListenert() async {
    //handle missing permission
    await handlePermissionRequest();
    _startLocationListner();
  }

  Future<bool?> handlePermissionRequest({bool background = false}) async {
    if (!await FlLocation.isLocationServicesEnabled) {
      throw "Location service is disabled. Please enable it and try again".tr();
    }

    var locationPermission = await FlLocation.checkLocationPermission();
    if (locationPermission == LocationPermission.deniedForever) {
      // Cannot request runtime permission because location permission is denied forever.
      throw "Location permission denied permanetly. Please check on location permission on app settings"
          .tr();
    } else if (locationPermission == LocationPermission.denied) {
      // Ask the user for location permission.
      locationPermission = await FlLocation.requestLocationPermission();
      if (locationPermission == LocationPermission.denied ||
          locationPermission == LocationPermission.deniedForever) {
        throw "Location permission denied. Please check on location permission on app settings"
            .tr();
      }
    }

    // // Location permission must always be allowed (LocationPermission.always)
    // // to collect location data in the background.
    // if (background == true &&
    //     locationPermission == LocationPermission.whileInUse) {
    //   return false;
    // }

    // Location services has been enabled and permission have been granted.
    return true;
  }

  syncLocation(dynamic position) async {
    if (AppService().driverIsOnline) {
      await LiveService().sendLocation(
        position.latitude,
        position.longitude,
        position.heading,
      );
      lastUpdated = DateTime.now().millisecondsSinceEpoch;
    }
  }

  Stream<dynamic> getNewLocationStream() {
    // return Geolocator.getPositionStream(
    //   locationSettings: LocationSettings(
    //     accuracy: LocationAccuracy.high,
    //     interval: AppStrings.timePassLocationUpdate * 1000,
    //     distanceFilter: (AppStrings.distanceCoverLocationUpdate ?? 5).toInt(),
    //   ),
    // );
    try {
      return FlLocation.getLocationStream(
        accuracy: FLAccuracy.LocationAccuracy.high,
        //seconds to milliseconds
        interval: AppStrings.timePassLocationUpdate * 1000,
        distanceFilter: AppStrings.distanceCoverLocationUpdate,
        // distanceFilter: 0,
      );
    } catch (error) {
      return Geolocator.getPositionStream(
        locationSettings: LocationSettings(
          // interval: AppStrings.timePassLocationUpdate * 1000,
          distanceFilter: (AppStrings.distanceCoverLocationUpdate).toInt(),
        ),
      );
    }
  }

  static Future<bool> showRequestDialog() async {
    //
    var requestResult = false;
    //
    await showDialog(
      context: AppService().navigatorKey.currentContext!,
      builder: (context) {
        return LocationPermissionDialog(onResult: (result) {
          requestResult = result;
        });
      },
    );

    //
    return requestResult;
  }

  static void _startLocationListner() async {
    //
    //update location every 100meters
    // await location.changeSettings(distanceFilter: 50);
    // //listen
    // currentLocationListener =
    //     location.onLocationChanged.listen((LocationData currentLocation) {
    //   // Use current location
    //   _locationData = currentLocation;
    //   //
    //   geocodeCurrentLocation(true);
    // });

    //listen
    currentLocationListener =
        Geolocator.getPositionStream().listen((Position currentLocation) {
      // Use current location
      _locationData = LocationData.fromMap(currentLocation.toJson());
      //
      geocodeCurrentLocation(true);
    });

    //get the current location on send to listeners
    _locationData = await location.getLocation();
    geocodeCurrentLocation();
  }

  //
  static Future<void> geocodeCurrentLocation(
      [bool closeListener = false]) async {
    if (_locationData != null) {
      var coordinates = new sv.Coordinates(
        _locationData?.latitude ?? 0.0,
        _locationData?.longitude ?? 0.0,
      );

      try {
        //
        final addresses = await GeocoderService().findAddressesFromCoordinates(
          coordinates,
        );
        //
        currenctAddress = addresses.first;
        //
        if (currenctAddress != null) {
          currenctAddressSubject.add(currenctAddress!);
          //set and save for next time
          final mDeliveryaddress = DeliveryAddress(
            name: currenctAddress!.featureName,
            address: currenctAddress!.addressLine,
            latitude: currenctAddress!.coordinates?.latitude,
            longitude: currenctAddress!.coordinates?.longitude,
          );
          saveSelectedAddressLocally(mDeliveryaddress);
        }
      } catch (error) {
        print("Error get location ==> $error");
      }
    }

    //
    if (closeListener) {
      print("Location listener closed");
      currentLocationListener?.cancel();
    }
  }

  //coordinates to address
  static Future<Address?> addressFromCoordinates({
    required double lat,
    required double lng,
  }) async {
    Address? address;
    final coordinates = new sv.Coordinates(
      lat,
      lng,
    );

    try {
      //
      final addresses = await GeocoderService().findAddressesFromCoordinates(
        coordinates,
      );
      //
      address = addresses.first;
    } catch (error) {
      print("Issue with addressFromCoordinates ==> $error");
    }
    return address;
  }

  //Helper methods

  //get current lat
  static double? get cLat {
    return LocationService.currenctAddress?.coordinates?.latitude;
  }

  //get current lng
  static double? get cLng {
    return LocationService.currenctAddress?.coordinates?.longitude;
  }

  //
  static saveSelectedAddressLocally(DeliveryAddress? deliveryaddress) async {
    if (deliveryaddress != null) {
      final pref = await LocalStorageService.getPrefs();
      await pref.setString(
        "LOCAL_ADDRESS",
        jsonEncode(deliveryaddress.toJson()),
      );
    }
  }

  //
  static Future<DeliveryAddress?> getLocallySaveAddress() async {
    final pref = await LocalStorageService.getPrefs();
    final rawData = pref.getString("LOCAL_ADDRESS");
    if (rawData != null && rawData.isNotNullOrBlank) {
      return DeliveryAddress.fromJson(jsonDecode(rawData));
    }
    return null;
  }
}
