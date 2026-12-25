import 'dart:async';
import 'dart:convert';
import 'dart:ui' as ui;
import 'package:fuodz/client/models/address.dart';
import 'package:fuodz/client/models/coordinates.dart';
import 'package:fuodz/client/models/address.dart';
import 'package:fuodz/client/models/coordinates.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:fuodz/bike_rental/utils/App_content.dart';
import 'package:fuodz/bike_rental/utils/config.dart';
import 'package:get/get.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:fuodz/carlink/utils/own_server_http.dart' as http; 
import '../model/explore_modal.dart';


class RentalExploreController extends GetxController {
  RxBool loading = true.obs;  
  ExploreModal? exploreModal;  
  late GoogleMapController mapController;  
  var markers = <Marker>{}.obs;  
  var currentIndex = 0;  
  RxBool isShimmer = true.obs;  

  Color bgColor = Colors.white; 
  Color textColor = Colors.black;  
  Color cardColor = Colors.white; 

  @override
  void onInit() {
    super.onInit();
    getInitialData(); // Fetch initial data when controller is initialized
  }

  // Fetch initial data from storage or API
  void getInitialData() async {
    final uid = 'some_uid';  // Simulated user data, replace with actual data
    final lat = 'some_lat';  // Latitude, replace with actual data
    final lng = 'some_lng';  // Longitude, replace with actual data
    final cityId = 'some_cityId'; // City ID, replace with actual data

    await explore(uid, lat, lng, cityId); // Fetch explore data
    loading.value = false; // Set loading to false when data is fetched
  }

  // Method to fetch explore data from API
  Future explore(String uid, String lat, String lng, String cityId) async {
    Map body = {
      "uid": uid,
      "lats": lat,
      "longs": lng,
      "cityid": cityId,
    };

    try {
      var response = await http.post(
        Uri.parse(Config.baseUrl + Config.explore), // API URL
        body: jsonEncode(body),
        headers: {'Content-Type': 'application/json'},
      );

      print("Explore Body : ${response.body}");

      if (response.statusCode == 200) {
        exploreModal = exploreModalFromJson(response.body); // Parse response
        await addMarker(exploreModal!.featureCar[0]); // Add marker on map
        print("Explore Status : ${response.statusCode}");
      }
    } catch (e) {
      print('Error: $e'); // Handle errors
    }
  }







  // Method to add markers to the map
  Future addMarker(FeatureCar car) async {
    final Uint8List markIcon = await getImages(Appcontent.mapPin, 90); // Get marker image
    markers.add(
      Marker(
        markerId: MarkerId(car.id.toString()), // Unique marker ID
        position: LatLng(double.parse(car.pickLat), double.parse(car.pickLng)), // Marker position
        icon: BitmapDescriptor.fromBytes(markIcon), // Custom marker icon
      ),
    );
  }
 

  void onPageChanged(int index) {
    currentIndex = index;  
    mapController.animateCamera(
      CameraUpdate.newCameraPosition(
        CameraPosition(
          target: LatLng(
            double.parse(exploreModal?.featureCar[index].pickLat ?? '0'),
            double.parse(exploreModal?.featureCar[index].pickLng ?? '0'),
          ),
          zoom: 14,
        ),
      ),
    );
  }

  // Method to load custom marker images
  Future<Uint8List> getImages(String path, int size) async {
    final ByteData bytes = await rootBundle.load(path); // Load image from assets
    final ui.Codec codec = await ui.instantiateImageCodec(bytes.buffer.asUint8List(), targetWidth: size); 
    final ui.FrameInfo frame = await codec.getNextFrame(); // Get frame
    final ui.Image image = frame.image;
    final ByteData? byteData = await image.toByteData(format: ui.ImageByteFormat.png); // Convert to bytes
    return byteData!.buffer.asUint8List(); // Return Uint8List
  }

  // Method called when the Google Map is created
  void onMapCreated(GoogleMapController controller) {
    mapController = controller; // Store the map controller
  }
}

