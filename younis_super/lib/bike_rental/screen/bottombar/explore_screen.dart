import 'dart:convert';
import 'package:fuodz/bike_rental/controller/home_controller.dart';
import 'package:fuodz/bike_rental/model/explore_modal.dart';
import 'package:carousel_slider/carousel_slider.dart';
import 'package:flutter/services.dart'; 
import 'package:fuodz/constants/ui_data/ui_color.dart';
import 'package:http/http.dart'as http;
import 'package:fuodz/bike_rental/utils/config.dart';
import 'package:fuodz/client/models/address.dart';
import 'package:fuodz/client/models/coordinates.dart';
import 'package:fuodz/client/models/address.dart';
import 'package:fuodz/client/models/coordinates.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shimmer/shimmer.dart';
import '../../utils/App_content.dart';
import '../../utils/Colors.dart';
import '../../utils/fontfameli_model.dart';
import '../detailcar/cardetails_screen.dart';



import 'dart:typed_data';

class ExploreScreen extends StatefulWidget {
  const ExploreScreen({super.key});

  @override
  State<ExploreScreen> createState() => _ExploreScreenState();
}

class _ExploreScreenState extends State<ExploreScreen> {
  final ExploreController exploreController = Get.put(ExploreController());
  // final ColorController colorController = Get.put(ColorController());

  late GoogleMapController mapController;
  Set<Marker> markers = {};
  ExploreModal? exploreModal;
  bool loading = true;

  @override
  void initState() {
    getvalidate();
    super.initState();
    exploreController.shimmer();
  }

  Future explore(uid, lat, lng, cityId) async {
    Map body = {
      "uid": uid,
      "lats": lat,
      "longs": lng,
      "cityid": cityId,
    };
    try {
      var response = await http.post(
        Uri.parse(Config.baseUrl + Config.explore),
        body: jsonEncode(body),
        headers: {
          'Content-Type': 'application/json',
        },
      );
      if (response.statusCode == 200) {
        setState(() {
          exploreModal = exploreModalFromJson(response.body);
          loading = false;
        });

        final Uint8List markIcon = await getImages(Appcontent.mapPin, 90);
        markers.add(Marker(
          markerId: const MarkerId('1'),
          position: LatLng(
            double.parse(exploreModal?.featureCar[0].pickLat ?? ""),
            double.parse(exploreModal?.featureCar[0].pickLng ?? ""),
          ),
          icon: BitmapDescriptor.fromBytes(markIcon), //position of marker
          onTap: () {},
        ));
        setState(() {});
        var data = jsonDecode(response.body.toString());
        return data;
      } else {}
    } catch (e) {}
  }

  Future getvalidate() async {
    SharedPreferences sharedPreferences = await SharedPreferences.getInstance();
    var id = jsonDecode(sharedPreferences.getString('UserLogin').toString());
    var lat = jsonDecode(sharedPreferences.getString('lats').toString());
    var lng = jsonDecode(sharedPreferences.getString('longs').toString());
    var lId = jsonDecode(sharedPreferences.getString('lId').toString());
    var currencies = jsonDecode(sharedPreferences.getString('bannerData') ?? '{}');
    explore(id['id'], lat, lng, lId);
  }

  int Index = 0;
  // CarouselController carouselController = CarouselController();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: PaintColor.bgColor,
      appBar: AppBar(
        backgroundColor: PaintColor.appBarColor,
        elevation: 0,
        centerTitle: true,
        title: Text(
          'Explore'.tr,
          style: TextStyle(
            fontSize: 18,
            color: PaintColor.textColor,
            fontFamily: FontFamily.europaBold,
          ),
        ),
      ),
      body: loading
          ? loader()
          : exploreModal!.featureCar.isEmpty
              ? ematyCar(title: 'Nearby Car'.tr, colors: PaintColor.textColor,)
              : GetBuilder<ExploreController>(
                  builder: (context) {
                    return Stack(
                      clipBehavior: Clip.none,
                      children: [
                        GoogleMap(
                          markers: markers,
                          initialCameraPosition: CameraPosition(
                            target: LatLng(
                              double.parse(exploreModal!.featureCar[Index].pickLat),
                              double.parse(exploreModal!.featureCar[Index].pickLng),
                            ),
                            zoom: 13,
                          ),
                          mapType: MapType.normal,
                          padding: EdgeInsets.only(bottom: Get.width * 0.48),
                          myLocationEnabled: false,
                          zoomGesturesEnabled: true,
                          tiltGesturesEnabled: true,
                          zoomControlsEnabled: false,
                          onMapCreated: (controller) {
                            setState(() {
                              mapController = controller;
                            });
                          },
                        ),
                        Positioned(
                          left: 10,
                          right: 10,
                          bottom: 10,
                          child: SizedBox(
                            height: 165,
                            child: exploreController.load
                                ? PageView.builder(
                                    itemCount: exploreModal?.featureCar.length,
                                    scrollDirection: Axis.horizontal,
                                    onPageChanged: (value) {
                                      mapController.animateCamera(
                                        CameraUpdate.newCameraPosition(
                                          CameraPosition(
                                            target: LatLng(
                                              double.parse(exploreModal?.featureCar[value].pickLat ?? "0"),
                                              double.parse(exploreModal?.featureCar[value].pickLng ?? "0"),
                                            ),
                                            zoom: 13,
                                          ),
                                        ),
                                      );
                                      setState(() {});
                                      getmarkers(value);
                                      markers.clear();
                                    },
                                    itemBuilder: (context, index) {
                                      Index = index;
                                      return InkWell(
                                        onTap: () {
                                          Get.to(CarDetailsScreen(id: exploreModal!.featureCar[index].id, currency: '', ));
                                        },
                                        child: Container(
                                          height: 160,
                                          width: Get.size.width,
                                          padding: const EdgeInsets.symmetric(horizontal: 8),
                                          margin: const EdgeInsets.only(right: 5),
                                          decoration: BoxDecoration(
                                            color: PaintColor.appBarColor,
                                            borderRadius: BorderRadius.circular(15),
                                          ),
                                          child: Column(
                                            children: [
                                              const SizedBox(height: 10),
                                              Row(
                                                children: [
                                                  Container(
                                                    height: 90,
                                                    width: 140,
                                                    decoration: BoxDecoration(
                                                      borderRadius: BorderRadius.circular(10),
                                                      image: DecorationImage(
                                                        image: NetworkImage(Config.imgUrl + exploreModal!.featureCar[index].carImg.split("\$;").elementAt(0)),
                                                        fit: BoxFit.cover,
                                                      ),
                                                    ),
                                                  ),
                                                  const SizedBox(width: 10),
                                                  Expanded(
                                                    child: Column(
                                                      crossAxisAlignment: CrossAxisAlignment.start,
                                                      children: [
                                                        Text(
                                                          exploreModal!.featureCar[index].carTitle,
                                                          style: TextStyle(
                                                            fontFamily: FontFamily.europaBold,
                                                            fontSize: 15,
                                                            color: PaintColor.textColor,
                                                          ),
                                                        ),
                                                        const SizedBox(height: 5),
                                                        Row(
                                                          children: [
                                                            Image.asset(Appcontent.star1, height: 16),
                                                            const SizedBox(width: 5),
                                                            Text(
                                                              exploreModal!.featureCar[index].carRating,
                                                              style: TextStyle(
                                                                fontFamily: FontFamily.europaWoff,
                                                                color: greyScale1,
                                                                fontSize: 13,
                                                              ),
                                                            ),
                                                          ],
                                                        ),
                                                        const SizedBox(height: 5),
                                                        Text(
                                                          exploreModal!.featureCar[index].carNumber,
                                                          style: TextStyle(
                                                            fontFamily: FontFamily.europaBold,
                                                            fontSize: 15,
                                                            color:PaintColor.textColor,
                                                          ),
                                                        ),
                                                      ],
                                                    ),
                                                  ),
                                                ],
                                              ),
                                              const SizedBox(height: 4),
                                              Divider(color: greyScale),
                                              const SizedBox(height: 4),
                                              Align(
                                                alignment: Alignment.centerLeft,
                                                child: SingleChildScrollView(
                                                  scrollDirection: Axis.horizontal,
                                                  child: Row(
                                                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                                                    children: [
                                                      carTool(image: Appcontent.engine, number: exploreModal!.featureCar[index].engineHp, text: 'hp'.tr),
                                                      carTool(image: Appcontent.gearbox, title: exploreModal!.featureCar[index].carGear == '0' ? 'Automatic'.tr : 'Manual'.tr),
                                                      carTool(
                                                          image: Appcontent.petrol,
                                                          title: '${exploreModal!.featureCar[index].fuelType == '0' ? "Petrol".tr : exploreModal!.featureCar[index].fuelType == '1' ? "Diesel".tr : exploreModal!.featureCar[index].fuelType == '2' ? 'Electric'.tr : exploreModal!.featureCar[index].fuelType == '3' ? 'CNG'.tr : 'Petrol & CNG'.tr} '),
                                                      carTool(image: Appcontent.seat, number: exploreModal!.featureCar[index].totalSeat, text: 'Seats'.tr),
                                                    ],
                                                  ),
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                      );
                                    },
                                  )
                                : Center(child: CircularProgressIndicator()),
                          ),
                        ),
                      ],
                    );
                  },
                ),
    );
  }

  Widget loader() {
    return ListView.builder(
      itemCount: 5,
      padding: const EdgeInsets.all(15),
      itemBuilder: (context, index) {
        return Shimmer.fromColors(
          baseColor: Colors.grey[400]!,
          highlightColor: Colors.white,
          child: Container(
            height: 90,
            margin: const EdgeInsets.only(bottom: 10),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(15),
              color: Colors.grey,
            ),
          ),
        );
      },
    );
  }

  Future<Uint8List> getImages(String imagePath, int width) async {
    ByteData byteData = await rootBundle.load(imagePath);
    return byteData.buffer.asUint8List();
  }

  Future<void> getmarkers(value) async {
    final Uint8List markIcon = await getImages(Appcontent.mapPin, 90);
    markers.add(Marker(
      markerId: const MarkerId('1'),
      position: LatLng(
        double.parse(exploreModal!.featureCar[value].pickLat),
        double.parse(exploreModal!.featureCar[value].pickLng),
      ),
      icon: BitmapDescriptor.fromBytes(markIcon),
      onTap: () {},
    ));
  }

  Widget ematyCar({String? title, Color? colors}) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Image.asset(
            Appcontent.ematy,
            height: 200,
            fit: BoxFit.cover,
          ),
          const SizedBox(height: 20),
          Text(
            title ?? '',
            style: TextStyle(fontSize: 18, color: colors),
          ),
        ],
      ),
    );
  }
  
Widget carTool({String? image, String? number, String? text, String? title}) {
  return Container(
    margin: const EdgeInsets.symmetric(horizontal: 5),
    child: Row(
      children: [
        if (image != null)
          Image.asset(
            image,
            height: 30,
            width: 30,
            fit: BoxFit.cover,
          ),
        if (number != null && text != null)
          Padding(
            padding: const EdgeInsets.only(left: 5),
            child: Text(
              '$number $text',
              style: TextStyle(
                fontFamily: FontFamily.europaWoff,
                fontSize: 12,
                color: PaintColor.textColor,
              ),
            ),
          ),
        if (title != null)
          Padding(
            padding: const EdgeInsets.only(left: 5),
            child: Text(
              title,
              style: TextStyle(
                fontFamily: FontFamily.europaWoff,
                fontSize: 12,
                color: PaintColor.textColor,
              ),
            ),
          ),
      ],
    ),
  );
}


}
